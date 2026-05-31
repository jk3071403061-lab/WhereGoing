import { HomeWeatherUiState } from '../model/HomeWeatherState';

@ComponentV2
export struct BottomActionBar {
  @Require @Param uiState: HomeWeatherUiState;
  @Require @Param lastActionHint: string;
  @Require @Param onPrimaryClick: () => void;

  build() {
    Column({ space: 8 }) {
      Button(this.uiState.primaryCtaText)
        .width('100%')
        .height(54)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF')
        .backgroundColor(this.uiState.primaryCtaEnabled ? this.uiState.visual.primaryColor : '#B9C0C7')
        .borderRadius(27)
        .enabled(this.uiState.primaryCtaEnabled)
        .onClick(() => {
          this.onPrimaryClick();
        });

      if (this.lastActionHint.length > 0) {
        Text(this.lastActionHint)
          .fontSize(12)
          .fontColor(this.uiState.visual.mutedTextColor)
          .textAlign(TextAlign.Center);
      }
    }
    .width('100%')
    .margin({ top: 4 })
  }
}
