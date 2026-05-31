import { common } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { navi } from '@kit.MapKit';
import { LocationResult } from '../model/LocationState';
import {
  NearbyPlace,
  PlaceLatLng,
  PlaceSearchError,
  PlaceSearchErrorType,
  PlaceServiceException,
  RawRouteLike,
  RawRouteResultLike,
  RawRouteRoadLike,
  RawRouteStepLike,
  WalkingRouteSummary,
  formatRouteDistance,
  formatWalkingDuration
} from '../model/PlaceState';

const ERR_PARAMETER = 401;
const ERR_INTERNAL = 1002600001;
const ERR_CONNECT_SERVER = 1002600002;
const ERR_AUTH_FAILED = 1002600003;
const ERR_MAP_PERMISSION_DISABLED = 1002600004;
const ERR_QUOTA = 1002600006;
const ERR_QPS = 1002600007;
const ERR_ARREARS = 1002600008;
const ERR_NO_PACKAGE = 1002600009;
const ERR_BUSY = 1002600010;
const ERR_SERVER = 1002600011;
const ERR_UNKNOWN_MAP = 1002600999;
const ERR_CROSS_REGION = 1002602002;
const ERR_DISTANCE_LIMIT = 1002602004;
const ERR_NOT_NAVIGABLE = 1002602005;
const ERR_SAME_ROAD_POINT = 1002602006;
const ERR_UNKNOWN = -1;

export class WalkingRouteService {
  static async getWalkingRoute(
    context: common.Context,
    origin: LocationResult,
    target: NearbyPlace
  ): Promise<WalkingRouteSummary> {
    if (target.location === null) {
      throw new PlaceServiceException(
        PlaceSearchErrorType.ROUTE_UNAVAILABLE,
        ERR_UNKNOWN,
        '地点坐标暂缺，路线暂不可用。'
      );
    }

    const params: navi.RouteParams = {
      origins: [{
        latitude: origin.latitude,
        longitude: origin.longitude,
        accuracy: origin.accuracy,
        timestamp: origin.timestamp
      }],
      destination: {
        latitude: target.location.latitude,
        longitude: target.location.longitude
      },
      language: 'zh_CN'
    };

    try {
      const result: navi.RouteResult = await navi.getWalkingRoutes(context, params);
      const summary: WalkingRouteSummary | null =
        WalkingRouteService.normalizeRouteResult(result as RawRouteResultLike);
      if (summary === null) {
        throw new PlaceServiceException(
          PlaceSearchErrorType.ROUTE_UNAVAILABLE,
          ERR_NOT_NAVIGABLE,
          '路线暂时算不出来。'
        );
      }
      return summary;
    } catch (err) {
      if (err instanceof PlaceServiceException) {
        throw err;
      }
      throw WalkingRouteService.toException(err as BusinessError);
    }
  }

  static toException(err: BusinessError): PlaceServiceException {
    const classified: PlaceSearchError = WalkingRouteService.classifyError(err);
    return new PlaceServiceException(classified.type, classified.code, classified.message);
  }

  static classifyError(err: BusinessError): PlaceSearchError {
    const code: number = err.code === undefined ? ERR_UNKNOWN : err.code;
    switch (code) {
      case ERR_PARAMETER:
        return { type: PlaceSearchErrorType.PARAMETER_ERROR, code, message: '路线参数异常，请稍后再试。' };
      case ERR_AUTH_FAILED:
        return { type: PlaceSearchErrorType.AUTHENTICATION_FAILED, code, message: '路线服务暂不可用。' };
      case ERR_MAP_PERMISSION_DISABLED:
        return { type: PlaceSearchErrorType.SERVICE_UNAVAILABLE, code, message: '路线服务暂不可用。' };
      case ERR_QUOTA:
      case ERR_QPS:
        return { type: PlaceSearchErrorType.ROUTE_QUOTA_EXCEEDED, code, message: '路线服务繁忙，先看看地点。' };
      case ERR_CROSS_REGION:
      case ERR_DISTANCE_LIMIT:
      case ERR_NOT_NAVIGABLE:
        return { type: PlaceSearchErrorType.ROUTE_UNAVAILABLE, code, message: '路线暂时算不出来。' };
      case ERR_SAME_ROAD_POINT:
        return { type: PlaceSearchErrorType.ROUTE_SAME_ROAD_POINT, code, message: '就在附近，路线暂时算不出来。' };
      case ERR_INTERNAL:
      case ERR_CONNECT_SERVER:
      case ERR_ARREARS:
      case ERR_NO_PACKAGE:
      case ERR_BUSY:
      case ERR_SERVER:
      case ERR_UNKNOWN_MAP:
        return { type: PlaceSearchErrorType.NETWORK_ERROR, code, message: '路线查询失败，请稍后重试。' };
      default:
        return { type: PlaceSearchErrorType.UNKNOWN, code, message: '路线查询失败，请稍后重试。' };
    }
  }

  static normalizeRouteResult(result: RawRouteResultLike): WalkingRouteSummary | null {
    if (result.routes === undefined || result.routes.length === 0) {
      return null;
    }
    return WalkingRouteService.normalizeRoute(result.routes[0]);
  }

  static normalizeRoute(route: RawRouteLike): WalkingRouteSummary | null {
    const steps: RawRouteStepLike[] = route.steps === undefined ? [] : route.steps;
    const distanceMeters: number = WalkingRouteService.sumStepMetric(steps, true);
    const durationSeconds: number = WalkingRouteService.sumStepMetric(steps, false);
    if (distanceMeters <= 0 || durationSeconds <= 0) {
      return null;
    }

    const polyline: PlaceLatLng[] =
      route.overviewPolyline !== undefined && route.overviewPolyline.length >= 2 ?
        WalkingRouteService.copyPolyline(route.overviewPolyline) :
        WalkingRouteService.mergeRoadPolylines(steps);

    return {
      distanceMeters,
      durationSeconds,
      distanceText: formatRouteDistance(distanceMeters),
      durationText: formatWalkingDuration(durationSeconds),
      polyline,
      hasPolyline: polyline.length >= 2
    };
  }

  private static sumStepMetric(steps: RawRouteStepLike[], isDistance: boolean): number {
    let hasStepMetric: boolean = false;
    let total: number = 0;

    for (let i = 0; i < steps.length; i++) {
      const stepMetric: number | undefined = isDistance ? steps[i].distance : steps[i].duration;
      if (stepMetric !== undefined) {
        hasStepMetric = true;
        total += stepMetric;
      }
    }

    if (hasStepMetric) {
      return total;
    }

    for (let i = 0; i < steps.length; i++) {
      const roads: RawRouteRoadLike[] = steps[i].roads === undefined ? [] : steps[i].roads!;
      for (let j = 0; j < roads.length; j++) {
        const roadMetric: number | undefined = isDistance ? roads[j].distance : roads[j].duration;
        if (roadMetric !== undefined) {
          total += roadMetric;
        }
      }
    }

    return total;
  }

  private static mergeRoadPolylines(steps: RawRouteStepLike[]): PlaceLatLng[] {
    const result: PlaceLatLng[] = [];
    for (let i = 0; i < steps.length; i++) {
      const roads: RawRouteRoadLike[] = steps[i].roads === undefined ? [] : steps[i].roads!;
      for (let j = 0; j < roads.length; j++) {
        const points: PlaceLatLng[] = roads[j].polyline === undefined ? [] : roads[j].polyline!;
        for (let k = 0; k < points.length; k++) {
          if (result.length === 0 || !WalkingRouteService.samePoint(result[result.length - 1], points[k])) {
            result.push({ latitude: points[k].latitude, longitude: points[k].longitude });
          }
        }
      }
    }
    return result;
  }

  private static copyPolyline(points: PlaceLatLng[]): PlaceLatLng[] {
    const result: PlaceLatLng[] = [];
    for (let i = 0; i < points.length; i++) {
      result.push({ latitude: points[i].latitude, longitude: points[i].longitude });
    }
    return result;
  }

  private static samePoint(left: PlaceLatLng, right: PlaceLatLng): boolean {
    return left.latitude === right.latitude && left.longitude === right.longitude;
  }
}
