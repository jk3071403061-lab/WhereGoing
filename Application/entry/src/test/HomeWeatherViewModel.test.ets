import { describe, it, expect } from '@ohos/hypium';
import {
  ActivityCategory,
  ACTIVITY_DISPLAY_NAMES,
  ActivitySuggestion,
  DecisionType,
  TimePrecision,
  WeatherDecision
} from '../main/ets/model/WeatherState';
import { HomeWeatherViewModel } from '../main/ets/viewmodel/HomeWeatherViewModel';

function activity(category: ActivityCategory): ActivitySuggestion {
  return {
    category,
    displayName: ACTIVITY_DISPLAY_NAMES[category]
  };
}

function decision(type: DecisionType, activities: ActivityCategory[]): WeatherDecision {
  return {
    decisionType: type,
    headline: '选中态测试出发窗口',
    evidence: '选中态测试依据',
    timePrecision: TimePrecision.HOUR,
    recommendedActivities: activities.map((cat: ActivityCategory): ActivitySuggestion => activity(cat)),
    restrictOutdoor: type === DecisionType.RAIN,
    activeAlert: null,
    updatedAt: '2026-05-28T10:00:00.000Z',
    cityName: '深圳'
  };
}

export default function homeWeatherViewModelTest() {
  describe('HomeWeatherViewModel', () => {
    it('should_start_without_selected_activity', 0, () => {
      const vm: HomeWeatherViewModel = new HomeWeatherViewModel();
      const d: WeatherDecision = decision(DecisionType.RAIN, [
        ActivityCategory.BOOKSTORE,
        ActivityCategory.CAFE,
        ActivityCategory.CINEMA
      ]);
      vm.syncDecision(d);
      expect(vm.selectedCategory === null).assertEqual(true);
      expect(vm.primaryCtaText(d)).assertEqual('先选一个想做的事');
      expect(vm.primaryCtaEnabled(d)).assertEqual(false);
    });

    it('should_select_activity_and_specific_cta', 0, () => {
      const vm: HomeWeatherViewModel = new HomeWeatherViewModel();
      const d: WeatherDecision = decision(DecisionType.RAIN, [
        ActivityCategory.BOOKSTORE,
        ActivityCategory.CAFE,
        ActivityCategory.CINEMA
      ]);
      vm.syncDecision(d);
      vm.selectActivity(ActivityCategory.BOOKSTORE);
      expect(vm.selectedCategory).assertEqual(ActivityCategory.BOOKSTORE);
      expect(vm.primaryCtaText(d)).assertEqual('查看附近书店');
      expect(vm.primaryCtaEnabled(d)).assertEqual(true);
      expect(vm.selectionContract(d)!.category).assertEqual(ActivityCategory.BOOKSTORE);
    });

    it('should_record_compact_selection_hint_when_primary_cta_is_clicked', 0, () => {
      const vm: HomeWeatherViewModel = new HomeWeatherViewModel();
      const d: WeatherDecision = decision(DecisionType.CLOUDY_OVERCAST, [
        ActivityCategory.PARK,
        ActivityCategory.BOOKSTORE,
        ActivityCategory.MUSEUM
      ]);
      vm.syncDecision(d);
      vm.selectActivity(ActivityCategory.MUSEUM);
      vm.handlePrimaryCta(d);
      expect(vm.lastActionHint).assertEqual('已选好活动');
      expect(vm.lastActionHint.indexOf('步行')).assertEqual(-1);
      expect(vm.lastActionHint.indexOf('路线')).assertEqual(-1);
      expect(vm.lastSelectionCategory).assertEqual(ActivityCategory.MUSEUM);
    });

    it('should_clear_selection_when_new_decision_does_not_contain_previous_activity', 0, () => {
      const vm: HomeWeatherViewModel = new HomeWeatherViewModel();
      const rainy: WeatherDecision = decision(DecisionType.RAIN, [
        ActivityCategory.BOOKSTORE,
        ActivityCategory.CAFE,
        ActivityCategory.CINEMA
      ]);
      const sunny: WeatherDecision = decision(DecisionType.SUNLIGHT, [
        ActivityCategory.PARK,
        ActivityCategory.ATTRACTION,
        ActivityCategory.CAFE
      ]);
      vm.syncDecision(rainy);
      vm.selectActivity(ActivityCategory.BOOKSTORE);
      vm.syncDecision(sunny);
      expect(vm.selectedCategory === null).assertEqual(true);
      expect(vm.primaryCtaText(sunny)).assertEqual('先选一个想做的事');
    });

    it('should_clear_selection_when_activity_is_not_in_visible_three_items', 0, () => {
      const vm: HomeWeatherViewModel = new HomeWeatherViewModel();
      const d: WeatherDecision = decision(DecisionType.CLOUDY_OVERCAST, [
        ActivityCategory.PARK,
        ActivityCategory.BOOKSTORE,
        ActivityCategory.MUSEUM,
        ActivityCategory.CAFE
      ]);
      vm.syncDecision(d);
      vm.selectActivity(ActivityCategory.CAFE);
      vm.syncDecision(d);
      expect(vm.selectedCategory === null).assertEqual(true);
      expect(vm.primaryCtaEnabled(d)).assertEqual(false);
    });
  });
}
