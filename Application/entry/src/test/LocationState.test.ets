import { describe, beforeAll, beforeEach, afterEach, afterAll, it, expect } from '@ohos/hypium';
import { PageState, LocationErrorType, LocationResult, LocationError } from '../main/ets/model/LocationState';

export default function locationStateTest() {
  describe('LocationState_Model', () => {

    /**
     * PageState 枚举值 —— 确保七种页面状态合同不被意外修改。
     */
    describe('PageState', () => {
      it('should_have_GUIDE_as_initial_state', 0, () => {
        expect(PageState.GUIDE).assertEqual('guide');
      });

      it('should_have_REQUESTING_PERMISSION', 0, () => {
        expect(PageState.REQUESTING_PERMISSION).assertEqual('requestingPermission');
      });

      it('should_have_LOCATING', 0, () => {
        expect(PageState.LOCATING).assertEqual('locating');
      });

      it('should_have_READY', 0, () => {
        expect(PageState.READY).assertEqual('ready');
      });

      it('should_have_PERMISSION_DENIED', 0, () => {
        expect(PageState.PERMISSION_DENIED).assertEqual('permissionDenied');
      });

      it('should_have_LOCATION_UNAVAILABLE', 0, () => {
        expect(PageState.LOCATION_UNAVAILABLE).assertEqual('locationUnavailable');
      });

      it('should_have_LOCATION_ERROR', 0, () => {
        expect(PageState.LOCATION_ERROR).assertEqual('locationError');
      });

      it('should_distinguish_PERMISSION_DENIED_from_LOCATION_ERROR', 0, () => {
        // D2 核心合同：权限拒绝和普通定位失败必须是两个不同状态
        expect(PageState.PERMISSION_DENIED).not().assertEqual(PageState.LOCATION_ERROR);
        expect(PageState.PERMISSION_DENIED).not().assertEqual(PageState.LOCATION_UNAVAILABLE);
      });
    });

    /**
     * LocationErrorType 枚举值 —— 确保五种错误分类不被意外修改。
     */
    describe('LocationErrorType', () => {
      it('should_have_PERMISSION_DENIED_type', 0, () => {
        expect(LocationErrorType.PERMISSION_DENIED).assertEqual('permissionDenied');
      });

      it('should_have_LOCATION_SWITCH_OFF_type', 0, () => {
        expect(LocationErrorType.LOCATION_SWITCH_OFF).assertEqual('locationSwitchOff');
      });

      it('should_have_SERVICE_UNAVAILABLE_type', 0, () => {
        expect(LocationErrorType.SERVICE_UNAVAILABLE).assertEqual('serviceUnavailable');
      });

      it('should_have_LOCATION_FAILED_type', 0, () => {
        expect(LocationErrorType.LOCATION_FAILED).assertEqual('locationFailed');
      });

      it('should_have_UNKNOWN_type', 0, () => {
        expect(LocationErrorType.UNKNOWN).assertEqual('unknown');
      });
    });

    /**
     * LocationResult 接口合同 —— 确保 WGS-84 坐标字段不被意外修改。
     */
    describe('LocationResult', () => {
      it('should_accept_valid_WGS84_coordinates', 0, () => {
        const result: LocationResult = {
          latitude: 31.2304,
          longitude: 121.4737,
          accuracy: 50,
          timestamp: 1716710400000
        };
        expect(result.latitude).assertEqual(31.2304);
        expect(result.longitude).assertEqual(121.4737);
        expect(result.accuracy).assertEqual(50);
        expect(typeof result.timestamp).assertEqual('number');
      });
    });

    /**
     * LocationError 接口合同 —— 确保 ViewModel 消费错误时字段类型一致。
     */
    describe('LocationError', () => {
      it('should_hold_error_type_code_and_message', 0, () => {
        const err: LocationError = {
          type: LocationErrorType.PERMISSION_DENIED,
          code: 201,
          message: 'Permission denied'
        };
        expect(err.type).assertEqual(LocationErrorType.PERMISSION_DENIED);
        expect(err.code).assertEqual(201);
        expect(typeof err.message).assertEqual('string');
      });
    });
  });
}
