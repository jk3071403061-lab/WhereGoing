import * as https from 'https';
import { gunzipSync } from 'zlib';

interface CodedResponse {
  code?: string;
}

interface QWeatherConfiguration {
  host: string;
  key: string;
}

export interface QWeatherNowItem {
  obsTime: string;
  temp: string;
  feelsLike: string;
  icon: string;
  text: string;
  vis: string;
}

export interface QWeatherNowResponse extends CodedResponse {
  code: string;
  updateTime?: string;
  now?: QWeatherNowItem;
}

export interface QWeatherHourlyItem {
  fxTime: string;
  temp: string;
  icon: string;
  text: string;
  pop?: string;
  precip?: string;
}

export interface QWeatherHourlyResponse extends CodedResponse {
  code: string;
  hourly: QWeatherHourlyItem[];
}

export interface QWeatherDailyItem {
  fxDate: string;
  sunrise?: string;
  sunset?: string;
  tempMax: string;
  tempMin: string;
  uvIndex?: string;
}

export interface QWeatherDailyResponse extends CodedResponse {
  code: string;
  daily: QWeatherDailyItem[];
}

export interface QWeatherMinuteItem {
  fxTime: string;
  precip: string;
  type?: string;
}

export interface QWeatherMinuteResponse extends CodedResponse {
  code: string;
  summary?: string;
  minutely: QWeatherMinuteItem[];
}

export interface QWeatherEventType {
  code: string;
  name: string;
}

export interface QWeatherAlertColor {
  code: string;
}

export interface QWeatherAlertMetadata {
  attributions: string[];
}

export interface QWeatherAlertItem {
  id: string;
  headline: string;
  eventType: QWeatherEventType;
  color?: QWeatherAlertColor;
  severity?: string;
  description?: string;
}

export interface QWeatherAlertResponse {
  metadata?: QWeatherAlertMetadata;
  alerts: QWeatherAlertItem[];
}

export interface QWeatherAqiIndex {
  code: string;
  aqi: number;
  level?: string;
  category?: string;
}

export interface QWeatherAirResponse {
  indexes: QWeatherAqiIndex[];
}

export interface QWeatherGeoLocation {
  name: string;
}

export interface QWeatherGeoResponse extends CodedResponse {
  code: string;
  location: QWeatherGeoLocation[];
}

export interface WeatherProxyPayload {
  now: QWeatherNowResponse;
  hourly: QWeatherHourlyResponse | null;
  daily: QWeatherDailyResponse | null;
  minutely: QWeatherMinuteResponse | null;
  alerts: QWeatherAlertResponse | null;
  air: QWeatherAirResponse | null;
  geo: QWeatherGeoResponse | null;
  fetchedAt: number;
}

export function formatLocation(latitude: number, longitude: number): string {
  validateCoordinates(latitude, longitude);
  return `${longitude.toFixed(2)},${latitude.toFixed(2)}`;
}

export function buildV7Path(path: string, latitude: number, longitude: number): string {
  return `${path}?location=${formatLocation(latitude, longitude)}&lang=zh`;
}

export function buildCoordinatePath(
  path: string,
  latitude: number,
  longitude: number,
  localTime: boolean = false
): string {
  validateCoordinates(latitude, longitude);
  const suffix = localTime ? '?localTime=true&lang=zh' : '?lang=zh';
  return `${path}/${latitude.toFixed(2)}/${longitude.toFixed(2)}${suffix}`;
}

export function normalizeHost(value: string): string {
  const host = value.trim().toLowerCase();
  if (!/^[a-z0-9.-]+\.qweatherapi\.com$/.test(host)) {
    throw new Error('Invalid QWeather API host configuration');
  }
  return host;
}

function validateCoordinates(latitude: number, longitude: number): void {
  if (!Number.isFinite(latitude) || latitude < -90 || latitude > 90) {
    throw new Error('Invalid latitude');
  }
  if (!Number.isFinite(longitude) || longitude < -180 || longitude > 180) {
    throw new Error('Invalid longitude');
  }
}

function loadConfiguration(): QWeatherConfiguration {
  const host = normalizeHost(process.env.QWEATHER_API_HOST || '');
  const key = (process.env.QWEATHER_API_KEY || '').trim();
  if (!key) {
    throw new Error('QWeather API key is not configured');
  }
  return { host, key };
}

function parseResponse<T>(buffer: Buffer, encoding: string | undefined): T {
  const bytes = encoding && encoding.indexOf('gzip') >= 0 ? gunzipSync(buffer) : buffer;
  return JSON.parse(bytes.toString('utf8')) as T;
}

function requestJson<T>(configuration: QWeatherConfiguration, path: string): Promise<T> {
  return new Promise<T>((resolve, reject) => {
    const request = https.request({
      hostname: configuration.host,
      path,
      method: 'GET',
      headers: {
        'X-QW-Api-Key': configuration.key,
        'Accept': 'application/json',
        'Accept-Encoding': 'gzip'
      }
    }, (response) => {
      const chunks: Buffer[] = [];
      response.on('data', (chunk: Buffer) => chunks.push(Buffer.from(chunk)));
      response.on('end', () => {
        const status = response.statusCode || 0;
        if (status < 200 || status >= 300) {
          reject(new Error(`QWeather HTTP request failed: ${status}`));
          return;
        }
        try {
          resolve(parseResponse<T>(Buffer.concat(chunks), response.headers['content-encoding']));
        } catch (_err) {
          reject(new Error('QWeather response is not valid JSON'));
        }
      });
    });
    request.on('error', () => reject(new Error('QWeather network request failed')));
    request.end();
  });
}

async function requestRequiredV7<T extends CodedResponse>(
  configuration: QWeatherConfiguration,
  path: string
): Promise<T> {
  const response = await requestJson<T>(configuration, path);
  if (response.code !== '200') {
    throw new Error(`QWeather required dataset failed: ${response.code || 'unknown'}`);
  }
  return response;
}

async function requestOptionalV7<T extends CodedResponse>(
  configuration: QWeatherConfiguration,
  path: string
): Promise<T | null> {
  try {
    const response = await requestJson<T>(configuration, path);
    return response.code === '200' ? response : null;
  } catch (_err) {
    return null;
  }
}

async function requestOptional<T>(configuration: QWeatherConfiguration, path: string): Promise<T | null> {
  try {
    return await requestJson<T>(configuration, path);
  } catch (_err) {
    return null;
  }
}

export class WeatherProxy {
  async fetchWeather(latitude: number, longitude: number): Promise<WeatherProxyPayload> {
    const configuration = loadConfiguration();
    const now = await requestRequiredV7<QWeatherNowResponse>(
      configuration,
      buildV7Path('/v7/weather/now', latitude, longitude)
    );
    const datasets = await Promise.all([
      requestOptionalV7<QWeatherHourlyResponse>(
        configuration, buildV7Path('/v7/weather/24h', latitude, longitude)),
      requestOptionalV7<QWeatherDailyResponse>(
        configuration, buildV7Path('/v7/weather/3d', latitude, longitude)),
      requestOptionalV7<QWeatherMinuteResponse>(
        configuration, buildV7Path('/v7/minutely/5m', latitude, longitude)),
      requestOptional<QWeatherAlertResponse>(
        configuration, buildCoordinatePath('/weatheralert/v1/current', latitude, longitude, true)),
      requestOptional<QWeatherAirResponse>(
        configuration, buildCoordinatePath('/airquality/v1/current', latitude, longitude)),
      requestOptionalV7<QWeatherGeoResponse>(
        configuration, buildV7Path('/geo/v2/city/lookup', latitude, longitude))
    ]);

    return {
      now,
      hourly: datasets[0],
      daily: datasets[1],
      minutely: datasets[2],
      alerts: datasets[3],
      air: datasets[4],
      geo: datasets[5],
      fetchedAt: Date.now()
    };
  }
}
