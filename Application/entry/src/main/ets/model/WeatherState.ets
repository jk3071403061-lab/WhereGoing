/**
 * 阶段二天气业务合同 —— 天气加载状态、服务错误、业务快照、决策输出、活动类别。
 * 不依赖 WeatherServiceKit SDK 类型，不依赖页面或地图。
 */

/** 天气加载状态 */
export enum WeatherLoadState {
  IDLE = 'idle',
  LOADING = 'loading',
  SUCCESS = 'success',
  ERROR = 'error',
  CAPABILITY_BLOCKED = 'capabilityBlocked'
}

/** 天气服务错误类别 */
export enum WeatherErrorCategory {
  PARAMETER_ERROR = 'parameterError',
  CAPABILITY_NOT_CONFIGURED = 'capabilityNotConfigured',
  NO_DATA_FOR_LOCATION = 'noDataForLocation',
  NETWORK_ERROR = 'networkError',
  SYSTEM_ERROR = 'systemError',
  UNKNOWN = 'unknown'
}

/** 天气服务错误 */
export interface WeatherServiceError {
  category: WeatherErrorCategory;
  code: number;
  message: string;
}

/** 天气服务异常 —— 继承 Error 以满足 ArkTS arkts-limited-throw 约束 */
export class WeatherServiceException extends Error {
  category: WeatherErrorCategory;
  errorCode: number;

  constructor(cat: WeatherErrorCategory, code: number, message: string) {
    super(message);
    this.category = cat;
    this.errorCode = code;
  }
}

/** 决策类型 —— 按优先级从高到低 */
export enum DecisionType {
  ALERT = 'alert',
  DUST = 'dust',
  FOG = 'fog',
  HAZE = 'haze',
  SNOW_OR_ICE = 'snowOrIce',
  RAIN = 'rain',
  HOT_COLD_WINDY = 'hotColdWindy',
  SUNLIGHT = 'sunlight',
  CLOUDY_OVERCAST = 'cloudyOvercast',
  DATA_LIMITED = 'dataLimited'
}

/** 时间精度标志 */
export enum TimePrecision {
  MINUTE = 'minute',
  HOUR = 'hour',
  CURRENT_STATE = 'currentState',
  SAFETY_RESTRICTION = 'safetyRestriction'
}

/** 稳定活动内部类别键 —— 不调用 Map，不假定官方 POI 类型值 */
export enum ActivityCategory {
  BOOKSTORE = 'BOOKSTORE',
  CAFE = 'CAFE',
  CINEMA = 'CINEMA',
  MUSEUM = 'MUSEUM',
  PARK = 'PARK',
  ATTRACTION = 'ATTRACTION',
  SHOPPING_CENTER = 'SHOPPING_CENTER',
  LIBRARY = 'LIBRARY'
}

/** 活动类别展示文案 */
export const ACTIVITY_DISPLAY_NAMES: Record<ActivityCategory, string> = {
  [ActivityCategory.BOOKSTORE]: '躲进书店',
  [ActivityCategory.CAFE]: '找家咖啡馆坐坐',
  [ActivityCategory.CINEMA]: '看场电影',
  [ActivityCategory.MUSEUM]: '逛博物馆或美术馆',
  [ActivityCategory.PARK]: '去公园走走',
  [ActivityCategory.ATTRACTION]: '看看附近景点',
  [ActivityCategory.SHOPPING_CENTER]: '逛室内商场',
  [ActivityCategory.LIBRARY]: '去图书馆待一会儿'
};

// ===== 天气业务快照 =====

export interface CurrentSnapshot {
  conditionType: number;
  conditionDescription: string;
  temperature: number;
  apparentTemperature: number;
  uvIndexValue: number;
  uvCategory: number;
  aqiCategory: number | null;
  aqiValue: number | null;
  visibility: number;
  updateTime: number;
}

export interface HourlySnapshot {
  date: number;
  temperature: number;
  conditionType: number;
  precipitationProbability: number;
  precipitationAmount: number;
  uvIndexValue: number;
  aqiCategory: number | null;
  visibility: number;
}

export interface MinuteSnapshot {
  date: number;
  precipitation: number;
  precipitationIntensity: number;
}

export interface DailySnapshot {
  date: number;
  sunset: number | null;
  sunrise: number | null;
  highTemperature: number;
  lowTemperature: number;
}

export interface AlertSnapshot {
  id: string;
  title: string;
  level: number;
  levelDescription: string;
  type: number;
  typeDescription: string;
  content: string;
  attributions?: string[] | null;
}

export interface IndexSnapshot {
  indexType: number;
  name: string;
  level: number;
  levelDescription: string;
  content: string;
}

export interface WeatherMetadataSnapshot {
  requestTime: number;
  timeZone: string | null;
  version: string;
}

export interface WeatherSnapshot {
  locationLatitude: number;
  locationLongitude: number;
  current: CurrentSnapshot | null;
  hourly: HourlySnapshot[] | null;
  minute: MinuteSnapshot[] | null;
  minuteSummary: string | null;
  daily: DailySnapshot | null;
  alerts: AlertSnapshot[] | null;
  indices: IndexSnapshot[] | null;
  cityName: string | null;
  metadata: WeatherMetadataSnapshot | null;
}

// ===== 决策输出合同 =====

export interface AlertInfo {
  title: string;
  level: number;
  levelDescription: string;
  type: number;
  typeDescription: string;
  attributions: string[] | null;
}

export interface ActivitySuggestion {
  category: ActivityCategory;
  displayName: string;
}

export interface WeatherDecision {
  decisionType: DecisionType;
  headline: string;
  evidence: string;
  timePrecision: TimePrecision;
  recommendedActivities: ActivitySuggestion[];
  restrictOutdoor: boolean;
  activeAlert: AlertInfo | null;
  updatedAt: string;
  cityName: string | null;
}

export interface WeatherUiState {
  loadState: WeatherLoadState;
  decision: WeatherDecision | null;
  error: WeatherServiceError | null;
}
