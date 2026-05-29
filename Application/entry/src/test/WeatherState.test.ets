import { describe, it, expect } from '@ohos/hypium';
import {
  WeatherLoadState,
  WeatherErrorCategory,
  DecisionType,
  TimePrecision,
  ActivityCategory,
  ACTIVITY_DISPLAY_NAMES
} from '../main/ets/model/WeatherState';

export default function weatherStateTest() {
  describe('WeatherState_Contracts', () => {

    describe('WeatherLoadState', () => {
      it('should_have_IDLE', 0, () => {
        expect(WeatherLoadState.IDLE).assertEqual('idle');
      });
      it('should_have_LOADING', 0, () => {
        expect(WeatherLoadState.LOADING).assertEqual('loading');
      });
      it('should_have_SUCCESS', 0, () => {
        expect(WeatherLoadState.SUCCESS).assertEqual('success');
      });
      it('should_have_ERROR', 0, () => {
        expect(WeatherLoadState.ERROR).assertEqual('error');
      });
      it('should_have_CAPABILITY_BLOCKED', 0, () => {
        expect(WeatherLoadState.CAPABILITY_BLOCKED).assertEqual('capabilityBlocked');
      });
      it('should_distinguish_ERROR_from_CAPABILITY_BLOCKED', 0, () => {
        expect(WeatherLoadState.ERROR).not().assertEqual(WeatherLoadState.CAPABILITY_BLOCKED);
      });
    });

    describe('WeatherErrorCategory', () => {
      it('should_have_PARAMETER_ERROR', 0, () => {
        expect(WeatherErrorCategory.PARAMETER_ERROR).assertEqual('parameterError');
      });
      it('should_have_CAPABILITY_NOT_CONFIGURED', 0, () => {
        expect(WeatherErrorCategory.CAPABILITY_NOT_CONFIGURED).assertEqual('capabilityNotConfigured');
      });
      it('should_have_NO_DATA_FOR_LOCATION', 0, () => {
        expect(WeatherErrorCategory.NO_DATA_FOR_LOCATION).assertEqual('noDataForLocation');
      });
      it('should_have_NETWORK_ERROR', 0, () => {
        expect(WeatherErrorCategory.NETWORK_ERROR).assertEqual('networkError');
      });
      it('should_have_SYSTEM_ERROR', 0, () => {
        expect(WeatherErrorCategory.SYSTEM_ERROR).assertEqual('systemError');
      });
      it('should_have_UNKNOWN', 0, () => {
        expect(WeatherErrorCategory.UNKNOWN).assertEqual('unknown');
      });
    });

    describe('DecisionType', () => {
      it('should_have_ALERT', 0, () => {
        expect(DecisionType.ALERT).assertEqual('alert');
      });
      it('should_have_DUST', 0, () => {
        expect(DecisionType.DUST).assertEqual('dust');
      });
      it('should_have_HAZE', 0, () => {
        expect(DecisionType.HAZE).assertEqual('haze');
      });
      it('should_have_SNOW_OR_ICE', 0, () => {
        expect(DecisionType.SNOW_OR_ICE).assertEqual('snowOrIce');
      });
      it('should_have_RAIN', 0, () => {
        expect(DecisionType.RAIN).assertEqual('rain');
      });
      it('should_have_SUNLIGHT', 0, () => {
        expect(DecisionType.SUNLIGHT).assertEqual('sunlight');
      });
    });

    describe('TimePrecision', () => {
      it('should_have_MINUTE', 0, () => {
        expect(TimePrecision.MINUTE).assertEqual('minute');
      });
      it('should_have_HOUR', 0, () => {
        expect(TimePrecision.HOUR).assertEqual('hour');
      });
    });

    describe('ActivityCategory', () => {
      it('should_have_BOOKSTORE', 0, () => {
        expect(ActivityCategory.BOOKSTORE).assertEqual('BOOKSTORE');
      });
      it('should_have_CAFE', 0, () => {
        expect(ActivityCategory.CAFE).assertEqual('CAFE');
      });
      it('should_have_PARK', 0, () => {
        expect(ActivityCategory.PARK).assertEqual('PARK');
      });
      it('should_have_display_names_for_all_categories', 0, () => {
        const keys: ActivityCategory[] = [
          ActivityCategory.BOOKSTORE,
          ActivityCategory.CAFE,
          ActivityCategory.CINEMA,
          ActivityCategory.MUSEUM,
          ActivityCategory.PARK,
          ActivityCategory.ATTRACTION,
          ActivityCategory.SHOPPING_CENTER,
          ActivityCategory.LIBRARY
        ];
        for (let ki = 0; ki < keys.length; ki++) {
          const key = keys[ki];
          const name = ACTIVITY_DISPLAY_NAMES[key];
          expect(name !== undefined).assertEqual(true);
          expect(name.length > 0).assertEqual(true);
        }
      });
    });
  });
}
