import {
  WeatherSnapshot,
  WeatherDecision,
  DecisionType,
  TimePrecision,
  ActivityCategory,
  ActivitySuggestion,
  HourlySnapshot,
  ACTIVITY_DISPLAY_NAMES
} from '../model/WeatherState';

const RAIN_CONDITIONS: Set<number> = new Set([
  12, 13, 14, 15, 16, 17, 18, 39, 40, 41, 42,
  46, 47, 48, 49, 50, 51, 57, 58, 59, 60, 61
]);

const SNOW_ICE_CONDITIONS: Set<number> = new Set([
  19, 20, 21, 22, 23, 24, 25, 26, 29,
  43, 44, 45, 52, 53, 54, 55, 62, 63, 64, 76
]);

const DUST_CONDITIONS: Set<number> = new Set([56, 65, 66, 67]);

const FOG_CONDITIONS: Set<number> = new Set([11, 68, 69, 73, 74]);

const HAZE_CONDITIONS: Set<number> = new Set([5, 37, 70, 71, 72]);

const HOT_COLD_WINDY_CONDITIONS: Set<number> = new Set([30, 31, 32]);

const SUNLIGHT_CONDITIONS: Set<number> = new Set([1, 33]);

const CLOUDY_OVERCAST_CONDITIONS: Set<number> = new Set([
  2, 3, 4, 6, 7, 8, 34, 35, 36, 38, 75
]);

const AQI_HEAVY = 5;
const AQI_SEVERE = 6;
const SUNSET_WINDOW_MAX_MINUTES = 12 * 60;

function act(cat: ActivityCategory): ActivitySuggestion {
  return { category: cat, displayName: ACTIVITY_DISPLAY_NAMES[cat] };
}

function acts(...cats: ActivityCategory[]): ActivitySuggestion[] {
  return cats.map(c => act(c));
}

interface MinuteAnalysis {
  stopMinutes: number | null;
  rainContinues: boolean;
}

export class WeatherDecisionEngine {
  static decide(snapshot: WeatherSnapshot): WeatherDecision {
    if (!snapshot.current) {
      return WeatherDecisionEngine.buildLimitedDecision(snapshot, '当前天气信息不足，稍后重试');
    }

    const cond = snapshot.current.conditionType;

    if (snapshot.alerts && snapshot.alerts.length > 0) {
      return WeatherDecisionEngine.buildAlertDecision(snapshot);
    }
    if (DUST_CONDITIONS.has(cond)) {
      return WeatherDecisionEngine.buildDustDecision(snapshot);
    }
    if (FOG_CONDITIONS.has(cond)) {
      return WeatherDecisionEngine.buildFogDecision(snapshot);
    }
    if (HAZE_CONDITIONS.has(cond) ||
        WeatherDecisionEngine.isHeavyOrSevereAqi(snapshot.current.aqiCategory)) {
      return WeatherDecisionEngine.buildHazeDecision(snapshot, cond);
    }
    if (SNOW_ICE_CONDITIONS.has(cond)) {
      return WeatherDecisionEngine.buildSnowOrIceDecision(snapshot);
    }
    if (RAIN_CONDITIONS.has(cond) ||
        WeatherDecisionEngine.hasActiveMinutePrecipitation(snapshot)) {
      return WeatherDecisionEngine.buildRainDecision(snapshot);
    }
    if (HOT_COLD_WINDY_CONDITIONS.has(cond)) {
      return WeatherDecisionEngine.buildHotColdWindyDecision(snapshot, cond);
    }
    if (SUNLIGHT_CONDITIONS.has(cond)) {
      return WeatherDecisionEngine.buildSunlightDecision(snapshot);
    }
    if (CLOUDY_OVERCAST_CONDITIONS.has(cond)) {
      return WeatherDecisionEngine.buildCloudyOvercastDecision(snapshot);
    }

    return WeatherDecisionEngine.buildLimitedDecision(
      snapshot, '当前天气状态无法确定，稍后重试');
  }

  private static buildAlertDecision(snapshot: WeatherSnapshot): WeatherDecision {
    const a = snapshot.alerts![0];
    return {
      decisionType: DecisionType.ALERT,
      headline: `当前有${a.typeDescription || a.title}预警，建议先留意安全信息`,
      evidence: a.title,
      timePrecision: TimePrecision.SAFETY_RESTRICTION,
      recommendedActivities: acts(ActivityCategory.BOOKSTORE, ActivityCategory.SHOPPING_CENTER, ActivityCategory.CINEMA),
      restrictOutdoor: true,
      activeAlert: {
        title: a.title, level: a.level, levelDescription: a.levelDescription,
        type: a.type, typeDescription: a.typeDescription,
        attributions: a.attributions ?? null
      },
      updatedAt: WeatherDecisionEngine.formatUpdateTime(snapshot),
      cityName: snapshot.cityName
    };
  }

  private static buildDustDecision(snapshot: WeatherSnapshot): WeatherDecision {
    return {
      decisionType: DecisionType.DUST,
      headline: '沙尘明显，减少户外暴露，优先室内活动',
      evidence: snapshot.current!.conditionDescription,
      timePrecision: TimePrecision.SAFETY_RESTRICTION,
      recommendedActivities: acts(ActivityCategory.SHOPPING_CENTER, ActivityCategory.CINEMA, ActivityCategory.BOOKSTORE),
      restrictOutdoor: true,
      activeAlert: null,
      updatedAt: WeatherDecisionEngine.formatUpdateTime(snapshot),
      cityName: snapshot.cityName
    };
  }

  private static buildFogDecision(snapshot: WeatherSnapshot): WeatherDecision {
    let evidence = snapshot.current!.conditionDescription;
    const vis = snapshot.current!.visibility;
    if (vis !== undefined) {
      evidence += `，能见度约 ${vis.toFixed(1)} km`;
    }
    return {
      decisionType: DecisionType.FOG,
      headline: '雾还没有散，优先选择近一点的室内去处',
      evidence: evidence,
      timePrecision: TimePrecision.SAFETY_RESTRICTION,
      recommendedActivities: acts(ActivityCategory.CAFE, ActivityCategory.BOOKSTORE, ActivityCategory.CINEMA),
      restrictOutdoor: true,
      activeAlert: null,
      updatedAt: WeatherDecisionEngine.formatUpdateTime(snapshot),
      cityName: snapshot.cityName
    };
  }

  private static buildHazeDecision(snapshot: WeatherSnapshot, cond: number): WeatherDecision {
    let headline = '空气不佳，减少户外久留';
    let evidence = snapshot.current!.conditionDescription;

    if (snapshot.current!.aqiCategory !== null) {
      const ac = snapshot.current!.aqiCategory!;
      if (ac === AQI_HEAVY) {
        evidence += '，空气质量为重度污染';
      } else if (ac === AQI_SEVERE) {
        evidence += '，空气质量为严重污染';
      }
    } else if (!HAZE_CONDITIONS.has(cond)) {
      headline = '空气质量可能不佳，建议优先室内';
    }

    return {
      decisionType: DecisionType.HAZE,
      headline: headline,
      evidence: evidence,
      timePrecision: TimePrecision.SAFETY_RESTRICTION,
      recommendedActivities: acts(ActivityCategory.BOOKSTORE, ActivityCategory.SHOPPING_CENTER, ActivityCategory.MUSEUM),
      restrictOutdoor: true,
      activeAlert: null,
      updatedAt: WeatherDecisionEngine.formatUpdateTime(snapshot),
      cityName: snapshot.cityName
    };
  }

  private static buildSnowOrIceDecision(snapshot: WeatherSnapshot): WeatherDecision {
    return {
      decisionType: DecisionType.SNOW_OR_ICE,
      headline: '路面可能湿滑，优先附近室内去处',
      evidence: snapshot.current!.conditionDescription,
      timePrecision: TimePrecision.SAFETY_RESTRICTION,
      recommendedActivities: acts(ActivityCategory.BOOKSTORE, ActivityCategory.CAFE, ActivityCategory.CINEMA),
      restrictOutdoor: true,
      activeAlert: null,
      updatedAt: WeatherDecisionEngine.formatUpdateTime(snapshot),
      cityName: snapshot.cityName
    };
  }

  private static buildRainDecision(snapshot: WeatherSnapshot): WeatherDecision {
    const mr = WeatherDecisionEngine.analyzeMinuteRain(snapshot);
    let headline: string;
    let timePrecision: TimePrecision;
    let evidence: string;

    if (mr) {
      if (mr.stopMinutes !== null) {
        headline = `预计 ${mr.stopMinutes} 分钟后雨停`;
        timePrecision = TimePrecision.MINUTE;
        evidence = `分钟降水数据显示 ${mr.stopMinutes} 分钟后降水停止`;
      } else if (mr.rainContinues) {
        headline = '短时仍有降雨，优先室内活动';
        timePrecision = TimePrecision.CURRENT_STATE;
        evidence = '分钟降水数据显示短时内降雨持续';
      } else {
        headline = '当前有雨，建议优先室内活动';
        timePrecision = TimePrecision.CURRENT_STATE;
        evidence = snapshot.current!.conditionDescription;
      }
    } else if (snapshot.hourly && snapshot.hourly.length > 0) {
      const prob = snapshot.hourly[0].precipitationProbability;
      headline = prob > 30 ? '下一小时仍可能有雨' : '当前有雨，但下一小时降水概率较低';
      evidence = `降水概率 ${prob}%`;
      timePrecision = TimePrecision.HOUR;
    } else {
      headline = '当前有雨，建议优先室内活动';
      evidence = snapshot.current!.conditionDescription;
      timePrecision = TimePrecision.CURRENT_STATE;
    }

    return {
      decisionType: DecisionType.RAIN,
      headline: headline,
      evidence: evidence,
      timePrecision: timePrecision,
      recommendedActivities: acts(ActivityCategory.BOOKSTORE, ActivityCategory.CAFE, ActivityCategory.CINEMA),
      restrictOutdoor: true,
      activeAlert: null,
      updatedAt: WeatherDecisionEngine.formatUpdateTime(snapshot),
      cityName: snapshot.cityName
    };
  }

  private static buildHotColdWindyDecision(snapshot: WeatherSnapshot, cond: number): WeatherDecision {
    let headline: string;
    if (cond === 30) {
      headline = '天气炎热，优先室内或傍晚降温后出门';
    } else if (cond === 31) {
      headline = '天气寒冷，优先近距离室内活动';
    } else {
      headline = '风力较大，优先附近室内去处';
    }
    return {
      decisionType: DecisionType.HOT_COLD_WINDY,
      headline: headline,
      evidence: snapshot.current!.conditionDescription,
      timePrecision: TimePrecision.SAFETY_RESTRICTION,
      recommendedActivities: acts(ActivityCategory.CAFE, ActivityCategory.SHOPPING_CENTER, ActivityCategory.BOOKSTORE),
      restrictOutdoor: true,
      activeAlert: null,
      updatedAt: WeatherDecisionEngine.formatUpdateTime(snapshot),
      cityName: snapshot.cityName
    };
  }

  private static buildSunlightDecision(snapshot: WeatherSnapshot): WeatherDecision {
    const sunsetMs = snapshot.daily?.sunset;
    const now = Date.now();
    let headline: string;
    let timePrecision: TimePrecision;

    if (sunsetMs !== null && sunsetMs !== undefined && sunsetMs > now) {
      const mins = Math.round((sunsetMs - now) / 60000);
      if (mins > 0 &&
          mins <= SUNSET_WINDOW_MAX_MINUTES &&
          WeatherDecisionEngine.isSameLocalDay(sunsetMs, now)) {
        headline = `日落前还有约 ${mins} 分钟，适合出门走走`;
        timePrecision = TimePrecision.MINUTE;
      } else {
        headline = '天气晴朗，现在适合出发';
        timePrecision = TimePrecision.CURRENT_STATE;
      }
    } else {
      headline = '天气晴朗，现在适合出发';
      timePrecision = TimePrecision.CURRENT_STATE;
    }

    let evidence = snapshot.current!.conditionDescription;
    if (snapshot.current!.uvIndexValue > 0) {
      evidence += `，紫外线指数 ${snapshot.current!.uvIndexValue}`;
    }

    return {
      decisionType: DecisionType.SUNLIGHT,
      headline: headline,
      evidence: evidence,
      timePrecision: timePrecision,
      recommendedActivities: acts(ActivityCategory.PARK, ActivityCategory.ATTRACTION, ActivityCategory.CAFE),
      restrictOutdoor: false,
      activeAlert: null,
      updatedAt: WeatherDecisionEngine.formatUpdateTime(snapshot),
      cityName: snapshot.cityName
    };
  }

  /** 检查前 hoursToCheck 小时是否均保持稳定（阴/多云/晴，无降水风险） */
  private static isHourlyTrendStable(hourly: HourlySnapshot[], hoursToCheck: number): boolean {
    const limit = hourly.length < hoursToCheck ? hourly.length : hoursToCheck;
    if (limit === 0) {
      return false;
    }
    for (let i = 0; i < limit; i++) {
      const h = hourly[i];
      if (!CLOUDY_OVERCAST_CONDITIONS.has(h.conditionType) &&
          !SUNLIGHT_CONDITIONS.has(h.conditionType)) {
        return false;
      }
      if (h.precipitationProbability > 30 || h.precipitationAmount > 0) {
        return false;
      }
    }
    return true;
  }

  private static buildCloudyOvercastDecision(snapshot: WeatherSnapshot): WeatherDecision {
    let headline: string;
    let timePrecision: TimePrecision;
    if (snapshot.hourly && snapshot.hourly.length >= 2) {
      if (WeatherDecisionEngine.isHourlyTrendStable(snapshot.hourly, 2)) {
        headline = '未来 2 小时天气稳定，现在适合出发';
        timePrecision = TimePrecision.HOUR;
      } else {
        headline = '当前天气稳定，但后续可能有变化';
        timePrecision = TimePrecision.CURRENT_STATE;
      }
    } else if (snapshot.hourly && snapshot.hourly.length === 1) {
      if (WeatherDecisionEngine.isHourlyTrendStable(snapshot.hourly, 1)) {
        headline = '下一小时天气稳定，现在适合出发';
        timePrecision = TimePrecision.HOUR;
      } else {
        headline = '当前天气稳定，但后续可能有变化';
        timePrecision = TimePrecision.CURRENT_STATE;
      }
    } else {
      headline = '天气稳定，现在适合出发';
      timePrecision = TimePrecision.CURRENT_STATE;
    }
    return {
      decisionType: DecisionType.CLOUDY_OVERCAST,
      headline: headline,
      evidence: snapshot.current!.conditionDescription,
      timePrecision: timePrecision,
      recommendedActivities: acts(ActivityCategory.PARK, ActivityCategory.BOOKSTORE, ActivityCategory.MUSEUM),
      restrictOutdoor: false,
      activeAlert: null,
      updatedAt: WeatherDecisionEngine.formatUpdateTime(snapshot),
      cityName: snapshot.cityName
    };
  }

  private static isSameLocalDay(ts1: number, ts2: number): boolean {
    const d1 = new Date(ts1);
    const d2 = new Date(ts2);
    return d1.getFullYear() === d2.getFullYear() &&
      d1.getMonth() === d2.getMonth() &&
      d1.getDate() === d2.getDate();
  }

  static buildLimitedDecision(snapshot: WeatherSnapshot, headline: string): WeatherDecision {
    return {
      decisionType: DecisionType.DATA_LIMITED,
      headline: headline,
      evidence: snapshot.current?.conditionDescription ?? '天气数据缺失',
      timePrecision: TimePrecision.CURRENT_STATE,
      recommendedActivities: acts(ActivityCategory.BOOKSTORE, ActivityCategory.CAFE, ActivityCategory.CINEMA),
      restrictOutdoor: false,
      activeAlert: null,
      updatedAt: WeatherDecisionEngine.formatUpdateTime(snapshot),
      cityName: snapshot.cityName
    };
  }

  private static analyzeMinuteRain(snapshot: WeatherSnapshot): MinuteAnalysis | null {
    if (!snapshot.minute || snapshot.minute.length === 0) {
      return null;
    }
    const now = Date.now();
    const fcs = snapshot.minute;
    const hasPrecip = fcs[0].precipitationIntensity > 0;
    let stopMin: number | null = null;
    let continues = false;

    // 扫描第一个零降水点
    let zeroIdx = -1;
    for (let i = 0; i < fcs.length; i++) {
      if (fcs[i].precipitationIntensity === 0) {
        zeroIdx = i;
        break;
      }
    }

    if (hasPrecip && zeroIdx >= 0) {
      // 验证该点之后全部连续为零
      let allSubsequentZero = true;
      for (let j = zeroIdx + 1; j < fcs.length; j++) {
        if (fcs[j].precipitationIntensity > 0) {
          allSubsequentZero = false;
          break;
        }
      }
      if (allSubsequentZero) {
        stopMin = Math.round((fcs[zeroIdx].date - now) / 60000);
        if (stopMin < 0) {
          stopMin = 0;
        }
      } else {
        continues = true;
      }
    } else if (hasPrecip && zeroIdx < 0) {
      // 全部点都有降水
      continues = true;
    }

    return { stopMinutes: stopMin, rainContinues: continues };
  }

  /** 分钟降水序列首点有降水 → 无论现象类型，均应触发雨决策 */
  private static hasActiveMinutePrecipitation(snapshot: WeatherSnapshot): boolean {
    if (!snapshot.minute || snapshot.minute.length === 0) {
      return false;
    }
    return snapshot.minute[0].precipitationIntensity > 0;
  }

  private static isHeavyOrSevereAqi(aq: number | null): boolean {
    return aq === AQI_HEAVY || aq === AQI_SEVERE;
  }

  private static formatUpdateTime(snapshot: WeatherSnapshot): string {
    const ts = snapshot.current?.updateTime ??
      snapshot.metadata?.requestTime ??
      Date.now();
    return new Date(ts).toISOString();
  }
}
