import { describe, it, expect } from '@ohos/hypium';
import {
  ActivityCategory,
  ACTIVITY_DISPLAY_NAMES,
  ActivitySuggestion,
  DecisionType,
  TimePrecision,
  WeatherDecision
} from '../main/ets/model/WeatherState';
import {
  HomeWeatherUiState,
  HomeWeatherVisual,
  StageFourSelectionContract,
  HomeWeatherTone,
  buildHomeWeatherUiState,
  buildStageFourSelection,
  getActivityCtaText,
  getDecisionVisual
} from '../main/ets/model/HomeWeatherState';

function activity(category: ActivityCategory): ActivitySuggestion {
  return {
    category,
    displayName: ACTIVITY_DISPLAY_NAMES[category]
  };
}

function decision(type: DecisionType, activities?: ActivityCategory[]): WeatherDecision {
  const cats = activities ?? [
    ActivityCategory.BOOKSTORE,
    ActivityCategory.CAFE,
    ActivityCategory.CINEMA
  ];
  return {
    decisionType: type,
    headline: '阶段三测试出发窗口',
    evidence: '阶段二决策依据',
    timePrecision: TimePrecision.HOUR,
    recommendedActivities: cats.map((cat: ActivityCategory): ActivitySuggestion => activity(cat)),
    restrictOutdoor: type === DecisionType.RAIN ||
      type === DecisionType.FOG ||
      type === DecisionType.HAZE ||
      type === DecisionType.ALERT,
    activeAlert: type === DecisionType.ALERT ? {
      title: '暴雨预警',
      level: 3,
      levelDescription: '橙色',
      type: 2,
      typeDescription: '暴雨',
      attributions: ['预警来源']
    } : null,
    updatedAt: '2026-05-28T10:00:00.000Z',
    cityName: '深圳'
  };
}

function decisionWithPrecision(type: DecisionType, precision: TimePrecision): WeatherDecision {
  const d: WeatherDecision = decision(type);
  d.timePrecision = precision;
  return d;
}

export default function homeWeatherStateTest() {
  describe('HomeWeatherState', () => {
    describe('Decision visuals', () => {
      it('should_map_six_priority_states_to_distinct_visual_tones', 0, () => {
        expect(getDecisionVisual(DecisionType.RAIN).tone).assertEqual(HomeWeatherTone.RAIN);
        expect(getDecisionVisual(DecisionType.SUNLIGHT).tone).assertEqual(HomeWeatherTone.SUNLIGHT);
        expect(getDecisionVisual(DecisionType.CLOUDY_OVERCAST).tone).assertEqual(HomeWeatherTone.CLOUDY);
        expect(getDecisionVisual(DecisionType.FOG).tone).assertEqual(HomeWeatherTone.FOG);
        expect(getDecisionVisual(DecisionType.HAZE).tone).assertEqual(HomeWeatherTone.HAZE);
        expect(getDecisionVisual(DecisionType.ALERT).tone).assertEqual(HomeWeatherTone.ALERT);
      });

      it('should_map_generic_safety_and_limited_states_without_blank_visuals', 0, () => {
        const types: DecisionType[] = [
          DecisionType.DUST,
          DecisionType.SNOW_OR_ICE,
          DecisionType.HOT_COLD_WINDY,
          DecisionType.DATA_LIMITED
        ];
        for (let i = 0; i < types.length; i++) {
          const visual: HomeWeatherVisual = getDecisionVisual(types[i]);
          expect(visual.statusLabel.length > 0).assertEqual(true);
          expect(visual.backgroundColor.length > 0).assertEqual(true);
          expect(visual.primaryColor.length > 0).assertEqual(true);
          expect(visual.tone === HomeWeatherTone.RAIN).assertEqual(false);
          expect(visual.tone === HomeWeatherTone.SUNLIGHT).assertEqual(false);
        }
      });
    });

    describe('Activity CTA contract', () => {
      it('should_return_specific_cta_for_each_stable_activity_category', 0, () => {
        expect(getActivityCtaText(ActivityCategory.BOOKSTORE)).assertEqual('查看附近书店');
        expect(getActivityCtaText(ActivityCategory.CAFE)).assertEqual('查看附近咖啡馆');
        expect(getActivityCtaText(ActivityCategory.CINEMA)).assertEqual('查看附近电影院');
        expect(getActivityCtaText(ActivityCategory.MUSEUM)).assertEqual('查看附近博物馆');
        expect(getActivityCtaText(ActivityCategory.PARK)).assertEqual('查看附近公园');
        expect(getActivityCtaText(ActivityCategory.ATTRACTION)).assertEqual('查看附近景点');
        expect(getActivityCtaText(ActivityCategory.SHOPPING_CENTER)).assertEqual('查看附近商场');
        expect(getActivityCtaText(ActivityCategory.LIBRARY)).assertEqual('查看附近图书馆');
      });

      it('should_not_use_generic_stage_two_cta_text', 0, () => {
        const ui: HomeWeatherUiState = buildHomeWeatherUiState(decision(DecisionType.RAIN), ActivityCategory.BOOKSTORE);
        expect(ui.primaryCtaText).assertEqual('查看附近书店');
        expect(ui.primaryCtaText.indexOf('看看附近去哪')).assertEqual(-1);
      });
    });

    describe('Home UI state', () => {
      it('should_render_exactly_three_activity_items_from_weather_decision', 0, () => {
        const ui: HomeWeatherUiState = buildHomeWeatherUiState(decision(DecisionType.CLOUDY_OVERCAST, [
          ActivityCategory.PARK,
          ActivityCategory.BOOKSTORE,
          ActivityCategory.MUSEUM
        ]), null);
        expect(ui.activityItems.length).assertEqual(3);
        expect(ui.activityItems[0].category).assertEqual(ActivityCategory.PARK);
        expect(ui.activityItems[1].category).assertEqual(ActivityCategory.BOOKSTORE);
        expect(ui.activityItems[2].category).assertEqual(ActivityCategory.MUSEUM);
      });

      it('should_disable_primary_cta_until_activity_is_selected', 0, () => {
        const ui: HomeWeatherUiState = buildHomeWeatherUiState(decision(DecisionType.SUNLIGHT), null);
        expect(ui.primaryCtaEnabled).assertEqual(false);
        expect(ui.primaryCtaText).assertEqual('先选一个想做的事');
        expect(ui.selectionContract === null).assertEqual(true);
      });

      it('should_mark_selected_activity_and_build_stage_four_selection_contract', 0, () => {
        const d = decision(DecisionType.RAIN);
        const ui: HomeWeatherUiState = buildHomeWeatherUiState(d, ActivityCategory.BOOKSTORE);
        expect(ui.primaryCtaEnabled).assertEqual(true);
        expect(ui.primaryCtaText).assertEqual('查看附近书店');
        expect(ui.activityItems[0].selected).assertEqual(true);
        expect(ui.selectionContract === null).assertEqual(false);
        expect(ui.selectionContract!.category).assertEqual(ActivityCategory.BOOKSTORE);
        expect(ui.selectionContract!.weatherDecisionType).assertEqual(DecisionType.RAIN);
        expect(ui.selectionContract!.weatherHeadline).assertEqual(d.headline);
        expect(ui.selectionContract!.nextStageHint).assertEqual('附近地点将在下一阶段接入');
      });

      it('should_describe_time_precision_without_inventing_weather_data', 0, () => {
        const minuteUi: HomeWeatherUiState =
          buildHomeWeatherUiState(decisionWithPrecision(DecisionType.RAIN, TimePrecision.MINUTE), null);
        const hourUi: HomeWeatherUiState =
          buildHomeWeatherUiState(decisionWithPrecision(DecisionType.RAIN, TimePrecision.HOUR), null);
        const safetyUi: HomeWeatherUiState =
          buildHomeWeatherUiState(decisionWithPrecision(DecisionType.ALERT, TimePrecision.SAFETY_RESTRICTION), null);
        expect(minuteUi.precisionLabel).assertEqual('分钟级依据');
        expect(hourUi.precisionLabel).assertEqual('小时级依据');
        expect(safetyUi.precisionLabel).assertEqual('安全限制');
      });

      it('should_return_null_contract_when_selected_activity_is_not_in_current_decision', 0, () => {
        const d = decision(DecisionType.SUNLIGHT, [
          ActivityCategory.PARK,
          ActivityCategory.ATTRACTION,
          ActivityCategory.CAFE
        ]);
        const contract: StageFourSelectionContract | null =
          buildStageFourSelection(d, ActivityCategory.BOOKSTORE);
        expect(contract === null).assertEqual(true);
      });
    });
  });
}
