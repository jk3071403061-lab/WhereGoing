import localUnitTest from './LocalUnit.test';
import locationStateTest from './LocationState.test';
import weatherStateTest from './WeatherState.test';
import weatherDecisionEngineTest from './WeatherDecisionEngine.test';
import weatherServiceErrorTest from './WeatherServiceError.test';
import qWeatherMapperTest from './QWeatherMapper.test';
import homeWeatherStateTest from './HomeWeatherState.test';
import homeWeatherViewModelTest from './HomeWeatherViewModel.test';

export default function testsuite() {
  localUnitTest();
  locationStateTest();
  weatherStateTest();
  weatherDecisionEngineTest();
  weatherServiceErrorTest();
  qWeatherMapperTest();
  homeWeatherStateTest();
  homeWeatherViewModelTest();
}
