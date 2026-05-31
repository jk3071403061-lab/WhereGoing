import { ActivityCategory } from './WeatherState';

export const DEFAULT_PLACE_SEARCH_RADIUS_METERS = 3000;
export const EXPANDED_PLACE_SEARCH_RADIUS_METERS = 5000;
export const DEFAULT_PLACE_SEARCH_PAGE_SIZE = 10;

export enum PlaceSearchLoadState {
  IDLE = 'idle',
  LOADING = 'loading',
  SUCCESS = 'success',
  EMPTY = 'empty',
  ERROR = 'error',
  LOCATION_UNAVAILABLE = 'locationUnavailable',
  SERVICE_UNAVAILABLE = 'serviceUnavailable'
}

export enum RouteLoadState {
  IDLE = 'idle',
  LOADING = 'loading',
  AVAILABLE = 'available',
  PARTIAL = 'partial',
  UNAVAILABLE = 'unavailable'
}

export enum PlaceRouteStatus {
  LOADING = 'loading',
  AVAILABLE = 'available',
  UNAVAILABLE = 'unavailable',
  QUOTA_LIMITED = 'quotaLimited'
}

export enum PlaceSearchErrorType {
  PARAMETER_ERROR = 'parameterError',
  SERVICE_UNAVAILABLE = 'serviceUnavailable',
  AUTHENTICATION_FAILED = 'authenticationFailed',
  QUOTA_EXCEEDED = 'quotaExceeded',
  ZERO_RESULT = 'zeroResult',
  NETWORK_ERROR = 'networkError',
  LOCATION_UNAVAILABLE = 'locationUnavailable',
  ROUTE_UNAVAILABLE = 'routeUnavailable',
  ROUTE_QUOTA_EXCEEDED = 'routeQuotaExceeded',
  ROUTE_SAME_ROAD_POINT = 'routeSameRoadPoint',
  UNKNOWN = 'unknown'
}

export interface PlaceLatLng {
  latitude: number;
  longitude: number;
}

export interface WalkingRouteSummary {
  distanceMeters: number;
  durationSeconds: number;
  distanceText: string;
  durationText: string;
  polyline: PlaceLatLng[];
  hasPolyline: boolean;
}

export interface NearbyPlace {
  siteId: string;
  name: string;
  address: string;
  category: ActivityCategory;
  categoryLabel: string;
  poiTypes: string[];
  location: PlaceLatLng | null;
  straightDistanceMeters: number | null;
  straightDistanceText: string;
  routeStatus: PlaceRouteStatus;
  route: WalkingRouteSummary | null;
  routeErrorType: PlaceSearchErrorType | null;
  routeFallbackText: string;
}

export interface PlaceSearchError {
  type: PlaceSearchErrorType;
  code: number;
  message: string;
}

export class PlaceServiceException extends Error {
  errorType: PlaceSearchErrorType;
  errorCode: number;

  constructor(type: PlaceSearchErrorType, code: number, message: string) {
    super(message);
    this.errorType = type;
    this.errorCode = code;
  }
}

export interface RawPoiLike {
  poiTypes?: string[];
}

export interface RawAddressComponentLike {
  countryName?: string;
  adminArea?: string;
  city?: string;
  district?: string;
  street?: string;
  streetNumber?: string;
  formatAddress?: string;
}

export interface RawSiteLike {
  siteId: string;
  name?: string;
  formatAddress?: string;
  addressComponent?: RawAddressComponentLike;
  location?: PlaceLatLng;
  distance?: number;
  poi?: RawPoiLike;
}

export interface RawRouteRoadLike {
  distance?: number;
  duration?: number;
  polyline?: PlaceLatLng[];
}

export interface RawRouteStepLike {
  distance?: number;
  duration?: number;
  roads?: RawRouteRoadLike[];
}

export interface RawRouteLike {
  steps?: RawRouteStepLike[];
  overviewPolyline?: PlaceLatLng[];
}

export interface RawRouteResultLike {
  routes?: RawRouteLike[];
}

export function getPoiTypesForActivity(category: ActivityCategory): string[] {
  switch (category) {
    case ActivityCategory.BOOKSTORE:
      return ['BOOKSTORE'];
    case ActivityCategory.CAFE:
      return ['COFFEE_TEA'];
    case ActivityCategory.CINEMA:
      return ['CINEMA'];
    case ActivityCategory.MUSEUM:
      return ['MUSEUM', 'ART_MUSEUM', 'GALLERY'];
    case ActivityCategory.PARK:
      return ['PARK'];
    case ActivityCategory.ATTRACTION:
      return ['TOURIST_ATTRACTION'];
    case ActivityCategory.SHOPPING_CENTER:
      return ['SHOPPING_CENTER'];
    case ActivityCategory.LIBRARY:
      return ['LIBRARY'];
    default:
      return [];
  }
}

export function documentedCafePoiTypes(): string[] {
  return ['CAFé', 'COFFEE_TEA'];
}

export function getCafePoiEncodingNote(): string {
  return '官方 POI 文档同时列出 CAFé 和 COFFEE_TEA；MVP 查询使用 ASCII 稳定值 COFFEE_TEA，避免非 ASCII 类型值在服务侧匹配不稳定。';
}

export function getActivityCategoryLabel(category: ActivityCategory): string {
  switch (category) {
    case ActivityCategory.BOOKSTORE:
      return '书店';
    case ActivityCategory.CAFE:
      return '咖啡馆';
    case ActivityCategory.CINEMA:
      return '电影院';
    case ActivityCategory.MUSEUM:
      return '博物馆/美术馆';
    case ActivityCategory.PARK:
      return '公园';
    case ActivityCategory.ATTRACTION:
      return '景点';
    case ActivityCategory.SHOPPING_CENTER:
      return '商场';
    case ActivityCategory.LIBRARY:
      return '图书馆';
    default:
      return '地点';
  }
}

export function formatStraightDistance(distanceMeters: number | null): string {
  if (distanceMeters === null || distanceMeters < 0) {
    return '直线距离暂缺';
  }
  return `直线距离 ${formatDistanceValue(distanceMeters)}`;
}

export function formatRouteDistance(distanceMeters: number): string {
  return `路线 ${formatDistanceValue(distanceMeters)}`;
}

export function formatWalkingDuration(durationSeconds: number): string {
  const totalMinutes: number = Math.max(1, Math.ceil(durationSeconds / 60));
  if (totalMinutes < 60) {
    return `步行约 ${totalMinutes} 分钟`;
  }

  const hours: number = Math.floor(totalMinutes / 60);
  const minutes: number = totalMinutes % 60;
  if (minutes === 0) {
    return `步行约 ${hours} 小时`;
  }
  return `步行约 ${hours} 小时 ${minutes} 分钟`;
}

export function buildRouteCacheKey(siteId: string, origin: PlaceLatLng, destination: PlaceLatLng): string {
  return `${siteId}:${coordinateKey(origin)}->${coordinateKey(destination)}`;
}

function formatDistanceValue(distanceMeters: number): string {
  if (distanceMeters < 1000) {
    return `${Math.round(distanceMeters)} m`;
  }
  const kilometers: number = Math.round(distanceMeters / 100) / 10;
  return `${kilometers.toFixed(1)} km`;
}

function coordinateKey(point: PlaceLatLng): string {
  return `${roundCoordinate(point.latitude)},${roundCoordinate(point.longitude)}`;
}

function roundCoordinate(value: number): string {
  const scaled: number = Math.round(value * 100000) / 100000;
  return scaled.toFixed(5);
}
