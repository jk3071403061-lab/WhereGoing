import { WeatherDecision } from '../model/WeatherState';
import {
  HomeActivityItem,
  HomeWeatherUiState,
  buildHomeWeatherUiState
} from '../model/HomeWeatherState';
import { HomeWeatherViewModel } from '../viewmodel/HomeWeatherViewModel';

@ComponentV2
export struct HomeWeatherView {
  @Require @Param decision: WeatherDecision;
  @Require @Param viewModel: HomeWeatherViewModel;

  build() {
    Scroll() {
      Column({ space: 18 }) {
        this.headerArea();
        this.departureWindowCard();
        this.evidenceArea();
        this.activityMenu();
        this.primaryAction();
        this.footerArea();
      }
      .width('100%')
      .padding({ left: 22, right: 22, top: 40, bottom: 28 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.uiState().visual.backgroundColor)
  }

  private uiState(): HomeWeatherUiState {
    return buildHomeWeatherUiState(this.decision, this.viewModel.selectedCategory);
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
  private departureWindowCard() {
    Column({ space: 14 }) {
      Row() {
        Text(this.uiState().precisionLabel)
          .fontSize(12)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.uiState().visual.primaryColor)
          .padding({ left: 12, right: 12, top: 6, bottom: 6 })
          .borderRadius(14)
          .backgroundColor(this.uiState().visual.backgroundColor);
        Blank();
        if (this.uiState().alertText.length > 0) {
          Text(this.uiState().alertText)
            .fontSize(12)
            .fontColor('#FFFFFF')
            .padding({ left: 10, right: 10, top: 6, bottom: 6 })
            .borderRadius(14)
            .backgroundColor(this.uiState().visual.primaryColor)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis });
        }
      }
      .width('100%');

      Text(this.uiState().windowTitle)
        .fontSize(27)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.uiState().visual.textColor)
        .lineHeight(34)
        .maxLines(3)
        .textOverflow({ overflow: TextOverflow.Ellipsis });

      Text(this.uiState().windowEvidence)
        .fontSize(15)
        .fontColor(this.uiState().visual.mutedTextColor)
        .lineHeight(22)
        .maxLines(3)
        .textOverflow({ overflow: TextOverflow.Ellipsis });

      Row({ space: 8 }) {
        ForEach(this.uiState().timelineItems, (item: string) => {
          this.timelineChip(item);
        }, (item: string) => item);
      }
      .width('100%');
    }
    .width('100%')
    .padding({ left: 22, right: 22, top: 22, bottom: 22 })
    .backgroundColor(this.uiState().visual.cardColor)
    .borderRadius(28)
    .border({ width: 1, color: this.uiState().visual.outlineColor })
  }

  @Builder
  private timelineChip(item: string) {
    Text(item)
      .fontSize(12)
      .fontColor(this.uiState().visual.mutedTextColor)
      .maxLines(1)
      .textOverflow({ overflow: TextOverflow.Ellipsis })
      .layoutWeight(1)
      .padding({ left: 10, right: 10, top: 7, bottom: 7 })
      .borderRadius(14)
      .backgroundColor(this.uiState().visual.backgroundColor);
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
  private activityMenu() {
    Column({ space: 12 }) {
      Row() {
        Text('今天适合这样过')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.uiState().visual.textColor);
        Blank();
        Text('3 个选择')
          .fontSize(12)
          .fontColor(this.uiState().visual.primaryColor)
          .padding({ left: 10, right: 10, top: 5, bottom: 5 })
          .borderRadius(12)
          .backgroundColor(this.uiState().visual.cardColor)
          .border({ width: 1, color: this.uiState().visual.outlineColor });
      }
      .width('100%');

      ForEach(this.uiState().activityItems, (item: HomeActivityItem) => {
        this.activityRow(item);
      }, (item: HomeActivityItem) => item.category);
    }
    .width('100%')
  }

  @Builder
  private activityRow(item: HomeActivityItem) {
    Row({ space: 14 }) {
      Text(item.displayName.substring(0, 1))
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor(item.selected ? '#FFFFFF' : this.uiState().visual.primaryColor)
        .width(46)
        .height(46)
        .textAlign(TextAlign.Center)
        .borderRadius(23)
        .backgroundColor(item.selected ? this.uiState().visual.primaryColor : this.uiState().visual.backgroundColor);

      Column({ space: 4 }) {
        Row({ space: 8 }) {
          Text(item.displayName)
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(item.selected ? '#FFFFFF' : this.uiState().visual.textColor)
            .layoutWeight(1)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis });
          if (item.outdoorRestricted) {
            Text('谨慎')
              .fontSize(11)
              .fontColor(item.selected ? this.uiState().visual.primaryColor : '#FFFFFF')
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })
              .borderRadius(10)
              .backgroundColor(item.selected ? '#FFFFFF' : this.uiState().visual.primaryColor);
          }
        }
        .width('100%');

        Text(item.supportText)
          .fontSize(13)
          .fontColor(item.selected ? '#F7F7F7' : this.uiState().visual.mutedTextColor)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis });
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start);
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 14, bottom: 14 })
    .backgroundColor(item.selected ? this.uiState().visual.primaryColor : this.uiState().visual.cardColor)
    .borderRadius(22)
    .border({ width: 1, color: item.selected ? this.uiState().visual.primaryColor : this.uiState().visual.outlineColor })
    .onClick(() => {
      this.viewModel.selectActivity(item.category);
    })
  }

  @Builder
  private primaryAction() {
    Column({ space: 10 }) {
      Button(this.uiState().primaryCtaText)
        .width('100%')
        .height(54)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF')
        .backgroundColor(this.uiState().primaryCtaEnabled ? this.uiState().visual.primaryColor : '#B9C0C7')
        .borderRadius(27)
        .enabled(this.uiState().primaryCtaEnabled)
        .onClick(() => {
          this.viewModel.handlePrimaryCta(this.decision);
        });

      if (this.viewModel.lastActionHint.length > 0) {
        Text(this.viewModel.lastActionHint)
          .fontSize(12)
          .fontColor(this.uiState().visual.mutedTextColor)
          .textAlign(TextAlign.Center);
      } else {
        Text('选择会保留给下一阶段的附近地点流程')
          .fontSize(12)
          .fontColor(this.uiState().visual.mutedTextColor)
          .textAlign(TextAlign.Center);
      }
    }
    .width('100%')
    .margin({ top: 4 })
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
