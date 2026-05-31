import { HomeWeatherUiState } from '../model/HomeWeatherState';
import { WeatherTimeline } from './WeatherTimeline';

@ComponentV2
export struct DepartureWindowCard {
  @Require @Param uiState: HomeWeatherUiState;

  build() {
    Stack({ alignContent: Alignment.TopEnd }) {
      Image(this.decorationResource())
        .width(136)
        .height(136)
        .objectFit(ImageFit.Contain)
        .opacity(this.decorationOpacity())
        .focusable(false)
        .enabled(false)
        .margin({ top: 6, right: -18 });

      Column({ space: 14 }) {
        Column({ space: 10 }) {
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

          Text(this.uiState.windowTitle)
            .fontSize(27)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.uiState.visual.textColor)
            .lineHeight(34)
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .padding({ right: 78 });

          Text(this.uiState.windowEvidence)
            .fontSize(14)
            .fontColor(this.uiState.visual.mutedTextColor)
            .lineHeight(20)
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .padding({ right: 56 });
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start);

        WeatherTimeline({
          timeline: this.uiState.timeline,
          visual: this.uiState.visual
        })
      }
      .width('100%')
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

  private decorationOpacity(): number {
    const opacity: number = this.uiState.visual.decorationOpacity + 0.1;
    return opacity > 0.52 ? 0.52 : opacity;
  }
}
