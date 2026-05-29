import { describe, it, expect } from '@ohos/hypium';
import { BusinessError } from '@kit.BasicServicesKit';
import { WeatherService } from '../main/ets/service/WeatherService';
import { WeatherErrorCategory } from '../main/ets/model/WeatherState';

export default function weatherServiceErrorTest() {
  describe('WeatherService_Error_Classification', () => {
    it('should_classify_invalid_request_as_PARAMETER_ERROR', 0, () => {
      const err: BusinessError = { code: 401, name: '', message: 'Invalid request' };
      const result = WeatherService.classifyError(err);
      expect(result.category).assertEqual(WeatherErrorCategory.PARAMETER_ERROR);
      expect(result.code).assertEqual(401);
    });

    it('should_classify_cloud_transport_failure_as_NETWORK_ERROR', 0, () => {
      const err: BusinessError = { code: 1008300001, name: '', message: 'Cloud request failed' };
      const result = WeatherService.classifyError(err);
      expect(result.category).assertEqual(WeatherErrorCategory.NETWORK_ERROR);
      expect(result.code).assertEqual(1008300001);
    });

    it('should_not_report_legacy_weather_capability_as_not_configured', 0, () => {
      const err: BusinessError = {
        code: 1011900001, name: '', message: 'Legacy Weather Service capability error'
      };
      const result = WeatherService.classifyError(err);
      expect(result.category).assertEqual(WeatherErrorCategory.NETWORK_ERROR);
    });
  });
}
