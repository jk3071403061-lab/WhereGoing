import {
  ActivityCategory,
  WeatherDecision
} from '../model/WeatherState';
import {
  StageFourSelectionContract,
  buildHomeWeatherUiState,
  buildStageFourSelection
} from '../model/HomeWeatherState';

@ObservedV2
export class HomeWeatherViewModel {
  @Trace selectedCategory: ActivityCategory | null = null;
  @Trace lastActionHint: string = '';
  @Trace lastSelectionCategory: ActivityCategory | null = null;

  private lastDecisionKey: string = '';

  syncDecision(decision: WeatherDecision): void {
    const key: string = this.decisionKey(decision);
    if (this.lastDecisionKey !== key) {
      this.lastActionHint = '';
      this.lastDecisionKey = key;
    }

    if (this.selectedCategory !== null && !this.containsActivity(decision, this.selectedCategory)) {
      this.selectedCategory = null;
    }
  }

  selectActivity(category: ActivityCategory): void {
    this.selectedCategory = category;
    this.lastActionHint = '';
  }

  clearSelection(): void {
    this.selectedCategory = null;
    this.lastActionHint = '';
  }

  primaryCtaText(decision: WeatherDecision): string {
    this.syncDecision(decision);
    return buildHomeWeatherUiState(decision, this.selectedCategory).primaryCtaText;
  }

  primaryCtaEnabled(decision: WeatherDecision): boolean {
    this.syncDecision(decision);
    return buildHomeWeatherUiState(decision, this.selectedCategory).primaryCtaEnabled;
  }

  selectionContract(decision: WeatherDecision): StageFourSelectionContract | null {
    this.syncDecision(decision);
    return buildStageFourSelection(decision, this.selectedCategory);
  }

  handlePrimaryCta(decision: WeatherDecision): void {
    const contract: StageFourSelectionContract | null = this.selectionContract(decision);
    if (contract === null) {
      this.lastActionHint = '先选一个想做的事';
      return;
    }
    this.lastSelectionCategory = contract.category;
    this.lastActionHint = contract.nextStageHint;
  }

  private containsActivity(decision: WeatherDecision, category: ActivityCategory): boolean {
    const limit: number = decision.recommendedActivities.length < 3 ? decision.recommendedActivities.length : 3;
    for (let i = 0; i < limit; i++) {
      if (decision.recommendedActivities[i].category === category) {
        return true;
      }
    }
    return false;
  }

  private decisionKey(decision: WeatherDecision): string {
    let categories: string = '';
    for (let i = 0; i < decision.recommendedActivities.length; i++) {
      categories += decision.recommendedActivities[i].category;
      if (i < decision.recommendedActivities.length - 1) {
        categories += '|';
      }
    }
    return `${decision.decisionType}:${decision.headline}:${categories}`;
  }
}
