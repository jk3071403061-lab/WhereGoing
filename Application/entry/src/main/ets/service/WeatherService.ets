import { BusinessError } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { importObject, WeatherProxy, WeatherProxyPayload } from 'cloud_objects';
import {
  WeatherSnapshot,
  WeatherServiceError,
  WeatherServiceException,
  WeatherErrorCategory
} from '../model/WeatherState';
import { LocationResult } from '../model/LocationState';
import { QWeatherMapper } from './QWeatherMapper';

const ERR_PARAMETER = 401;
const ERR_UNKNOWN = -1;
const HILOG_DOMAIN = 0x0000;
const TAG = '[WeatherService]';

/**
 * Weather provider facade. The application sends location only; credentials
 * stay inside the deployed weather-proxy cloud object configuration.
 */
export class WeatherService {
  private static proxy: WeatherProxy = importObject(WeatherProxy);

  static async fetchWeather(location: LocationResult): Promise<WeatherSnapshot> {
    try {
      const payload: WeatherProxyPayload =
        await WeatherService.proxy.fetchWeather(location.latitude, location.longitude);
      return QWeatherMapper.buildSnapshot(location, payload);
    } catch (err) {
      const bizErr = err as BusinessError;
      hilog.error(
        HILOG_DOMAIN,
        TAG,
        'Weather request failed. Code: %{public}d, message: %{public}s',
        bizErr.code === undefined ? ERR_UNKNOWN : bizErr.code,
        bizErr.message
      );
      throw WeatherService.toException(bizErr);
    }
  }

  static toException(err: BusinessError): WeatherServiceException {
    const classified = WeatherService.classifyError(err);
    return new WeatherServiceException(classified.category, classified.code, classified.message);
  }

  static classifyError(err: BusinessError): WeatherServiceError {
    const code = err.code === undefined ? ERR_UNKNOWN : err.code;
    if (code === ERR_PARAMETER) {
      return {
        category: WeatherErrorCategory.PARAMETER_ERROR,
        code,
        message: '位置参数无效，无法获取天气数据。'
      };
    }
    return {
      category: WeatherErrorCategory.NETWORK_ERROR,
      code,
      message: '天气数据暂时不可用，请稍后重试。'
    };
  }
}
