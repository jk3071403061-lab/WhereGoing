/*
 * Cloud object invocation interface for the deployed weather-proxy function.
 * Keep this contract aligned with CloudProgram/cloudfunctions/weather-proxy.
 */
import type { CloudObjectLikely } from '../ImportObject';

export interface QWeatherNowItem {
  obsTime: string;
  temp: string;
  feelsLike: string;
  icon: string;
  text: string;
  vis: string;
}

export interface QWeatherNowResponse {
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

export interface QWeatherHourlyResponse {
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

export interface QWeatherDailyResponse {
  code: string;
  daily: QWeatherDailyItem[];
}

export interface QWeatherMinuteItem {
  fxTime: string;
  precip: string;
  type?: string;
}

export interface QWeatherMinuteResponse {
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

export interface QWeatherAlertItem {
  id: string;
  headline: string;
  eventType: QWeatherEventType;
  color?: QWeatherAlertColor;
  severity?: string;
  description?: string;
}

export interface QWeatherAlertMetadata {
  attributions: string[];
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

export interface QWeatherGeoResponse {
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

export class WeatherProxy implements CloudObjectLikely {
  name = 'weather-proxy';

  async fetchWeather(_latitude: number, _longitude: number): Promise<WeatherProxyPayload> {
    return Promise.reject(new Error('Method not implemented.'));
  }
}
