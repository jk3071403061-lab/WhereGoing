import { ActivityCategory, WeatherDecision } from '../model/WeatherState';
import {
  HomeWeatherUiState,
  buildHomeWeatherUiState
} from '../model/HomeWeatherState';
import { HomeWeatherViewModel } from '../viewmodel/HomeWeatherViewModel';
import { ActivityMenu } from './ActivityMenu';
import { BottomActionBar } from './BottomActionBar';
import { DepartureWindowCard } from './DepartureWindowCard';

@ComponentV2
export struct HomeWeatherView {
  @Require @Param decision: WeatherDecision;
  @Require @Param viewModel: HomeWeatherViewModel;
  @Local selectedCategory: ActivityCategory | null = null;

  build() {
    Stack() {
      this.backgroundLayer();
      Scroll() {
        Column({ space: 18 }) {
          this.headerArea();
          DepartureWindowCard({ uiState: this.uiState() });
          this.evidenceArea();
          ActivityMenu({
            items: this.uiState().activityItems,
            visual: this.uiState().visual,
            selectedCategory: this.uiState().selectedCategory,
            onSelect: (category: ActivityCategory) => {
              this.viewModel.selectActivity(category);
              this.selectedCategory = category;
            }
          });
          BottomActionBar({
            uiState: this.uiState(),
            lastActionHint: this.viewModel.lastActionHint,
            onPrimaryClick: () => {
              this.viewModel.handlePrimaryCta(this.decision);
            }
          });
          this.footerArea();
        }
        .width('100%')
        .padding({ left: 22, right: 22, top: 40, bottom: 28 })
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.uiState().visual.pageBottomColor)
  }

  private uiState(): HomeWeatherUiState {
    this.viewModel.syncDecision(this.decision);
    const selectedCategory: ActivityCategory | null =
      this.selectedCategory !== null ? this.selectedCategory : this.viewModel.selectedCategory;
    return buildHomeWeatherUiState(this.decision, selectedCategory);
  }

  @Builder
  private backgroundLayer() {
    Stack({ alignContent: Alignment.TopEnd }) {
      Column() {
        Row()
          .width('100%')
          .height('44%')
          .linearGradient({
            direction: GradientDirection.Bottom,
            colors: [
              [this.uiState().visual.pageTopColor, 0.0],
              [this.uiState().visual.pageMidColor, 0.72],
              [this.uiState().visual.pageBottomColor, 1.0]
            ]
          });
        Row()
          .width('100%')
          .layoutWeight(1)
          .linearGradient({
            direction: GradientDirection.Bottom,
            colors: [
              [this.uiState().visual.pageBottomColor, 0.0],
              ['#FFFFFF', 1.0]
            ]
          });
      }
      .width('100%')
      .height('100%');

      Circle()
        .width(230)
        .height(230)
        .fill(this.uiState().visual.pageGlowColor)
        .opacity(0.42)
        .margin({ top: 82, right: -68 });
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  private headerArea() {
    Row() {
      Column({ space: 4 }) {
        Text('等会儿去哪')
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.uiState().visual.textColor);
        Text(this.uiState().cityLine)
          .fontSize(14)
          .fontColor(this.uiState().visual.mutedTextColor);
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start);

      Row({ space: 8 }) {
        Text(this.uiState().visual.statusLabel)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.uiState().visual.primaryColor);
        Text(this.uiState().visual.weatherIconText)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.uiState().visual.primaryColor)
          .width(34)
          .height(34)
          .textAlign(TextAlign.Center)
          .borderRadius(17)
          .backgroundColor(this.uiState().visual.cardColor)
          .border({ width: 1, color: this.uiState().visual.outlineColor });
      }
      .alignItems(VerticalAlign.Center);
    }
    .width('100%')
  }

  @Builder
  private evidenceArea() {
    Column({ space: 8 }) {
      Text(this.uiState().visual.isSafetyFocused ? '安全依据' : '出发依据')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.uiState().visual.textColor);
      Text(this.uiState().safetyNote)
        .fontSize(14)
        .fontColor(this.uiState().visual.mutedTextColor)
        .lineHeight(21);
    }
    .width('100%')
    .padding({ left: 4, right: 4 })
  }

  @Builder
  private footerArea() {
    Column({ space: 4 }) {
      Text(this.uiState().footerText)
        .fontSize(11)
        .fontColor(this.uiState().visual.mutedTextColor)
        .textAlign(TextAlign.Center);
      Text('数据来源：和风天气')
        .fontSize(11)
        .fontColor(this.uiState().visual.mutedTextColor)
        .textAlign(TextAlign.Center);
    }
    .width('100%')
  }
}
