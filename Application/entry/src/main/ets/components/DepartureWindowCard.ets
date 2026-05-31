import { HomeWeatherUiState } from '../model/HomeWeatherState';
import { WeatherTimeline } from './WeatherTimeline';

@ComponentV2
export struct DepartureWindowCard {
  @Require @Param uiState: HomeWeatherUiState;

  build() {
    Column({ space: 16 }) {
      Row({ space: 10 }) {
        Column({ space: 8 }) {
          Row({ space: 8 }) {
            Text(this.uiState.precisionLabel)
              .fontSize(12)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.uiState.visual.primaryColor)
              .padding({ left: 12, right: 12, top: 6, bottom: 6 })
              .borderRadius(14)
              .backgroundColor(this.uiState.visual.backgroundColor);

            if (this.uiState.alertText.length > 0) {
              Text(this.uiState.alertText)
                .fontSize(12)
                .fontColor('#FFFFFF')
                .padding({ left: 10, right: 10, top: 6, bottom: 6 })
                .borderRadius(14)
                .backgroundColor(this.uiState.visual.primaryColor)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .layoutWeight(1);
            }
          }
          .width('100%');

          Text(this.uiState.visual.statusLabel)
            .fontSize(13)
            .fontColor(this.uiState.visual.mutedTextColor);
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start);

        Image(this.decorationResource())
          .width(122)
          .height(122)
          .objectFit(ImageFit.Contain)
          .opacity(this.uiState.visual.decorationOpacity)
          .focusable(false)
          .enabled(false)
          .margin({ top: -8, right: -6 });
      }
      .width('100%')
      .alignItems(VerticalAlign.Top);

      Text(this.uiState.windowTitle)
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.uiState.visual.textColor)
        .lineHeight(36)
        .maxLines(3)
        .textOverflow({ overflow: TextOverflow.Ellipsis });

      Text(this.uiState.windowEvidence)
        .fontSize(15)
        .fontColor(this.uiState.visual.mutedTextColor)
        .lineHeight(22)
        .maxLines(3)
        .textOverflow({ overflow: TextOverflow.Ellipsis });

      WeatherTimeline({
        timeline: this.uiState.timeline,
        visual: this.uiState.visual
      })
    }
    .width('100%')
    .padding({ left: 22, right: 22, top: 18, bottom: 22 })
    .backgroundColor(this.uiState.visual.cardColor)
    .borderRadius(26)
    .border({ width: 1, color: this.uiState.visual.outlineColor })
  }

  private decorationResource(): Resource {
    switch (this.uiState.visual.decorationResourceName) {
      case 'weather_sunny_soft_sun':
        return $r('app.media.weather_sunny_soft_sun');
      case 'weather_cloudy_soft_clouds':
        return $r('app.media.weather_cloudy_soft_clouds');
      case 'weather_fog_soft_mist':
        return $r('app.media.weather_fog_soft_mist');
      case 'weather_haze_soft_air':
        return $r('app.media.weather_haze_soft_air');
      case 'weather_alert_soft_warning':
        return $r('app.media.weather_alert_soft_warning');
      case 'weather_dust_soft_sand':
        return $r('app.media.weather_dust_soft_sand');
      case 'weather_snow_ice_soft':
        return $r('app.media.weather_snow_ice_soft');
      case 'weather_windy_temp_soft':
        return $r('app.media.weather_windy_temp_soft');
      case 'weather_rainy_soft_cloud':
      default:
        return $r('app.media.weather_rainy_soft_cloud');
    }
  }
}
