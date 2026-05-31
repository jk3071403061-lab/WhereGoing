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
  HomeActivityVisualEmphasis,
  HomeTimelineMode,
  HomeTimelineSegmentTone,
  HomeWeatherTone,
  buildHomeWeatherUiState,
  buildStageFourSelection,
  getActivityCtaText,
  getActivityItemRenderKey,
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

      it('should_map_every_decision_type_to_clear_theme_and_local_decoration_resource', 0, () => {
        const expectedNames: string[] = [
          'weather_rainy_soft_cloud',
          'weather_sunny_soft_sun',
          'weather_cloudy_soft_clouds',
          'weather_fog_soft_mist',
          'weather_haze_soft_air',
          'weather_alert_soft_warning',
          'weather_dust_soft_sand',
          'weather_snow_ice_soft',
          'weather_windy_temp_soft',
          'weather_cloudy_soft_clouds'
        ];
        const types: DecisionType[] = [
          DecisionType.RAIN,
          DecisionType.SUNLIGHT,
          DecisionType.CLOUDY_OVERCAST,
          DecisionType.FOG,
          DecisionType.HAZE,
          DecisionType.ALERT,
          DecisionType.DUST,
          DecisionType.SNOW_OR_ICE,
          DecisionType.HOT_COLD_WINDY,
          DecisionType.DATA_LIMITED
        ];

        for (let i = 0; i < types.length; i++) {
          const visual: HomeWeatherVisual = getDecisionVisual(types[i]);
          expect(visual.decorationResourceName).assertEqual(expectedNames[i]);
          expect(visual.decorationOpacity >= 0.28).assertEqual(true);
          expect(visual.decorationOpacity <= 0.46).assertEqual(true);
          expect(visual.statusLabel.length > 0).assertEqual(true);
        }

        expect(getDecisionVisual(DecisionType.DUST).tone).assertEqual(HomeWeatherTone.DUST);
        expect(getDecisionVisual(DecisionType.SNOW_OR_ICE).tone).assertEqual(HomeWeatherTone.SNOW_ICE);
        expect(getDecisionVisual(DecisionType.HOT_COLD_WINDY).tone).assertEqual(HomeWeatherTone.HOT_COLD_WINDY);
        expect(getDecisionVisual(DecisionType.DATA_LIMITED).isSafetyFocused).assertEqual(true);
      });

      it('should_provide_weather_specific_page_background_colors', 0, () => {
        const sunny: HomeWeatherVisual = getDecisionVisual(DecisionType.SUNLIGHT);
        const rain: HomeWeatherVisual = getDecisionVisual(DecisionType.RAIN);
        const haze: HomeWeatherVisual = getDecisionVisual(DecisionType.HAZE);

        expect(sunny.pageTopColor).assertEqual('#DDF5FF');
        expect(sunny.pageBottomColor).assertEqual('#FFFDF7');
        expect(sunny.pageGlowColor).assertEqual('#FFE58A');
        expect(rain.pageTopColor === sunny.pageTopColor).assertEqual(false);
        expect(haze.pageTopColor === sunny.pageTopColor).assertEqual(false);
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

      it('should_not_use_route_or_future_stage_copy_in_home_cta_context', 0, () => {
        const ui: HomeWeatherUiState = buildHomeWeatherUiState(decision(DecisionType.SUNLIGHT), null);
        expect(ui.safetyNote.indexOf('下一阶段')).assertEqual(-1);
        expect(ui.safetyNote.indexOf('步行')).assertEqual(-1);
        expect(ui.safetyNote.indexOf('路线')).assertEqual(-1);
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

      it('should_only_use_recommended_activities_without_fallback_items', 0, () => {
        const ui: HomeWeatherUiState = buildHomeWeatherUiState(decision(DecisionType.CLOUDY_OVERCAST, [
          ActivityCategory.PARK,
          ActivityCategory.BOOKSTORE
        ]), null);
        expect(ui.activityItems.length).assertEqual(2);
        expect(ui.activityItems[0].category).assertEqual(ActivityCategory.PARK);
        expect(ui.activityItems[1].category).assertEqual(ActivityCategory.BOOKSTORE);
      });

      it('should_disable_primary_cta_until_activity_is_selected', 0, () => {
        const ui: HomeWeatherUiState = buildHomeWeatherUiState(decision(DecisionType.SUNLIGHT), null);
        expect(ui.primaryCtaEnabled).assertEqual(false);
        expect(ui.primaryCtaText).assertEqual('先选一个想做的事');
        expect(ui.selectionContract === null).assertEqual(true);
      });

      it('should_mark_first_activity_as_default_recommendation_with_stable_icon', 0, () => {
        const ui: HomeWeatherUiState = buildHomeWeatherUiState(decision(DecisionType.SUNLIGHT, [
          ActivityCategory.PARK,
          ActivityCategory.ATTRACTION,
          ActivityCategory.CAFE
        ]), null);
        expect(ui.activityItems[0].recommended).assertEqual(true);
        expect(ui.activityItems[1].recommended).assertEqual(false);
        expect(ui.activityItems[2].recommended).assertEqual(false);
        expect(ui.activityItems[0].iconGlyph.length > 0).assertEqual(true);
        expect(ui.activityItems[0].iconGlyph === ui.activityItems[0].displayName.substring(0, 1)).assertEqual(false);
      });

      it('should_mark_selected_activity_and_build_stage_four_selection_contract', 0, () => {
        const d = decision(DecisionType.RAIN);
        const ui: HomeWeatherUiState = buildHomeWeatherUiState(d, ActivityCategory.BOOKSTORE);
        expect(ui.primaryCtaEnabled).assertEqual(true);
        expect(ui.primaryCtaText).assertEqual('查看附近书店');
        expect(ui.activityItems[0].selected).assertEqual(true);
        expect(ui.activityItems[0].recommended).assertEqual(true);
        expect(ui.selectionContract === null).assertEqual(false);
        expect(ui.selectionContract!.category).assertEqual(ActivityCategory.BOOKSTORE);
        expect(ui.selectionContract!.weatherDecisionType).assertEqual(DecisionType.RAIN);
        expect(ui.selectionContract!.weatherHeadline).assertEqual(d.headline);
        expect(ui.selectionContract!.nextStageHint).assertEqual('已选好活动');
      });

      it('should_keep_selected_activity_highlight_separate_from_default_recommendation', 0, () => {
        const ui: HomeWeatherUiState = buildHomeWeatherUiState(decision(DecisionType.CLOUDY_OVERCAST, [
          ActivityCategory.PARK,
          ActivityCategory.BOOKSTORE,
          ActivityCategory.MUSEUM
        ]), ActivityCategory.BOOKSTORE);
        expect(ui.activityItems[0].recommended).assertEqual(true);
        expect(ui.activityItems[0].selected).assertEqual(false);
        expect(ui.activityItems[1].recommended).assertEqual(false);
        expect(ui.activityItems[1].selected).assertEqual(true);
        expect(JSON.stringify(ui.activityItems[0]).indexOf('selectionBadgeText')).assertEqual(-1);
        expect(JSON.stringify(ui.activityItems[1]).indexOf('\u5DF2\u9009') >= 0).assertEqual(true);
      });

      it('should_change_activity_render_key_when_item_becomes_selected', 0, () => {
        const ui: HomeWeatherUiState = buildHomeWeatherUiState(decision(DecisionType.CLOUDY_OVERCAST, [
          ActivityCategory.PARK,
          ActivityCategory.BOOKSTORE,
          ActivityCategory.MUSEUM
        ]), null);
        const normalKey: string = getActivityItemRenderKey(ui.activityItems[1], null);
        const selectedKey: string = getActivityItemRenderKey(ui.activityItems[1], ActivityCategory.BOOKSTORE);
        expect(normalKey === selectedKey).assertEqual(false);
        expect(selectedKey.indexOf('selected') >= 0).assertEqual(true);
      });

      it('should_describe_time_precision_without_inventing_weather_data', 0, () => {
        const minuteUi: HomeWeatherUiState =
          buildHomeWeatherUiState(decisionWithPrecision(DecisionType.RAIN, TimePrecision.MINUTE), null);
        const hourUi: HomeWeatherUiState =
          buildHomeWeatherUiState(decisionWithPrecision(DecisionType.RAIN, TimePrecision.HOUR), null);
        const currentUi: HomeWeatherUiState =
          buildHomeWeatherUiState(decisionWithPrecision(DecisionType.CLOUDY_OVERCAST, TimePrecision.CURRENT_STATE), null);
        const safetyUi: HomeWeatherUiState =
          buildHomeWeatherUiState(decisionWithPrecision(DecisionType.ALERT, TimePrecision.SAFETY_RESTRICTION), null);
        expect(minuteUi.precisionLabel).assertEqual('分钟级依据');
        expect(hourUi.precisionLabel).assertEqual('小时级依据');
        expect(currentUi.precisionLabel).assertEqual('当前状态');
        expect(safetyUi.precisionLabel).assertEqual('安全限制');
        expect(minuteUi.timeline.mode).assertEqual(HomeTimelineMode.MINUTE_WINDOW);
        expect(hourUi.timeline.mode).assertEqual(HomeTimelineMode.HOUR_WINDOW);
        expect(currentUi.timeline.mode).assertEqual(HomeTimelineMode.CURRENT_STATE);
        expect(safetyUi.timeline.mode).assertEqual(HomeTimelineMode.SAFETY_RESTRICTION);
        expect(currentUi.timeline.items[1].label.indexOf('未来')).assertEqual(-1);
      });

      it('should_build_hour_window_as_trend_with_recommended_departure_without_fake_temperature', 0, () => {
        const ui: HomeWeatherUiState =
          buildHomeWeatherUiState(decisionWithPrecision(DecisionType.CLOUDY_OVERCAST, TimePrecision.HOUR), null);
        expect(ui.timeline.mode).assertEqual(HomeTimelineMode.HOUR_WINDOW);
        expect(ui.timeline.items[0].label).assertEqual('现在');
        expect(ui.timeline.items[1].label).assertEqual('1 小时内');
        expect(ui.timeline.items[2].label).assertEqual('2 小时内');
        expect(ui.timeline.items[1].isRecommendedDeparture).assertEqual(true);
        expect(ui.timeline.items[1].segmentTone).assertEqual(HomeTimelineSegmentTone.OPEN);
        expect(ui.timeline.items[1].temperatureText).assertEqual('');
        expect(JSON.stringify(ui.timeline).indexOf('宜出行')).assertEqual(-1);
      });

      it('should_keep_current_state_timeline_from_showing_future_trend', 0, () => {
        const ui: HomeWeatherUiState =
          buildHomeWeatherUiState(decisionWithPrecision(DecisionType.CLOUDY_OVERCAST, TimePrecision.CURRENT_STATE), null);
        const timelineText: string = JSON.stringify(ui.timeline);
        expect(ui.timeline.mode).assertEqual(HomeTimelineMode.CURRENT_STATE);
        expect(ui.timeline.items[0].isRecommendedDeparture).assertEqual(false);
        expect(timelineText.indexOf('1 小时')).assertEqual(-1);
        expect(timelineText.indexOf('2 小时')).assertEqual(-1);
        expect(timelineText.indexOf('未来')).assertEqual(-1);
      });

      it('should_render_safety_restriction_as_restricted_timeline_without_departure_copy', 0, () => {
        const ui: HomeWeatherUiState =
          buildHomeWeatherUiState(decisionWithPrecision(DecisionType.ALERT, TimePrecision.SAFETY_RESTRICTION), null);
        expect(ui.timeline.mode).assertEqual(HomeTimelineMode.SAFETY_RESTRICTION);
        expect(ui.timeline.items[0].segmentTone).assertEqual(HomeTimelineSegmentTone.RESTRICTED);
        expect(ui.timeline.items[0].isRecommendedDeparture).assertEqual(false);
        expect(JSON.stringify(ui.timeline).indexOf('宜出行')).assertEqual(-1);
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

      it('should_weaken_outdoor_activity_visuals_when_weather_restricts_outdoor', 0, () => {
        const ui: HomeWeatherUiState = buildHomeWeatherUiState(decision(DecisionType.RAIN, [
          ActivityCategory.PARK,
          ActivityCategory.ATTRACTION,
          ActivityCategory.BOOKSTORE
        ]), null);
        expect(ui.activityItems[0].outdoorRestricted).assertEqual(true);
        expect(ui.activityItems[0].visualEmphasis).assertEqual(HomeActivityVisualEmphasis.MUTED);
        expect(ui.activityItems[1].visualEmphasis).assertEqual(HomeActivityVisualEmphasis.MUTED);
        expect(ui.activityItems[2].visualEmphasis).assertEqual(HomeActivityVisualEmphasis.NORMAL);
      });
    });
  });
}
