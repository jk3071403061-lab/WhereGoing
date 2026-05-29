import { describe, it, expect } from '@ohos/hypium';
import { WeatherDecisionEngine } from '../main/ets/domain/WeatherDecisionEngine';
import {
  WeatherSnapshot,
  CurrentSnapshot,
  AlertSnapshot,
  MinuteSnapshot,
  HourlySnapshot,
  DailySnapshot,
  DecisionType,
  TimePrecision
} from '../main/ets/model/WeatherState';

/** 构造基础快照（晴，无风险） */
function baseSnapshot(): WeatherSnapshot {
  return {
    locationLatitude: 31.23,
    locationLongitude: 121.47,
    current: {
      conditionType: 1,
      conditionDescription: '晴',
      temperature: 25,
      apparentTemperature: 26,
      uvIndexValue: 5,
      uvCategory: 3,
      aqiCategory: null,
      aqiValue: null,
      visibility: 10,
      updateTime: Date.now()
    },
    hourly: null,
    minute: null,
    minuteSummary: null,
    daily: null,
    alerts: null,
    indices: null,
    cityName: null,
    metadata: null
  };
}

/** 替换 current 字段 */
function withCurrent(s: WeatherSnapshot, c: CurrentSnapshot): WeatherSnapshot {
  s.current = c;
  return s;
}

/** 设置 alerts */
function withAlerts(s: WeatherSnapshot, alerts: AlertSnapshot[] | null): WeatherSnapshot {
  s.alerts = alerts;
  return s;
}

/** 设置 minute */
function withMinute(s: WeatherSnapshot, minute: MinuteSnapshot[] | null): WeatherSnapshot {
  s.minute = minute;
  return s;
}

/** 设置 hourly */
function withHourly(s: WeatherSnapshot, hourly: HourlySnapshot[] | null): WeatherSnapshot {
  s.hourly = hourly;
  return s;
}

/** 设置 daily */
function withDaily(s: WeatherSnapshot, daily: DailySnapshot | null): WeatherSnapshot {
  s.daily = daily;
  return s;
}

/** 快捷构造特定 conditionType 的快照 */
function snapWithCondition(conditionType: number, desc: string): WeatherSnapshot {
  return withCurrent(baseSnapshot(), {
    conditionType: conditionType,
    conditionDescription: desc,
    temperature: 22,
    apparentTemperature: 22,
    uvIndexValue: 3,
    uvCategory: 2,
    aqiCategory: null,
    aqiValue: null,
    visibility: 10,
    updateTime: Date.now()
  });
}

export default function weatherDecisionEngineTest() {
  describe('WeatherDecisionEngine', () => {

    describe('DATA_LIMITED', () => {
      it('should_return_DATA_LIMITED_when_current_is_null', 0, () => {
        const s = baseSnapshot();
        s.current = null;
        const r = WeatherDecisionEngine.decide(s);
        expect(r.decisionType).assertEqual(DecisionType.DATA_LIMITED);
      });

      it('should_return_DATA_LIMITED_for_UNDEFINED_condition', 0, () => {
        const r = WeatherDecisionEngine.decide(snapWithCondition(0, '未定义'));
        expect(r.decisionType).assertEqual(DecisionType.DATA_LIMITED);
      });
    });

    describe('ALERT', () => {
      it('should_return_ALERT_when_alerts_exist', 0, () => {
        const s = withAlerts(baseSnapshot(), [{
          id: 'a1', title: '暴雨预警', level: 2, levelDescription: '黄色',
          type: 2, typeDescription: '暴雨', content: 'x',
          attributions: ['Warning attribution']
        }]);
        const r = WeatherDecisionEngine.decide(s);
        expect(r.decisionType).assertEqual(DecisionType.ALERT);
        expect(r.restrictOutdoor).assertEqual(true);
        expect(r.timePrecision).assertEqual(TimePrecision.SAFETY_RESTRICTION);
        expect(r.activeAlert === null).assertEqual(false);
        expect(r.activeAlert!.title).assertEqual('暴雨预警');
        expect(r.activeAlert!.attributions![0]).assertEqual('Warning attribution');
      });

      it('should_output_three_activities_for_ALERT', 0, () => {
        const s = withAlerts(baseSnapshot(), [{
          id: 'a1', title: '台风预警', level: 3, levelDescription: '橙色',
          type: 1, typeDescription: '台风', content: 'x'
        }]);
        const r = WeatherDecisionEngine.decide(s);
        expect(r.recommendedActivities.length).assertEqual(3);
      });
    });

    describe('DUST', () => {
      it('should_return_DUST_for_dust_conditions', 0, () => {
        const dusts: number[] = [56, 65, 66, 67];
        for (let di = 0; di < dusts.length; di++) {
          const r = WeatherDecisionEngine.decide(snapWithCondition(dusts[di], '沙尘'));
          expect(r.decisionType).assertEqual(DecisionType.DUST);
          expect(r.restrictOutdoor).assertEqual(true);
        }
      });
    });

    describe('FOG', () => {
      it('should_return_FOG_for_fog_conditions', 0, () => {
        const fogs: number[] = [11, 68, 69, 73, 74];
        for (let fi = 0; fi < fogs.length; fi++) {
          const s = snapWithCondition(fogs[fi], '雾');
          s.current!.visibility = 1.5;
          const r = WeatherDecisionEngine.decide(s);
          expect(r.decisionType).assertEqual(DecisionType.FOG);
          expect(r.restrictOutdoor).assertEqual(true);
        }
      });
    });

    describe('HAZE', () => {
      it('should_return_HAZE_for_haze_conditions', 0, () => {
        const hazes: number[] = [5, 37, 70, 71, 72];
        for (let hi = 0; hi < hazes.length; hi++) {
          const r = WeatherDecisionEngine.decide(snapWithCondition(hazes[hi], '霾'));
          expect(r.decisionType).assertEqual(DecisionType.HAZE);
          expect(r.restrictOutdoor).assertEqual(true);
        }
      });

      it('should_return_HAZE_for_HEAVY_AQI_without_haze_condition', 0, () => {
        const s = snapWithCondition(1, '晴');
        s.current!.aqiCategory = 5;
        s.current!.aqiValue = 250;
        const r = WeatherDecisionEngine.decide(s);
        expect(r.decisionType).assertEqual(DecisionType.HAZE);
        expect(r.restrictOutdoor).assertEqual(true);
      });

      it('should_NOT_output_AQI_value_when_AQI_missing', 0, () => {
        const r = WeatherDecisionEngine.decide(snapWithCondition(70, '中度霾'));
        expect(r.decisionType).assertEqual(DecisionType.HAZE);
      });
    });

    describe('SNOW_OR_ICE', () => {
      it('should_return_SNOW_OR_ICE_for_snow_ice_conditions', 0, () => {
        const snows: number[] = [22, 24, 25, 26, 29, 45, 54, 76];
        for (let si = 0; si < snows.length; si++) {
          const r = WeatherDecisionEngine.decide(snapWithCondition(snows[si], '冰雪'));
          expect(r.decisionType).assertEqual(DecisionType.SNOW_OR_ICE);
          expect(r.restrictOutdoor).assertEqual(true);
        }
      });
    });

    describe('RAIN', () => {
      it('should_return_RAIN_for_rain_conditions', 0, () => {
        const rains: number[] = [12, 15, 18, 46, 48];
        for (let ri = 0; ri < rains.length; ri++) {
          const r = WeatherDecisionEngine.decide(snapWithCondition(rains[ri], '雨'));
          expect(r.decisionType).assertEqual(DecisionType.RAIN);
        }
      });

      it('should_output_MINUTE_precision_when_rain_stops_and_stays_stopped', 0, () => {
        const now = Date.now();
        const s = snapWithCondition(18, '雨');
        // 分钟序列: 雨→雨→零→零→零（持续无降水）
        s.minute = [
          { date: now, precipitation: 2, precipitationIntensity: 0.5 },
          { date: now + 5 * 60000, precipitation: 2, precipitationIntensity: 0.3 },
          { date: now + 10 * 60000, precipitation: 0, precipitationIntensity: 0 },
          { date: now + 15 * 60000, precipitation: 0, precipitationIntensity: 0 },
          { date: now + 20 * 60000, precipitation: 0, precipitationIntensity: 0 }
        ];
        const r = WeatherDecisionEngine.decide(s);
        expect(r.decisionType).assertEqual(DecisionType.RAIN);
        expect(r.timePrecision).assertEqual(TimePrecision.MINUTE);
      });

      it('should_NOT_output_MINUTE_precision_when_rain_resumes_after_pause', 0, () => {
        const now = Date.now();
        const s = snapWithCondition(18, '雨');
        // 分钟序列: 雨→零→雨 — 中间短暂无雨，不符合持续无降水
        s.minute = [
          { date: now, precipitation: 2, precipitationIntensity: 0.5 },
          { date: now + 5 * 60000, precipitation: 0, precipitationIntensity: 0 },
          { date: now + 10 * 60000, precipitation: 2, precipitationIntensity: 0.6 }
        ];
        const r = WeatherDecisionEngine.decide(s);
        expect(r.decisionType).assertEqual(DecisionType.RAIN);
        expect(r.timePrecision === TimePrecision.MINUTE).assertEqual(false);
      });

      it('should_output_HOUR_precision_when_no_minute_data', 0, () => {
        const now = Date.now();
        const s = snapWithCondition(18, '雨');
        s.minute = null;
        s.hourly = [{
          date: now + 3600000, temperature: 19, conditionType: 18,
          precipitationProbability: 60, precipitationAmount: 2,
          uvIndexValue: 1, aqiCategory: null, visibility: 5
        }];
        const r = WeatherDecisionEngine.decide(s);
        expect(r.decisionType).assertEqual(DecisionType.RAIN);
        expect(r.timePrecision).assertEqual(TimePrecision.HOUR);
      });

      it('should_output_CURRENT_STATE_when_no_hourly_no_minute', 0, () => {
        const s = snapWithCondition(18, '雨');
        s.minute = null;
        s.hourly = null;
        const r = WeatherDecisionEngine.decide(s);
        expect(r.decisionType).assertEqual(DecisionType.RAIN);
        expect(r.timePrecision).assertEqual(TimePrecision.CURRENT_STATE);
      });

      it('should_trigger_RAIN_when_minute_shows_precip_but_condition_is_sunny', 0, () => {
        // D5: 分钟降水数据应单独触发雨天决策
        const s = baseSnapshot(); // 晴
        const now = Date.now();
        s.minute = [
          { date: now, precipitation: 2, precipitationIntensity: 0.5 },
          { date: now + 5 * 60000, precipitation: 2, precipitationIntensity: 0.3 }
        ];
        const r = WeatherDecisionEngine.decide(s);
        expect(r.decisionType).assertEqual(DecisionType.RAIN);
      });
    });

    describe('HOT_COLD_WINDY', () => {
      it('should_return_HOT_COLD_WINDY', 0, () => {
        const types: number[] = [30, 31, 32];
        for (let ti = 0; ti < types.length; ti++) {
          const r = WeatherDecisionEngine.decide(snapWithCondition(types[ti], '极端'));
          expect(r.decisionType).assertEqual(DecisionType.HOT_COLD_WINDY);
          expect(r.restrictOutdoor).assertEqual(true);
        }
      });
    });

    describe('SUNLIGHT', () => {
      it('should_return_SUNLIGHT_for_SUNNY_and_CLEAR', 0, () => {
        const types: number[] = [1, 33];
        for (let ti = 0; ti < types.length; ti++) {
          const r = WeatherDecisionEngine.decide(snapWithCondition(types[ti], '晴'));
          expect(r.decisionType).assertEqual(DecisionType.SUNLIGHT);
          expect(r.restrictOutdoor).assertEqual(false);
        }
      });

      it('should_NOT_output_fake_time_when_no_sunset', 0, () => {
        const s = snapWithCondition(1, '晴');
        s.daily = null;
        const r = WeatherDecisionEngine.decide(s);
        expect(r.decisionType).assertEqual(DecisionType.SUNLIGHT);
        expect(r.timePrecision).assertEqual(TimePrecision.CURRENT_STATE);
      });

      it('should_include_sunset_window_when_available', 0, () => {
        const now = Date.now();
        const s = snapWithCondition(1, '晴');
        s.daily = { date: now, sunset: now + 3600000, sunrise: null, highTemperature: 28, lowTemperature: 18 };
        const r = WeatherDecisionEngine.decide(s);
        expect(r.decisionType).assertEqual(DecisionType.SUNLIGHT);
        expect(r.headline.length > 0).assertEqual(true);
      });

      it('should_NOT_output_sunset_window_after_today_sunset', 0, () => {
        const now = Date.now();
        const s = snapWithCondition(1, '晴');
        s.daily = { date: now, sunset: now - 3600000, sunrise: null, highTemperature: 28, lowTemperature: 18 };
        const r = WeatherDecisionEngine.decide(s);
        expect(r.decisionType).assertEqual(DecisionType.SUNLIGHT);
        expect(r.timePrecision).assertEqual(TimePrecision.CURRENT_STATE);
        expect(r.headline.includes('日落前还有')).assertEqual(false);
      });

      it('should_NOT_output_sunset_window_when_sunset_is_tomorrow', 0, () => {
        const now = Date.now();
        const s = snapWithCondition(1, '晴');
        s.daily = { date: now, sunset: now + 26 * 3600000, sunrise: null, highTemperature: 28, lowTemperature: 18 };
        const r = WeatherDecisionEngine.decide(s);
        expect(r.decisionType).assertEqual(DecisionType.SUNLIGHT);
        expect(r.timePrecision).assertEqual(TimePrecision.CURRENT_STATE);
        expect(r.headline.includes('日落前还有')).assertEqual(false);
      });

      it('should_NOT_output_unreasonable_sunset_minutes', 0, () => {
        const now = Date.now();
        const s = snapWithCondition(1, '晴');
        s.daily = { date: now, sunset: now + 13 * 3600000, sunrise: null, highTemperature: 28, lowTemperature: 18 };
        const r = WeatherDecisionEngine.decide(s);
        expect(r.decisionType).assertEqual(DecisionType.SUNLIGHT);
        expect(r.timePrecision).assertEqual(TimePrecision.CURRENT_STATE);
        expect(r.headline.includes('日落前还有')).assertEqual(false);
      });

      it('should_output_sunset_window_when_today_sunset_is_soon', 0, () => {
        const now = Date.now();
        const s = snapWithCondition(1, '晴');
        s.daily = { date: now, sunset: now + 10 * 60000, sunrise: null, highTemperature: 28, lowTemperature: 18 };
        const r = WeatherDecisionEngine.decide(s);
        expect(r.decisionType).assertEqual(DecisionType.SUNLIGHT);
        expect(r.timePrecision).assertEqual(TimePrecision.MINUTE);
        expect(r.headline.includes('日落前还有')).assertEqual(true);
      });
    });

    describe('CLOUDY_OVERCAST', () => {
      it('should_return_CLOUDY_OVERCAST', 0, () => {
        const types: number[] = [2, 6, 7, 8, 34, 35, 38, 75];
        for (let ti = 0; ti < types.length; ti++) {
          const r = WeatherDecisionEngine.decide(snapWithCondition(types[ti], '多云'));
          expect(r.decisionType).assertEqual(DecisionType.CLOUDY_OVERCAST);
          expect(r.restrictOutdoor).assertEqual(false);
        }
      });

      it('should_ALERT_override_CLOUDY_OVERCAST', 0, () => {
        const s = snapWithCondition(8, '阴');
        s.alerts = [{
          id: 'a2', title: '大风预警', level: 2, levelDescription: '黄色',
          type: 5, typeDescription: '大风', content: 'x'
        }];
        const r = WeatherDecisionEngine.decide(s);
        expect(r.decisionType).assertEqual(DecisionType.ALERT);
      });

      it('should_not_claim_future_stability_without_hourly_data', 0, () => {
        // D4: 无 hourly 时不声称"未来 2 小时稳定"
        const s = snapWithCondition(8, '阴');
        s.hourly = null;
        const r = WeatherDecisionEngine.decide(s);
        expect(r.decisionType).assertEqual(DecisionType.CLOUDY_OVERCAST);
        expect(r.timePrecision).assertEqual(TimePrecision.CURRENT_STATE);
      });

      it('should_not_claim_stability_when_next_hour_has_rain', 0, () => {
        // D4-R: 小时预报下一小时有雨 → 不虚构"未来稳定"
        const now = Date.now();
        const s = snapWithCondition(8, '阴');
        s.hourly = [{
          date: now + 3600000, temperature: 19, conditionType: 18,
          precipitationProbability: 70, precipitationAmount: 3,
          uvIndexValue: 1, aqiCategory: null, visibility: 5
        }];
        const r = WeatherDecisionEngine.decide(s);
        expect(r.decisionType).assertEqual(DecisionType.CLOUDY_OVERCAST);
        expect(r.timePrecision).assertEqual(TimePrecision.CURRENT_STATE);
      });

      it('should_claim_stability_when_next_hour_stays_cloudy', 0, () => {
        // D4-R2: 仅1小时预报且稳定 → 输出"下一小时"
        const now = Date.now();
        const s = snapWithCondition(8, '阴');
        s.hourly = [{
          date: now + 3600000, temperature: 21, conditionType: 7,
          precipitationProbability: 10, precipitationAmount: 0,
          uvIndexValue: 2, aqiCategory: null, visibility: 10
        }];
        const r = WeatherDecisionEngine.decide(s);
        expect(r.decisionType).assertEqual(DecisionType.CLOUDY_OVERCAST);
        expect(r.timePrecision).assertEqual(TimePrecision.HOUR);
      });

      it('should_claim_2h_stability_when_both_hours_stay_cloudy', 0, () => {
        // D4-R2: 2小时预报均稳定 → 可输出"未来 2 小时"
        const now = Date.now();
        const s = snapWithCondition(8, '阴');
        s.hourly = [
          {
            date: now + 3600000, temperature: 21, conditionType: 7,
            precipitationProbability: 10, precipitationAmount: 0,
            uvIndexValue: 2, aqiCategory: null, visibility: 10
          },
          {
            date: now + 7200000, temperature: 20, conditionType: 6,
            precipitationProbability: 15, precipitationAmount: 0,
            uvIndexValue: 1, aqiCategory: null, visibility: 10
          }
        ];
        const r = WeatherDecisionEngine.decide(s);
        expect(r.decisionType).assertEqual(DecisionType.CLOUDY_OVERCAST);
        expect(r.timePrecision).assertEqual(TimePrecision.HOUR);
      });

      it('should_not_claim_stability_when_hour2_turns_rain', 0, () => {
        // D4-R2: 第1小时稳定但第2小时转雨 → 不输出未来稳定
        const now = Date.now();
        const s = snapWithCondition(8, '阴');
        s.hourly = [
          {
            date: now + 3600000, temperature: 21, conditionType: 7,
            precipitationProbability: 10, precipitationAmount: 0,
            uvIndexValue: 2, aqiCategory: null, visibility: 10
          },
          {
            date: now + 7200000, temperature: 19, conditionType: 18,
            precipitationProbability: 70, precipitationAmount: 3,
            uvIndexValue: 1, aqiCategory: null, visibility: 5
          }
        ];
        const r = WeatherDecisionEngine.decide(s);
        expect(r.decisionType).assertEqual(DecisionType.CLOUDY_OVERCAST);
        expect(r.timePrecision).assertEqual(TimePrecision.CURRENT_STATE);
      });
    });

    describe('Activity_Contract', () => {
      it('should_output_three_activities_for_DUST', 0, () => {
        const r = WeatherDecisionEngine.decide(snapWithCondition(56, '沙尘暴'));
        expect(r.recommendedActivities.length).assertEqual(3);
      });

      it('should_output_three_activities_for_DATA_LIMITED', 0, () => {
        const s = baseSnapshot();
        s.current = null;
        const r = WeatherDecisionEngine.decide(s);
        expect(r.recommendedActivities.length).assertEqual(3);
        expect(r.decisionType).assertEqual(DecisionType.DATA_LIMITED);
      });
    });

    describe('Precision_Constraints', () => {
      it('should_NOT_output_minute_precision_when_minute_missing', 0, () => {
        const s = snapWithCondition(18, '雨');
        s.minute = null;
        s.hourly = null;
        const r = WeatherDecisionEngine.decide(s);
        expect(r.timePrecision === TimePrecision.MINUTE).assertEqual(false);
      });

      it('should_not_output_AQI_value_when_AQI_missing_in_haze', 0, () => {
        const r = WeatherDecisionEngine.decide(snapWithCondition(70, '中度霾'));
        expect(r.decisionType).assertEqual(DecisionType.HAZE);
        expect(r.evidence.indexOf('μg') === -1).assertEqual(true);
      });
    });
  });
}
