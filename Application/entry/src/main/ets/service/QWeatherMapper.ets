import {
  WeatherProxyPayload,
  QWeatherDailyItem,
  QWeatherHourlyResponse,
  QWeatherMinuteResponse,
  QWeatherAlertResponse,
  QWeatherAirResponse,
  QWeatherGeoResponse,
  QWeatherAqiIndex
} from 'cloud_objects';
import { LocationResult } from '../model/LocationState';
import {
  WeatherSnapshot,
  CurrentSnapshot,
  HourlySnapshot,
  MinuteSnapshot,
  DailySnapshot,
  AlertSnapshot,
  WeatherMetadataSnapshot
} from '../model/WeatherState';

export class QWeatherMapper {
  static buildSnapshot(location: LocationResult, payload: WeatherProxyPayload): WeatherSnapshot {
    const timezoneOffset = QWeatherMapper.extractTimezoneOffset(payload.now.now?.obsTime)
      ?? QWeatherMapper.extractTimezoneOffset(payload.now.updateTime);
    const day = QWeatherMapper.firstDay(payload);
    const uvIndex = QWeatherMapper.toNumber(day?.uvIndex, 0);
    const current = QWeatherMapper.buildCurrent(payload, uvIndex);
    const visibility = current?.visibility ?? 0;

    return {
      locationLatitude: location.latitude,
      locationLongitude: location.longitude,
      current,
      hourly: QWeatherMapper.buildHourly(payload.hourly, uvIndex, visibility),
      minute: QWeatherMapper.buildMinute(payload.minutely),
      minuteSummary: payload.minutely?.summary ?? null,
      daily: QWeatherMapper.buildDaily(day, timezoneOffset),
      alerts: QWeatherMapper.buildAlerts(payload.alerts),
      indices: null,
      cityName: QWeatherMapper.extractCityName(payload.geo),
      metadata: QWeatherMapper.buildMetadata(payload)
    };
  }

  static mapCondition(icon: string): number {
    const code = Number(icon);
    if (code === 100 || code === 150) {
      return 1;
    }
    if ((code >= 101 && code <= 103) || (code >= 151 && code <= 153)) {
      return 2;
    }
    if (code === 104) {
      return 8;
    }
    if (code >= 300 && code <= 399) {
      return 18;
    }
    if (code >= 400 && code <= 499) {
      return 22;
    }
    if (code === 502 || (code >= 511 && code <= 513)) {
      return 70;
    }
    if (code === 503 || code === 504 || code === 507 || code === 508) {
      return 56;
    }
    if (code >= 500 && code <= 515) {
      return 11;
    }
    if (code === 900) {
      return 30;
    }
    if (code === 901) {
      return 31;
    }
    return 0;
  }

  private static firstDay(payload: WeatherProxyPayload): QWeatherDailyItem | null {
    if (!payload.daily || payload.daily.daily.length === 0) {
      return null;
    }

    const refDate = QWeatherMapper.extractLocalDate(payload.now.now?.obsTime)
      ?? QWeatherMapper.extractLocalDate(payload.now.updateTime)
      ?? QWeatherMapper.localDateFromTimestamp(payload.fetchedAt);

    if (refDate === null) {
      return null;
    }

    const daily = payload.daily.daily;
    for (let i = 0; i < daily.length; i++) {
      if (daily[i].fxDate === refDate) {
        return daily[i];
      }
    }

    return null;
  }

  private static buildCurrent(payload: WeatherProxyPayload, uvIndex: number): CurrentSnapshot | null {
    if (!payload.now.now) {
      return null;
    }
    const now = payload.now.now;
    const aqi = QWeatherMapper.selectAirIndex(payload.air);
    return {
      conditionType: QWeatherMapper.mapCondition(now.icon),
      conditionDescription: now.text,
      temperature: QWeatherMapper.toNumber(now.temp, 0),
      apparentTemperature: QWeatherMapper.toNumber(now.feelsLike, 0),
      uvIndexValue: uvIndex,
      uvCategory: QWeatherMapper.uvCategory(uvIndex),
      aqiCategory: aqi ? QWeatherMapper.toNullableNumber(aqi.level) : null,
      aqiValue: aqi ? aqi.aqi : null,
      visibility: QWeatherMapper.toNumber(now.vis, 0),
      updateTime: QWeatherMapper.parseTime(now.obsTime, payload.fetchedAt)
    };
  }

  private static buildHourly(
    response: QWeatherHourlyResponse | null,
    uvIndex: number,
    visibility: number
  ): HourlySnapshot[] | null {
    if (!response || response.hourly.length === 0) {
      return null;
    }
    return response.hourly.map((hour): HourlySnapshot => ({
      date: QWeatherMapper.parseTime(hour.fxTime, 0),
      temperature: QWeatherMapper.toNumber(hour.temp, 0),
      conditionType: QWeatherMapper.mapCondition(hour.icon),
      precipitationProbability: QWeatherMapper.toNumber(hour.pop, 0),
      precipitationAmount: QWeatherMapper.toNumber(hour.precip, 0),
      uvIndexValue: uvIndex,
      aqiCategory: null,
      visibility
    }));
  }

  private static buildMinute(response: QWeatherMinuteResponse | null): MinuteSnapshot[] | null {
    if (!response || response.minutely.length === 0) {
      return null;
    }
    return response.minutely.map((minute): MinuteSnapshot => {
      const precipitation = QWeatherMapper.toNumber(minute.precip, 0);
      return {
        date: QWeatherMapper.parseTime(minute.fxTime, 0),
        precipitation,
        precipitationIntensity: precipitation
      };
    });
  }

  private static buildDaily(day: QWeatherDailyItem | null, timezoneOffset: string | null): DailySnapshot | null {
    if (!day) {
      return null;
    }
    return {
      date: QWeatherMapper.parseTime(`${day.fxDate}T00:00:00`, 0),
      sunrise: QWeatherMapper.parseDailyTime(day.fxDate, day.sunrise, timezoneOffset),
      sunset: QWeatherMapper.parseDailyTime(day.fxDate, day.sunset, timezoneOffset),
      highTemperature: QWeatherMapper.toNumber(day.tempMax, 0),
      lowTemperature: QWeatherMapper.toNumber(day.tempMin, 0)
    };
  }

  private static buildAlerts(response: QWeatherAlertResponse | null): AlertSnapshot[] | null {
    if (!response || response.alerts.length === 0) {
      return null;
    }
    return response.alerts.map((alert): AlertSnapshot => ({
      id: alert.id,
      title: alert.headline,
      level: QWeatherMapper.alertLevel(alert.color?.code, alert.severity),
      levelDescription: alert.color?.code ?? alert.severity ?? '',
      type: QWeatherMapper.toNumber(alert.eventType.code, 0),
      typeDescription: alert.eventType.name,
      content: alert.description ?? '',
      attributions: response.metadata?.attributions ?? null
    }));
  }

  private static selectAirIndex(response: QWeatherAirResponse | null): QWeatherAqiIndex | null {
    if (!response || response.indexes.length === 0) {
      return null;
    }
    for (let i = 0; i < response.indexes.length; i++) {
      if (response.indexes[i].code === 'cn-mee') {
        return response.indexes[i];
      }
    }
    for (let i = 0; i < response.indexes.length; i++) {
      if (response.indexes[i].code !== 'qaqi') {
        return response.indexes[i];
      }
    }
    return response.indexes[0];
  }

  private static extractCityName(response: QWeatherGeoResponse | null): string | null {
    if (!response || response.location.length === 0) {
      return null;
    }
    return response.location[0].name;
  }

  private static buildMetadata(payload: WeatherProxyPayload): WeatherMetadataSnapshot {
    return {
      requestTime: payload.fetchedAt,
      timeZone: null,
      version: 'QWeather'
    };
  }

  private static toNumber(value: string | undefined, fallback: number): number {
    if (value === undefined || value.length === 0) {
      return fallback;
    }
    const parsed = Number(value);
    return Number.isNaN(parsed) ? fallback : parsed;
  }

  private static toNullableNumber(value: string | undefined): number | null {
    if (value === undefined || value.length === 0) {
      return null;
    }
    const parsed = Number(value);
    return Number.isNaN(parsed) ? null : parsed;
  }

  private static parseTime(value: string, fallback: number): number {
    const parsed = new Date(value).getTime();
    return Number.isNaN(parsed) ? fallback : parsed;
  }

  private static parseDailyTime(date: string, time: string | undefined, timezoneOffset: string | null): number | null {
    if (time === undefined || time.length === 0) {
      return null;
    }
    // 如果 time 已经是完整 ISO 时间，直接解析
    if (time.includes('T')) {
      const parsed = new Date(time).getTime();
      return Number.isNaN(parsed) ? null : parsed;
    }
    // HH:mm 格式，与 fxDate 和时区偏移组合
    const offset = timezoneOffset ?? '+08:00';
    const parsed = new Date(`${date}T${time}:00${offset}`).getTime();
    return Number.isNaN(parsed) ? null : parsed;
  }

  /** 从 ISO 时间字符串中提取日期部分，如 "2026-05-28T21:08+08:00" → "2026-05-28" */
  private static extractLocalDate(isoString: string | undefined): string | null {
    if (isoString === undefined || isoString.length === 0) {
      return null;
    }
    const tIdx = isoString.indexOf('T');
    if (tIdx < 0) {
      return null;
    }
    return isoString.substring(0, tIdx);
  }

  /** 从 ISO 时间字符串中提取时区偏移，如 "2026-05-28T21:08+08:00" → "+08:00" */
  private static extractTimezoneOffset(isoString: string | undefined): string | null {
    if (isoString === undefined || isoString.length === 0) {
      return null;
    }
    const plusIdx = isoString.lastIndexOf('+');
    const minusIdx = isoString.lastIndexOf('-');
    const signIdx = plusIdx > minusIdx ? plusIdx : minusIdx;
    if (signIdx <= 0) {
      return null;
    }
    // 确保符号在 T 之后
    const tIdx = isoString.indexOf('T');
    if (signIdx < tIdx) {
      return null;
    }
    return isoString.substring(signIdx);
  }

  /** 将时间戳转为本地日期字符串 YYYY-MM-DD */
  private static localDateFromTimestamp(ts: number): string {
    const d = new Date(ts);
    const y = d.getFullYear();
    const m = String(d.getMonth() + 1).padStart(2, '0');
    const day = String(d.getDate()).padStart(2, '0');
    return `${y}-${m}-${day}`;
  }

  private static uvCategory(uvIndex: number): number {
    if (uvIndex <= 2) {
      return 1;
    }
    if (uvIndex <= 5) {
      return 2;
    }
    if (uvIndex <= 7) {
      return 3;
    }
    if (uvIndex <= 10) {
      return 4;
    }
    return 5;
  }

  private static alertLevel(color: string | undefined, severity: string | undefined): number {
    if (color === 'blue' || severity === 'minor') {
      return 1;
    }
    if (color === 'yellow' || severity === 'moderate') {
      return 2;
    }
    if (color === 'orange' || severity === 'severe') {
      return 3;
    }
    if (color === 'red' || severity === 'extreme') {
      return 4;
    }
    return 0;
  }
}
