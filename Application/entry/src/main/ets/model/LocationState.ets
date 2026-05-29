/**
 * 阶段一定位状态合同 —— 页面与定位服务之间的最小接口。
 * 下一阶段可直接从 ready 态取出 WGS-84 坐标发起天气请求。
 */

/** 页面 UI 状态 */
export enum PageState {
  GUIDE = 'guide',
  REQUESTING_PERMISSION = 'requestingPermission',
  LOCATING = 'locating',
  READY = 'ready',
  PERMISSION_DENIED = 'permissionDenied',
  LOCATION_UNAVAILABLE = 'locationUnavailable',
  LOCATION_ERROR = 'locationError'
}

/** 定位失败原因分类 */
export enum LocationErrorType {
  PERMISSION_DENIED = 'permissionDenied',
  LOCATION_SWITCH_OFF = 'locationSwitchOff',
  SERVICE_UNAVAILABLE = 'serviceUnavailable',
  LOCATION_FAILED = 'locationFailed',
  UNKNOWN = 'unknown'
}

/** 成功位置的输出合同 —— WGS-84 语义，不做坐标转换 */
export interface LocationResult {
  latitude: number;
  longitude: number;
  accuracy: number;
  timestamp: number;
}

/** 定位失败的错误信息 */
export interface LocationError {
  type: LocationErrorType;
  code: number;
  message: string;
}

/** ViewModel 向外暴露的不可变状态快照 */
export interface LocationUiState {
  pageState: PageState;
  location: LocationResult | null;
  error: LocationError | null;
}
