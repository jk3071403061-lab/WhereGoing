import { common } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { mapCommon, site } from '@kit.MapKit';
import { LocationResult } from '../model/LocationState';
import { ActivityCategory } from '../model/WeatherState';
import {
  DEFAULT_PLACE_SEARCH_PAGE_SIZE,
  DEFAULT_PLACE_SEARCH_RADIUS_METERS,
  NearbyPlace,
  PlaceLatLng,
  PlaceRouteStatus,
  PlaceSearchError,
  PlaceSearchErrorType,
  PlaceServiceException,
  RawAddressComponentLike,
  RawSiteLike,
  formatStraightDistance,
  getActivityCategoryLabel,
  getPoiTypesForActivity
} from '../model/PlaceState';

const ERR_PARAMETER = 401;
const ERR_INTERNAL = 1002600001;
const ERR_CONNECT_SERVER = 1002600002;
const ERR_AUTH_FAILED = 1002600003;
const ERR_MAP_PERMISSION_DISABLED = 1002600004;
const ERR_ZERO_RESULT = 1002603001;
const ERR_UNKNOWN = -1;

export class PlaceSearchService {
  static async searchNearby(
    context: common.Context,
    location: LocationResult,
    category: ActivityCategory,
    radiusMeters: number = DEFAULT_PLACE_SEARCH_RADIUS_METERS,
    pageSize: number = DEFAULT_PLACE_SEARCH_PAGE_SIZE
  ): Promise<NearbyPlace[]> {
    const params: site.NearbySearchParams = {
      location: PlaceSearchService.toLatLng(location),
      radius: radiusMeters,
      pageSize,
      pageIndex: 1,
      language: 'zh_CN',
      poiTypes: getPoiTypesForActivity(category)
    };

    try {
      const result: site.NearbySearchResult = await site.nearbySearch(context, params);
      const sites: site.Site[] = result.sites === undefined ? [] : result.sites;
      return PlaceSearchService.normalizeSites(sites as RawSiteLike[], category);
    } catch (err) {
      if (err instanceof PlaceServiceException) {
        throw err;
      }
      throw PlaceSearchService.toException(err as BusinessError);
    }
  }

  static toException(err: BusinessError): PlaceServiceException {
    const classified: PlaceSearchError = PlaceSearchService.classifyError(err);
    return new PlaceServiceException(classified.type, classified.code, classified.message);
  }

  static classifyError(err: BusinessError): PlaceSearchError {
    const code: number = err.code === undefined ? ERR_UNKNOWN : err.code;
    switch (code) {
      case ERR_PARAMETER:
        return { type: PlaceSearchErrorType.PARAMETER_ERROR, code, message: '地点参数异常，请稍后再试。' };
      case ERR_AUTH_FAILED:
        return { type: PlaceSearchErrorType.AUTHENTICATION_FAILED, code, message: '地点服务暂不可用。' };
      case ERR_MAP_PERMISSION_DISABLED:
        return { type: PlaceSearchErrorType.SERVICE_UNAVAILABLE, code, message: '地点服务暂不可用。' };
      case ERR_ZERO_RESULT:
        return { type: PlaceSearchErrorType.ZERO_RESULT, code, message: '附近暂时没找到合适地点。' };
      case ERR_INTERNAL:
      case ERR_CONNECT_SERVER:
        return { type: PlaceSearchErrorType.NETWORK_ERROR, code, message: '地点查询失败，请稍后重试。' };
      default:
        return { type: PlaceSearchErrorType.UNKNOWN, code, message: '地点查询失败，请稍后重试。' };
    }
  }

  static normalizeSites(sites: RawSiteLike[], category: ActivityCategory): NearbyPlace[] {
    const result: NearbyPlace[] = [];
    const seenIds: string[] = [];
    for (let i = 0; i < sites.length; i++) {
      if (seenIds.indexOf(sites[i].siteId) >= 0) {
        continue;
      }
      seenIds.push(sites[i].siteId);
      result.push(PlaceSearchService.normalizeSite(sites[i], category));
    }

    result.sort((left: NearbyPlace, right: NearbyPlace): number => {
      const leftDistance: number = left.straightDistanceMeters === null ? Number.MAX_VALUE : left.straightDistanceMeters;
      const rightDistance: number = right.straightDistanceMeters === null ? Number.MAX_VALUE : right.straightDistanceMeters;
      return leftDistance - rightDistance;
    });
    return result;
  }

  static normalizeSite(raw: RawSiteLike, category: ActivityCategory): NearbyPlace {
    const name: string = raw.name !== undefined && raw.name.length > 0 ? raw.name : '未命名地点';
    const address: string = PlaceSearchService.addressFor(raw);
    const distance: number | null = raw.distance === undefined ? null : raw.distance;
    const location: PlaceLatLng | null = raw.location === undefined ? null : {
      latitude: raw.location.latitude,
      longitude: raw.location.longitude
    };
    const poiTypes: string[] = raw.poi !== undefined && raw.poi.poiTypes !== undefined && raw.poi.poiTypes.length > 0 ?
      raw.poi.poiTypes : getPoiTypesForActivity(category);

    return {
      siteId: raw.siteId,
      name,
      address,
      category,
      categoryLabel: getActivityCategoryLabel(category),
      poiTypes,
      location,
      straightDistanceMeters: distance,
      straightDistanceText: formatStraightDistance(distance),
      routeStatus: location === null ? PlaceRouteStatus.UNAVAILABLE : PlaceRouteStatus.LOADING,
      route: null,
      routeErrorType: null,
      routeFallbackText: location === null ? '地点坐标暂缺，路线暂不可用' : ''
    };
  }

  static toLatLng(location: LocationResult): mapCommon.LatLng {
    return {
      latitude: location.latitude,
      longitude: location.longitude
    };
  }

  private static addressFor(raw: RawSiteLike): string {
    if (raw.formatAddress !== undefined && raw.formatAddress.length > 0) {
      return raw.formatAddress;
    }

    if (raw.addressComponent !== undefined) {
      const component: RawAddressComponentLike = raw.addressComponent;
      if (component.formatAddress !== undefined && component.formatAddress.length > 0) {
        return component.formatAddress;
      }

      const parts: string[] = [];
      PlaceSearchService.pushAddressPart(parts, component.city);
      PlaceSearchService.pushAddressPart(parts, component.district);
      PlaceSearchService.pushAddressPart(parts, component.street);
      PlaceSearchService.pushAddressPart(parts, component.streetNumber);
      if (parts.length > 0) {
        return parts.join(' ');
      }
    }

    return '地址暂缺';
  }

  private static pushAddressPart(parts: string[], value?: string): void {
    if (value !== undefined && value.length > 0) {
      parts.push(value);
    }
  }
}
