import {
  WeatherLoadState,
  WeatherDecision,
  WeatherServiceError,
  WeatherServiceException,
  WeatherErrorCategory,
  WeatherUiState
} from '../model/WeatherState';
import { LocationResult } from '../model/LocationState';
import { WeatherService } from '../service/WeatherService';
import { WeatherDecisionEngine } from '../domain/WeatherDecisionEngine';

@ObservedV2
export class WeatherViewModel {
  @Trace loadState: WeatherLoadState = WeatherLoadState.IDLE;
  @Trace decision: WeatherDecision | null = null;
  @Trace error: WeatherServiceError | null = null;

  private lastLocation: LocationResult | null = null;

  async loadWeather(location: LocationResult): Promise<void> {
    this.lastLocation = location;
    this.loadState = WeatherLoadState.LOADING;
    this.error = null;
    this.decision = null;

    try {
      const snapshot = await WeatherService.fetchWeather(location);
      this.decision = WeatherDecisionEngine.decide(snapshot);
      this.loadState = WeatherLoadState.SUCCESS;
    } catch (err) {
      if (err instanceof WeatherServiceException) {
        const ex = err as WeatherServiceException;
        this.error = {
          category: ex.category,
          code: ex.errorCode,
          message: ex.message
        };
        if (ex.category === WeatherErrorCategory.CAPABILITY_NOT_CONFIGURED) {
          this.loadState = WeatherLoadState.CAPABILITY_BLOCKED;
        } else {
          this.loadState = WeatherLoadState.ERROR;
        }
      } else {
        this.error = {
          category: WeatherErrorCategory.UNKNOWN,
          code: -1,
          message: 'Unknown error'
        };
        this.loadState = WeatherLoadState.ERROR;
      }
    }
  }

  async retry(): Promise<void> {
    if (this.lastLocation) {
      await this.loadWeather(this.lastLocation);
    }
  }

  getState(): WeatherUiState {
    return {
      loadState: this.loadState,
      decision: this.decision,
      error: this.error
    };
  }
}
