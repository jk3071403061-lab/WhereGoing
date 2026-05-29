import { geoLocationManager } from '@kit.LocationKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { LocationResult, LocationError, LocationErrorType } from '../model/LocationState';

/** 错误码映射 */
const ERROR_SERVICE_UNAVAILABLE = 3301000;
const ERROR_SWITCH_OFF = 3301100;
const ERROR_LOCATION_FAILED = 3301200;
const ERROR_PERMISSION_DENIED = 201;

/** 默认定位超时 15 秒 */
const DEFAULT_LOCATING_TIMEOUT_MS = 15000;

/**
 * 定位服务 —— 封装 geoLocationManager 的一次性当前位置获取。
 * 不处理权限弹窗（属于 ViewModel 职责），只负责调用和错误归类。
 */
export class LocationService {
  /**
   * 检查系统位置开关是否开启。
   * 返回 false 时不应继续定位。
   */
  static isLocationEnabled(): boolean {
    try {
      return geoLocationManager.isLocationEnabled();
    } catch (_err) {
      return false;
    }
  }

  /**
   * 单次获取当前位置，返回 Promise。
   * 调用前必须已持有 ohos.permission.APPROXIMATELY_LOCATION 授权。
   */
  static getCurrentLocation(): Promise<LocationResult> {
    return new Promise<LocationResult>((resolve, reject) => {
      const request: geoLocationManager.SingleLocationRequest = {
        locatingPriority: geoLocationManager.LocatingPriority.PRIORITY_LOCATING_SPEED,
        locatingTimeoutMs: DEFAULT_LOCATING_TIMEOUT_MS
      };

      try {
        geoLocationManager.getCurrentLocation(request).then(
          (location: geoLocationManager.Location) => {
            resolve({
              latitude: location.latitude,
              longitude: location.longitude,
              accuracy: location.accuracy,
              timestamp: location.timeStamp
            });
          }
        ).catch((err: BusinessError) => {
          reject(LocationService.classifyError(err));
        });
      } catch (err) {
        const bizErr = err as BusinessError;
        reject(LocationService.classifyError(bizErr));
      }
    });
  }

  private static classifyError(err: BusinessError): LocationError {
    const code = err.code;
    switch (code) {
      case ERROR_PERMISSION_DENIED:
        return { type: LocationErrorType.PERMISSION_DENIED, code, message: err.message };
      case ERROR_SERVICE_UNAVAILABLE:
        return { type: LocationErrorType.SERVICE_UNAVAILABLE, code, message: err.message };
      case ERROR_SWITCH_OFF:
        return { type: LocationErrorType.LOCATION_SWITCH_OFF, code, message: err.message };
      case ERROR_LOCATION_FAILED:
        return { type: LocationErrorType.LOCATION_FAILED, code, message: err.message };
      default:
        return { type: LocationErrorType.UNKNOWN, code, message: err.message };
    }
  }
}
