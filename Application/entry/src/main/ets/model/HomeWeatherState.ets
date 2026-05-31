import {
  ActivityCategory,
  ActivitySuggestion,
  DecisionType,
  TimePrecision,
  WeatherDecision
} from './WeatherState';

export enum HomeWeatherTone {
  RAIN = 'rain',
  SUNLIGHT = 'sunlight',
  CLOUDY = 'cloudy',
  FOG = 'fog',
  HAZE = 'haze',
  ALERT = 'alert',
  DUST = 'dust',
  SNOW_ICE = 'snowIce',
  HOT_COLD_WINDY = 'hotColdWindy',
  LIMITED = 'limited'
}

export enum HomeTimelineMode {
  MINUTE_WINDOW = 'minuteWindow',
  HOUR_WINDOW = 'hourWindow',
  CURRENT_STATE = 'currentState',
  SAFETY_RESTRICTION = 'safetyRestriction'
}

export enum HomeTimelineSegmentTone {
  NEUTRAL = 'neutral',
  OPEN = 'open',
  CAUTION = 'caution',
  RESTRICTED = 'restricted'
}

export enum HomeTimelineTrendLevel {
  FLAT = 'flat',
  SOFT = 'soft',
  LIMITED = 'limited',
  RESTRICTED = 'restricted'
}

export enum HomeActivityVisualEmphasis {
  NORMAL = 'normal',
  MUTED = 'muted'
}

export interface HomeWeatherVisual {
  tone: HomeWeatherTone;
  statusLabel: string;
  weatherIconText: string;
  decorationResourceName: string;
  decorationOpacity: number;
  backgroundColor: string;
  pageTopColor: string;
  pageMidColor: string;
  pageBottomColor: string;
  pageGlowColor: string;
  cardColor: string;
  primaryColor: string;
  accentColor: string;
  textColor: string;
  mutedTextColor: string;
  outlineColor: string;
  isSafetyFocused: boolean;
}

export interface HomeActivityItem {
  category: ActivityCategory;
  displayName: string;
  ctaText: string;
  selected: boolean;
  recommended: boolean;
  selectionBadgeText?: string;
  outdoorRestricted: boolean;
  visualEmphasis: HomeActivityVisualEmphasis;
  iconGlyph: string;
  supportText: string;
}

export interface HomeTimelineItem {
  label: string;
  detail: string;
  conditionText: string;
  temperatureText: string;
  highlighted: boolean;
  isRecommendedDeparture: boolean;
  trendLevel: HomeTimelineTrendLevel;
  segmentTone: HomeTimelineSegmentTone;
}

export interface HomeTimelineState {
  mode: HomeTimelineMode;
  title: string;
  helperText: string;
  items: HomeTimelineItem[];
}

export interface StageFourSelectionContract {
  category: ActivityCategory;
  activityDisplayName: string;
  ctaText: string;
  weatherDecisionType: DecisionType;
  weatherHeadline: string;
  restrictOutdoor: boolean;
  cityName: string | null;
  updatedAt: string;
  nextStageHint: string;
}

export interface HomeWeatherUiState {
  visual: HomeWeatherVisual;
  cityLine: string;
  windowTitle: string;
  windowEvidence: string;
  precisionLabel: string;
  timeline: HomeTimelineState;
  timelineItems: string[];
  activityItems: HomeActivityItem[];
  primaryCtaText: string;
  primaryCtaEnabled: boolean;
  selectedCategory: ActivityCategory | null;
  selectionContract: StageFourSelectionContract | null;
  safetyNote: string;
  alertText: string;
  footerText: string;
}

const NEXT_STAGE_HINT = '已选好活动';
const EMPTY_CTA_TEXT = '先选一个想做的事';

const RAIN_VISUAL: HomeWeatherVisual = {
  tone: HomeWeatherTone.RAIN,
  statusLabel: '雨势窗口',
  weatherIconText: '雨',
  decorationResourceName: 'weather_rainy_soft_cloud',
  decorationOpacity: 0.36,
  backgroundColor: '#EEF3FF',
  pageTopColor: '#DCE8FF',
  pageMidColor: '#EEF3FF',
  pageBottomColor: '#FFFDF8',
  pageGlowColor: '#D7E0FF',
  cardColor: '#FAFCFF',
  primaryColor: '#4B5A9C',
  accentColor: '#F0C84B',
  textColor: '#151A2D',
  mutedTextColor: '#5F6680',
  outlineColor: '#C9D3F2',
  isSafetyFocused: false
};

const SUNLIGHT_VISUAL: HomeWeatherVisual = {
  tone: HomeWeatherTone.SUNLIGHT,
  statusLabel: '日照窗口',
  weatherIconText: '晴',
  decorationResourceName: 'weather_sunny_soft_sun',
  decorationOpacity: 0.38,
  backgroundColor: '#FFF4DA',
  pageTopColor: '#DDF5FF',
  pageMidColor: '#CDEFFF',
  pageBottomColor: '#FFFDF7',
  pageGlowColor: '#FFE58A',
  cardColor: '#FFFDF7',
  primaryColor: '#D98200',
  accentColor: '#3A7CA5',
  textColor: '#1F2738',
  mutedTextColor: '#735E3B',
  outlineColor: '#F0C36A',
  isSafetyFocused: false
};

const CLOUDY_VISUAL: HomeWeatherVisual = {
  tone: HomeWeatherTone.CLOUDY,
  statusLabel: '稳定出发',
  weatherIconText: '云',
  decorationResourceName: 'weather_cloudy_soft_clouds',
  decorationOpacity: 0.36,
  backgroundColor: '#F3F5F1',
  pageTopColor: '#E8F0EB',
  pageMidColor: '#F3F5F1',
  pageBottomColor: '#FFFDF7',
  pageGlowColor: '#E2E9E1',
  cardColor: '#FCFDF9',
  primaryColor: '#596B5D',
  accentColor: '#7D8FA3',
  textColor: '#172018',
  mutedTextColor: '#5D675E',
  outlineColor: '#D1D8CF',
  isSafetyFocused: false
};

const FOG_VISUAL: HomeWeatherVisual = {
  tone: HomeWeatherTone.FOG,
  statusLabel: '能见度限制',
  weatherIconText: '雾',
  decorationResourceName: 'weather_fog_soft_mist',
  decorationOpacity: 0.34,
  backgroundColor: '#F1F4F3',
  pageTopColor: '#E4ECEB',
  pageMidColor: '#F1F4F3',
  pageBottomColor: '#FFFDF9',
  pageGlowColor: '#DDE5E5',
  cardColor: '#FBFCFC',
  primaryColor: '#65706A',
  accentColor: '#9BA7AF',
  textColor: '#17201D',
  mutedTextColor: '#626C67',
  outlineColor: '#D5DBD8',
  isSafetyFocused: true
};

const HAZE_VISUAL: HomeWeatherVisual = {
  tone: HomeWeatherTone.HAZE,
  statusLabel: '空气限制',
  weatherIconText: '霾',
  decorationResourceName: 'weather_haze_soft_air',
  decorationOpacity: 0.34,
  backgroundColor: '#F6F0E5',
  pageTopColor: '#EFE4D2',
  pageMidColor: '#F7F1E8',
  pageBottomColor: '#FFFDF8',
  pageGlowColor: '#E7D5AD',
  cardColor: '#FFFDF7',
  primaryColor: '#8A6E3D',
  accentColor: '#718096',
  textColor: '#231E17',
  mutedTextColor: '#71644F',
  outlineColor: '#E4D4B6',
  isSafetyFocused: true
};

const ALERT_VISUAL: HomeWeatherVisual = {
  tone: HomeWeatherTone.ALERT,
  statusLabel: '天气预警',
  weatherIconText: '警',
  decorationResourceName: 'weather_alert_soft_warning',
  decorationOpacity: 0.40,
  backgroundColor: '#FFF0EE',
  pageTopColor: '#FFE2DE',
  pageMidColor: '#FFF0EE',
  pageBottomColor: '#FFFDF9',
  pageGlowColor: '#FFC8BF',
  cardColor: '#FFFBFA',
  primaryColor: '#B93A32',
  accentColor: '#715B52',
  textColor: '#271412',
  mutedTextColor: '#7A5E58',
  outlineColor: '#F0B4AC',
  isSafetyFocused: true
};

const DUST_VISUAL: HomeWeatherVisual = {
  tone: HomeWeatherTone.DUST,
  statusLabel: '沙尘限制',
  weatherIconText: '尘',
  decorationResourceName: 'weather_dust_soft_sand',
  decorationOpacity: 0.36,
  backgroundColor: '#F5F1EA',
  pageTopColor: '#EFE2CD',
  pageMidColor: '#F6F0E6',
  pageBottomColor: '#FFFDF7',
  pageGlowColor: '#E0C395',
  cardColor: '#FFFDF9',
  primaryColor: '#6F5D4B',
  accentColor: '#77858F',
  textColor: '#211A15',
  mutedTextColor: '#6B6258',
  outlineColor: '#DDD0BF',
  isSafetyFocused: true
};

const SNOW_ICE_VISUAL: HomeWeatherVisual = {
  tone: HomeWeatherTone.SNOW_ICE,
  statusLabel: '湿滑限制',
  weatherIconText: '雪',
  decorationResourceName: 'weather_snow_ice_soft',
  decorationOpacity: 0.34,
  backgroundColor: '#EEF5F7',
  pageTopColor: '#DDEFF5',
  pageMidColor: '#EEF7FA',
  pageBottomColor: '#FFFDF9',
  pageGlowColor: '#CFE8F1',
  cardColor: '#FCFEFF',
  primaryColor: '#547383',
  accentColor: '#A3B7C3',
  textColor: '#152128',
  mutedTextColor: '#5D6E76',
  outlineColor: '#CBDDE4',
  isSafetyFocused: true
};

const HOT_COLD_WINDY_VISUAL: HomeWeatherVisual = {
  tone: HomeWeatherTone.HOT_COLD_WINDY,
  statusLabel: '体感限制',
  weatherIconText: '风',
  decorationResourceName: 'weather_windy_temp_soft',
  decorationOpacity: 0.36,
  backgroundColor: '#F5F3EC',
  pageTopColor: '#E8F1EF',
  pageMidColor: '#F5F0E4',
  pageBottomColor: '#FFFDF7',
  pageGlowColor: '#D6E5DF',
  cardColor: '#FFFDF7',
  primaryColor: '#7A6246',
  accentColor: '#6D8790',
  textColor: '#221B13',
  mutedTextColor: '#6B6255',
  outlineColor: '#DED4C3',
  isSafetyFocused: true
};

const LIMITED_VISUAL: HomeWeatherVisual = {
  tone: HomeWeatherTone.LIMITED,
  statusLabel: '可信降级',
  weatherIconText: '降',
  decorationResourceName: 'weather_cloudy_soft_clouds',
  decorationOpacity: 0.28,
  backgroundColor: '#F2F3F5',
  pageTopColor: '#E9EEF3',
  pageMidColor: '#F2F3F5',
  pageBottomColor: '#FFFFFF',
  pageGlowColor: '#DCE3EA',
  cardColor: '#FFFFFF',
  primaryColor: '#626B73',
  accentColor: '#8C7A5C',
  textColor: '#1B2024',
  mutedTextColor: '#697178',
  outlineColor: '#D8DDE1',
  isSafetyFocused: true
};

export function getDecisionVisual(decisionType: DecisionType): HomeWeatherVisual {
  switch (decisionType) {
    case DecisionType.RAIN:
      return RAIN_VISUAL;
    case DecisionType.SUNLIGHT:
      return SUNLIGHT_VISUAL;
    case DecisionType.CLOUDY_OVERCAST:
      return CLOUDY_VISUAL;
    case DecisionType.FOG:
      return FOG_VISUAL;
    case DecisionType.HAZE:
      return HAZE_VISUAL;
    case DecisionType.ALERT:
      return ALERT_VISUAL;
    case DecisionType.DATA_LIMITED:
      return LIMITED_VISUAL;
    case DecisionType.DUST:
      return DUST_VISUAL;
    case DecisionType.SNOW_OR_ICE:
      return SNOW_ICE_VISUAL;
    case DecisionType.HOT_COLD_WINDY:
      return HOT_COLD_WINDY_VISUAL;
    default:
      return LIMITED_VISUAL;
  }
}

export function getActivityCtaText(category: ActivityCategory): string {
  switch (category) {
    case ActivityCategory.BOOKSTORE:
      return '查看附近书店';
    case ActivityCategory.CAFE:
      return '查看附近咖啡馆';
    case ActivityCategory.CINEMA:
      return '查看附近电影院';
    case ActivityCategory.MUSEUM:
      return '查看附近博物馆';
    case ActivityCategory.PARK:
      return '查看附近公园';
    case ActivityCategory.ATTRACTION:
      return '查看附近景点';
    case ActivityCategory.SHOPPING_CENTER:
      return '查看附近商场';
    case ActivityCategory.LIBRARY:
      return '查看附近图书馆';
    default:
      return EMPTY_CTA_TEXT;
  }
}

export function getActivityItemRenderKey(
  item: HomeActivityItem,
  selectedCategory: ActivityCategory | null
): string {
  const selected: boolean = item.selected || selectedCategory === item.category;
  return `${item.category}:${selected ? 'selected' : 'normal'}:${item.recommended ? 'recommended' : 'regular'}:${item.visualEmphasis}`;
}

export function buildStageFourSelection(
  decision: WeatherDecision,
  selectedCategory: ActivityCategory | null
): StageFourSelectionContract | null {
  if (selectedCategory === null || !containsActivity(decision, selectedCategory)) {
    return null;
  }
  return {
    category: selectedCategory,
    activityDisplayName: displayNameFor(decision, selectedCategory),
    ctaText: getActivityCtaText(selectedCategory),
    weatherDecisionType: decision.decisionType,
    weatherHeadline: decision.headline,
    restrictOutdoor: decision.restrictOutdoor,
    cityName: decision.cityName,
    updatedAt: decision.updatedAt,
    nextStageHint: NEXT_STAGE_HINT
  };
}

export function buildHomeWeatherUiState(
  decision: WeatherDecision,
  selectedCategory: ActivityCategory | null
): HomeWeatherUiState {
  const visual: HomeWeatherVisual = getDecisionVisual(decision.decisionType);
  const safeSelected: ActivityCategory | null =
    selectedCategory !== null && containsActivity(decision, selectedCategory) ? selectedCategory : null;
  const activityItems: HomeActivityItem[] = buildActivityItems(decision, safeSelected);
  const contract: StageFourSelectionContract | null = buildStageFourSelection(decision, safeSelected);
  const ctaText: string = contract === null ? EMPTY_CTA_TEXT : contract.ctaText;
  const timeline: HomeTimelineState = buildTimeline(decision);

  return {
    visual,
    cityLine: decision.cityName ?? '当前位置',
    windowTitle: decision.headline,
    windowEvidence: decision.evidence,
    precisionLabel: precisionLabel(decision.timePrecision),
    timeline,
    timelineItems: timeline.items.map((item: HomeTimelineItem): string => item.label),
    activityItems,
    primaryCtaText: ctaText,
    primaryCtaEnabled: contract !== null,
    selectedCategory: safeSelected,
    selectionContract: contract,
    safetyNote: safetyNote(decision, visual),
    alertText: alertText(decision),
    footerText: `数据更新：${decision.updatedAt}`
  };
}

function buildActivityItems(
  decision: WeatherDecision,
  selectedCategory: ActivityCategory | null
): HomeActivityItem[] {
  const normalized: ActivitySuggestion[] = normalizedActivities(decision);
  const items: HomeActivityItem[] = [];
  for (let i = 0; i < normalized.length; i++) {
    const category: ActivityCategory = normalized[i].category;
    items.push({
      category,
      displayName: normalized[i].displayName,
      ctaText: getActivityCtaText(category),
      selected: selectedCategory === category,
      recommended: i === 0,
      selectionBadgeText: selectedCategory === category ? '\u5DF2\u9009' : undefined,
      outdoorRestricted: decision.restrictOutdoor && isOutdoorCategory(category),
      visualEmphasis: decision.restrictOutdoor && isOutdoorCategory(category) ?
        HomeActivityVisualEmphasis.MUTED : HomeActivityVisualEmphasis.NORMAL,
      iconGlyph: iconGlyphFor(category),
      supportText: supportTextFor(category, decision.restrictOutdoor)
    });
  }
  return items;
}

function normalizedActivities(decision: WeatherDecision): ActivitySuggestion[] {
  const result: ActivitySuggestion[] = [];
  for (let i = 0; i < decision.recommendedActivities.length && result.length < 3; i++) {
    result.push(decision.recommendedActivities[i]);
  }
  return result;
}

function containsActivity(decision: WeatherDecision, category: ActivityCategory): boolean {
  const limit: number = decision.recommendedActivities.length < 3 ? decision.recommendedActivities.length : 3;
  for (let i = 0; i < limit; i++) {
    if (decision.recommendedActivities[i].category === category) {
      return true;
    }
  }
  return false;
}

function displayNameFor(decision: WeatherDecision, category: ActivityCategory): string {
  for (let i = 0; i < decision.recommendedActivities.length; i++) {
    if (decision.recommendedActivities[i].category === category) {
      return decision.recommendedActivities[i].displayName;
    }
  }
  return displayNameForCategory(category);
}

function displayNameForCategory(category: ActivityCategory): string {
  switch (category) {
    case ActivityCategory.BOOKSTORE:
      return '躲进书店';
    case ActivityCategory.CAFE:
      return '找家咖啡馆坐坐';
    case ActivityCategory.CINEMA:
      return '看场电影';
    case ActivityCategory.MUSEUM:
      return '逛博物馆或美术馆';
    case ActivityCategory.PARK:
      return '去公园走走';
    case ActivityCategory.ATTRACTION:
      return '看看附近景点';
    case ActivityCategory.SHOPPING_CENTER:
      return '逛室内商场';
    case ActivityCategory.LIBRARY:
      return '去图书馆待一会儿';
    default:
      return '选择一个活动';
  }
}

function isOutdoorCategory(category: ActivityCategory): boolean {
  return category === ActivityCategory.PARK || category === ActivityCategory.ATTRACTION;
}

function iconGlyphFor(category: ActivityCategory): string {
  switch (category) {
    case ActivityCategory.PARK:
      return '△';
    case ActivityCategory.ATTRACTION:
      return '⌁';
    case ActivityCategory.BOOKSTORE:
      return '▯';
    case ActivityCategory.CAFE:
      return '∪';
    case ActivityCategory.CINEMA:
      return '▣';
    case ActivityCategory.MUSEUM:
      return '⌂';
    case ActivityCategory.SHOPPING_CENTER:
      return '◇';
    case ActivityCategory.LIBRARY:
      return '□';
    default:
      return '•';
  }
}

function supportTextFor(category: ActivityCategory, restrictOutdoor: boolean): string {
  if (restrictOutdoor && isOutdoorCategory(category)) {
    return '当前天气下请缩短户外停留';
  }
  switch (category) {
    case ActivityCategory.BOOKSTORE:
    case ActivityCategory.LIBRARY:
      return '安静停留';
    case ActivityCategory.CAFE:
      return '坐坐避一会儿';
    case ActivityCategory.CINEMA:
      return '室内 1-2 小时';
    case ActivityCategory.MUSEUM:
      return '室内慢逛';
    case ActivityCategory.PARK:
    case ActivityCategory.ATTRACTION:
      return '短时户外';
    case ActivityCategory.SHOPPING_CENTER:
      return '室内走走';
    default:
      return '适合短暂停留';
  }
}

function precisionLabel(precision: TimePrecision): string {
  switch (precision) {
    case TimePrecision.MINUTE:
      return '分钟级依据';
    case TimePrecision.HOUR:
      return '小时级依据';
    case TimePrecision.SAFETY_RESTRICTION:
      return '安全限制';
    case TimePrecision.CURRENT_STATE:
    default:
      return '当前状态';
  }
}

function buildTimeline(decision: WeatherDecision): HomeTimelineState {
  switch (decision.timePrecision) {
    case TimePrecision.MINUTE:
      return {
        mode: HomeTimelineMode.MINUTE_WINDOW,
        title: '分钟级出发窗口',
        helperText: '精确窗口',
        items: [
          timelineItem('现在', '当前', '先看当前天气', false, false, HomeTimelineSegmentTone.NEUTRAL,
            HomeTimelineTrendLevel.FLAT),
          timelineItem('分钟窗口', minuteConditionTextFor(decision), decision.evidence, true, true,
            timelineToneFor(decision), HomeTimelineTrendLevel.SOFT),
          timelineItem(decision.restrictOutdoor ? '优先室内' : '短时选择',
            decision.restrictOutdoor ? '保守' : '可出发', decision.headline, false, false,
            decision.restrictOutdoor ? HomeTimelineSegmentTone.CAUTION : timelineToneFor(decision),
            decision.restrictOutdoor ? HomeTimelineTrendLevel.LIMITED : HomeTimelineTrendLevel.SOFT)
        ]
      };
    case TimePrecision.HOUR:
      return {
        mode: HomeTimelineMode.HOUR_WINDOW,
        title: '未来 1-2 小时',
        helperText: '',
        items: [
          timelineItem('现在', '当前', currentConditionTextFor(decision), false, false,
            HomeTimelineSegmentTone.NEUTRAL, HomeTimelineTrendLevel.FLAT),
          timelineItem('1 小时内', hourConditionTextFor(decision), decision.evidence, true,
            !isSafetyDecision(decision), timelineToneFor(decision),
            decision.restrictOutdoor ? HomeTimelineTrendLevel.LIMITED : HomeTimelineTrendLevel.SOFT),
          timelineItem('2 小时内', decision.restrictOutdoor ? '保守' : '稳定',
            decision.restrictOutdoor ? '维持保守选择' : '短时稳定参考', false, false,
            decision.restrictOutdoor ? HomeTimelineSegmentTone.CAUTION : timelineToneFor(decision),
            decision.restrictOutdoor ? HomeTimelineTrendLevel.LIMITED : HomeTimelineTrendLevel.SOFT)
        ]
      };
    case TimePrecision.SAFETY_RESTRICTION:
      return {
        mode: HomeTimelineMode.SAFETY_RESTRICTION,
        title: '安全限制',
        helperText: '',
        items: [
          timelineItem('限制', '当前', decision.headline, true, false,
            HomeTimelineSegmentTone.RESTRICTED, HomeTimelineTrendLevel.RESTRICTED),
          timelineItem('依据', '安全优先', decision.evidence, false, false,
            HomeTimelineSegmentTone.RESTRICTED, HomeTimelineTrendLevel.RESTRICTED),
          timelineItem('活动', '室内优先', '户外活动会弱化显示', false, false,
            HomeTimelineSegmentTone.RESTRICTED, HomeTimelineTrendLevel.RESTRICTED)
        ]
      };
    case TimePrecision.CURRENT_STATE:
    default:
      return {
        mode: HomeTimelineMode.CURRENT_STATE,
        title: '当前状态',
        helperText: '',
        items: [
          timelineItem('当前', currentConditionTextFor(decision), decision.headline, true, false,
            timelineToneFor(decision), decision.restrictOutdoor ? HomeTimelineTrendLevel.LIMITED : HomeTimelineTrendLevel.FLAT),
          timelineItem('依据', '状态', decision.evidence, false, false,
            HomeTimelineSegmentTone.NEUTRAL, HomeTimelineTrendLevel.FLAT),
          timelineItem('更新', '时间', decision.updatedAt, false, false,
            HomeTimelineSegmentTone.NEUTRAL, HomeTimelineTrendLevel.FLAT)
        ]
      };
  }
}

function timelineItem(
  label: string,
  conditionText: string,
  detail: string,
  highlighted: boolean,
  isRecommendedDeparture: boolean,
  segmentTone: HomeTimelineSegmentTone,
  trendLevel: HomeTimelineTrendLevel
): HomeTimelineItem {
  return {
    label,
    detail,
    conditionText,
    temperatureText: '',
    highlighted,
    isRecommendedDeparture,
    trendLevel,
    segmentTone
  };
}

function timelineToneFor(decision: WeatherDecision): HomeTimelineSegmentTone {
  if (isSafetyDecision(decision)) {
    return HomeTimelineSegmentTone.RESTRICTED;
  }
  if (decision.restrictOutdoor || decision.decisionType === DecisionType.RAIN) {
    return HomeTimelineSegmentTone.CAUTION;
  }
  return HomeTimelineSegmentTone.OPEN;
}

function isSafetyDecision(decision: WeatherDecision): boolean {
  return decision.decisionType === DecisionType.ALERT ||
    decision.decisionType === DecisionType.FOG ||
    decision.decisionType === DecisionType.HAZE ||
    decision.decisionType === DecisionType.DUST ||
    decision.decisionType === DecisionType.SNOW_OR_ICE ||
    decision.decisionType === DecisionType.HOT_COLD_WINDY ||
    decision.decisionType === DecisionType.DATA_LIMITED;
}

function currentConditionTextFor(decision: WeatherDecision): string {
  switch (decision.decisionType) {
    case DecisionType.SUNLIGHT:
      return '日照';
    case DecisionType.CLOUDY_OVERCAST:
      return '稳定';
    case DecisionType.RAIN:
      return '雨势';
    case DecisionType.FOG:
      return '能见度';
    case DecisionType.HAZE:
      return '空气';
    case DecisionType.ALERT:
      return '预警';
    case DecisionType.DUST:
      return '沙尘';
    case DecisionType.SNOW_OR_ICE:
      return '湿滑';
    case DecisionType.HOT_COLD_WINDY:
      return '体感';
    case DecisionType.DATA_LIMITED:
    default:
      return '保守';
  }
}

function hourConditionTextFor(decision: WeatherDecision): string {
  switch (decision.decisionType) {
    case DecisionType.SUNLIGHT:
      return '柔和窗口';
    case DecisionType.CLOUDY_OVERCAST:
      return '短时稳定';
    case DecisionType.RAIN:
      return '雨势窗口';
    default:
      return currentConditionTextFor(decision);
  }
}

function minuteConditionTextFor(decision: WeatherDecision): string {
  if (decision.decisionType === DecisionType.RAIN) {
    return '雨势窗口';
  }
  return hourConditionTextFor(decision);
}

function safetyNote(decision: WeatherDecision, visual: HomeWeatherVisual): string {
  if (decision.decisionType === DecisionType.DATA_LIMITED) {
    return '天气信息不足，先按保守建议选择室内活动。';
  }
  if (decision.restrictOutdoor || visual.isSafetyFocused) {
    return '当前状态会弱化户外活动，优先选择室内或近距离去处。';
  }
  return '先选一个想做的事。';
}

function alertText(decision: WeatherDecision): string {
  if (decision.activeAlert === null) {
    return '';
  }
  const level: string = decision.activeAlert.levelDescription.length > 0 ?
    `${decision.activeAlert.levelDescription} ` : '';
  return `${level}${decision.activeAlert.title}`;
}
