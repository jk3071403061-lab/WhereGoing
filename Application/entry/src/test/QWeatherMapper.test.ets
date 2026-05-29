import { describe, it, expect } from '@ohos/hypium';
import { QWeatherMapper } from '../main/ets/service/QWeatherMapper';
import { LocationResult } from '../main/ets/model/LocationState';

const LOCATION: LocationResult = {
  latitude: 31.2304,
  longitude: 121.4737,
  accuracy: 30,
  timestamp: 1716710400000
};

export default function qWeatherMapperTest() {
  describe('QWeatherMapper', () => {
    it('should_map_qweather_datasets_to_existing_snapshot_contract', 0, () => {
      const snapshot = QWeatherMapper.buildSnapshot(LOCATION, {
        now: {
          code: '200',
          updateTime: '2026-05-27T09:00+08:00',
          now: {
            obsTime: '2026-05-27T08:50+08:00',
            temp: '24',
            feelsLike: '26',
            icon: '305',
            text: 'Light rain',
            vis: '8'
          }
        },
        hourly: {
          code: '200',
          hourly: [{
            fxTime: '2026-05-27T10:00+08:00',
            temp: '25',
            icon: '100',
            text: 'Sunny',
            pop: '20',
            precip: '0.0'
          }]
        },
        daily: {
          code: '200',
          daily: [{
            fxDate: '2026-05-27',
            sunrise: '05:00',
            sunset: '18:50',
            tempMax: '30',
            tempMin: '20',
            uvIndex: '7'
          }]
        },
        minutely: {
          code: '200',
          summary: 'Rain in the next hour',
          minutely: [{
            fxTime: '2026-05-27T09:05+08:00',
            precip: '0.6',
            type: 'rain'
          }]
        },
        alerts: {
          metadata: {
            attributions: ['QWeather', 'Current alert information may be delayed.']
          },
          alerts: [{
            id: 'warning-1',
            headline: 'Rainstorm warning',
            eventType: { code: '1003', name: 'Rainstorm' },
            color: { code: 'yellow' },
            severity: 'moderate',
            description: 'Avoid outdoor activity.'
          }]
        },
        air: {
          indexes: [{
            code: 'cn-mee',
            aqi: 221,
            level: '5',
            category: 'Heavy'
          }]
        },
        geo: {
          code: '200',
          location: [{ name: 'Shanghai' }]
        },
        fetchedAt: 1779843600000
      });

      expect(snapshot.current!.conditionType).assertEqual(18);
      expect(snapshot.current!.uvIndexValue).assertEqual(7);
      expect(snapshot.current!.aqiCategory).assertEqual(5);
      expect(snapshot.current!.aqiValue).assertEqual(221);
      expect(snapshot.hourly![0].conditionType).assertEqual(1);
      expect(snapshot.hourly![0].precipitationProbability).assertEqual(20);
      expect(snapshot.minute![0].precipitationIntensity).assertEqual(0.6);
      expect(snapshot.daily!.highTemperature).assertEqual(30);
      expect(snapshot.alerts![0].title).assertEqual('Rainstorm warning');
      expect(snapshot.alerts![0].attributions![1]).assertEqual('Current alert information may be delayed.');
      expect(snapshot.cityName).assertEqual('Shanghai');
    });

    it('should_keep_optional_datasets_absent_and_map_sunny_condition', 0, () => {
      const snapshot = QWeatherMapper.buildSnapshot(LOCATION, {
        now: {
          code: '200',
          now: {
            obsTime: '2026-05-27T08:50+08:00',
            temp: '24',
            feelsLike: '24',
            icon: '100',
            text: 'Sunny',
            vis: '20'
          }
        },
        hourly: null,
        daily: null,
        minutely: null,
        alerts: null,
        air: null,
        geo: null,
        fetchedAt: 1779843600000
      });

      expect(snapshot.current!.conditionType).assertEqual(1);
      expect(snapshot.current!.uvIndexValue).assertEqual(0);
      expect(snapshot.hourly === null).assertEqual(true);
      expect(snapshot.minute === null).assertEqual(true);
      expect(snapshot.alerts === null).assertEqual(true);
      expect(snapshot.cityName === null).assertEqual(true);
    });

    it('should_select_daily_matching_current_observation_date', 0, () => {
      const snapshot = QWeatherMapper.buildSnapshot(LOCATION, {
        now: {
          code: '200',
          updateTime: '2026-05-28T21:00+08:00',
          now: {
            obsTime: '2026-05-28T21:08+08:00',
            temp: '24',
            feelsLike: '24',
            icon: '100',
            text: 'Sunny',
            vis: '20'
          }
        },
        hourly: null,
        daily: {
          code: '200',
          daily: [
            {
              fxDate: '2026-05-28',
              sunrise: '05:00',
              sunset: '18:50',
              tempMax: '30',
              tempMin: '20',
              uvIndex: '7'
            },
            {
              fxDate: '2026-05-29',
              sunrise: '05:01',
              sunset: '18:49',
              tempMax: '31',
              tempMin: '21',
              uvIndex: '8'
            }
          ]
        },
        minutely: null,
        alerts: null,
        air: null,
        geo: null,
        fetchedAt: 1779843600000
      });

      expect(snapshot.daily === null).assertEqual(false);
      expect(snapshot.daily!.highTemperature).assertEqual(30);
      expect(snapshot.daily!.lowTemperature).assertEqual(20);
    });

    it('should_not_use_tomorrow_daily_when_today_missing', 0, () => {
      const snapshot = QWeatherMapper.buildSnapshot(LOCATION, {
        now: {
          code: '200',
          updateTime: '2026-05-28T21:00+08:00',
          now: {
            obsTime: '2026-05-28T21:08+08:00',
            temp: '24',
            feelsLike: '24',
            icon: '100',
            text: 'Sunny',
            vis: '20'
          }
        },
        hourly: null,
        daily: {
          code: '200',
          daily: [
            {
              fxDate: '2026-05-29',
              sunrise: '05:01',
              sunset: '18:49',
              tempMax: '31',
              tempMin: '21',
              uvIndex: '8'
            }
          ]
        },
        minutely: null,
        alerts: null,
        air: null,
        geo: null,
        fetchedAt: 1779843600000
      });

      expect(snapshot.daily === null).assertEqual(true);
    });

    it('should_parse_daily_sunset_with_timezone_offset', 0, () => {
      const snapshot = QWeatherMapper.buildSnapshot(LOCATION, {
        now: {
          code: '200',
          updateTime: '2026-05-28T21:00+08:00',
          now: {
            obsTime: '2026-05-28T21:08+08:00',
            temp: '24',
            feelsLike: '24',
            icon: '100',
            text: 'Sunny',
            vis: '20'
          }
        },
        hourly: null,
        daily: {
          code: '200',
          daily: [
            {
              fxDate: '2026-05-28',
              sunrise: '05:00',
              sunset: '18:50',
              tempMax: '30',
              tempMin: '20',
              uvIndex: '7'
            }
          ]
        },
        minutely: null,
        alerts: null,
        air: null,
        geo: null,
        fetchedAt: 1779843600000
      });

      expect(snapshot.daily === null).assertEqual(false);
      expect(snapshot.daily!.sunset === null).assertEqual(false);
      const expectedSunset = new Date('2026-05-28T18:50:00+08:00').getTime();
      expect(snapshot.daily!.sunset!).assertEqual(expectedSunset);
    });

    it('should_return_null_for_invalid_daily_time', 0, () => {
      const snapshot = QWeatherMapper.buildSnapshot(LOCATION, {
        now: {
          code: '200',
          updateTime: '2026-05-28T21:00+08:00',
          now: {
            obsTime: '2026-05-28T21:08+08:00',
            temp: '24',
            feelsLike: '24',
            icon: '100',
            text: 'Sunny',
            vis: '20'
          }
        },
        hourly: null,
        daily: {
          code: '200',
          daily: [
            {
              fxDate: '2026-05-28',
              sunrise: '05:00',
              sunset: '',
              tempMax: '30',
              tempMin: '20',
              uvIndex: '7'
            }
          ]
        },
        minutely: null,
        alerts: null,
        air: null,
        geo: null,
        fetchedAt: 1779843600000
      });

      expect(snapshot.daily === null).assertEqual(false);
      expect(snapshot.daily!.sunset === null).assertEqual(true);
      expect(snapshot.daily!.sunrise === null).assertEqual(false);
    });
  });
}
