import { common } from '@kit.AbilityKit';
import { LocationViewModel } from '../viewmodel/LocationViewModel';
import { WeatherViewModel } from '../viewmodel/WeatherViewModel';
import { HomeWeatherViewModel } from '../viewmodel/HomeWeatherViewModel';
import { PageState } from '../model/LocationState';
import { WeatherLoadState } from '../model/WeatherState';
import { HomeWeatherView } from '../components/HomeWeatherView';

@Entry
@ComponentV2
struct Index {
  @Local locationVM: LocationViewModel = new LocationViewModel();
  @Local weatherVM: WeatherViewModel = new WeatherViewModel();
  @Local homeWeatherVM: HomeWeatherViewModel = new HomeWeatherViewModel();

  aboutToAppear(): void {
    const ctx: common.UIAbilityContext = this.getUIContext().getHostContext() as common.UIAbilityContext;
    this.locationVM.setContext(ctx);
    this.locationVM.onLocationReady = (loc) => {
      this.weatherVM.loadWeather(loc);
    };
  }

  build() {
    Stack() {
      if (this.locationVM.pageState === PageState.READY &&
          this.weatherVM.loadState === WeatherLoadState.SUCCESS &&
          this.weatherVM.decision) {
        HomeWeatherView({
          decision: this.weatherVM.decision!,
          viewModel: this.homeWeatherVM
        })
      } else {
        this.legacyShell();
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFF8F6F1')
  }

  @Builder
  legacyShell() {
    Column() {
      this.titleArea();
      this.contentArea();
      this.actionArea();
    }
    .width('100%')
    .height('100%')
    .padding({ left: 24, right: 24, top: 48, bottom: 36 })
    .justifyContent(FlexAlign.SpaceBetween)
  }

  @Builder
  titleArea() {
    Column() {
      Text('等会儿去哪')
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .fontColor('#2D2D2D')
        .textAlign(TextAlign.Center)
    }
    .width('100%')
    .margin({ top: 60 })
  }

  @Builder
  contentArea() {
    Column() {
      if (this.locationVM.pageState === PageState.READY) {
        this.weatherContent();
      } else if (this.locationVM.pageState === PageState.GUIDE) {
        this.guideContent();
      } else if (this.locationVM.pageState === PageState.REQUESTING_PERMISSION) {
        this.loadingContent('正在申请位置权限…');
      } else if (this.locationVM.pageState === PageState.LOCATING) {
        this.loadingContent('正在获取当前位置…');
      } else if (this.locationVM.pageState === PageState.PERMISSION_DENIED) {
        this.errorContent('需要位置权限', '需要位置权限，才能提供附近天气和去处建议。');
      } else if (this.locationVM.pageState === PageState.LOCATION_UNAVAILABLE) {
        this.errorContent('位置服务不可用', '当前无法获取位置，请检查位置服务或稍后重试。');
      } else if (this.locationVM.pageState === PageState.LOCATION_ERROR) {
        this.errorContent('定位失败', '当前无法获取位置，请检查位置服务或稍后重试。');
      }
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  actionArea() {
    Column() {
      if (this.locationVM.pageState === PageState.GUIDE) {
        Button('允许使用位置')
          .width('100%').height(50).fontSize(17)
          .fontColor(Color.White).backgroundColor('#3D6B63').borderRadius(12)
          .onClick(() => { this.locationVM.requestPermission(); });
      } else if (this.locationVM.pageState === PageState.PERMISSION_DENIED) {
        Button('重新授权')
          .width('100%').height(50).fontSize(17)
          .fontColor(Color.White).backgroundColor('#3D6B63').borderRadius(12)
          .onClick(() => { this.locationVM.retry(); });
      } else if (this.locationVM.pageState === PageState.LOCATION_UNAVAILABLE ||
                 this.locationVM.pageState === PageState.LOCATION_ERROR) {
        Button('重试')
          .width('100%').height(50).fontSize(17)
          .fontColor(Color.White).backgroundColor('#3D6B63').borderRadius(12)
          .onClick(() => { this.locationVM.retry(); });
      } else if (this.locationVM.pageState === PageState.READY) {
        if (this.weatherVM.loadState === WeatherLoadState.ERROR ||
            this.weatherVM.loadState === WeatherLoadState.CAPABILITY_BLOCKED) {
          Button('重试天气')
            .width('100%').height(50).fontSize(17)
            .fontColor(Color.White).backgroundColor('#3D6B63').borderRadius(12)
            .onClick(() => { this.weatherVM.retry(); });
        } else if (this.weatherVM.loadState === WeatherLoadState.SUCCESS) {
          Button('重新定位')
            .width('100%').height(50).fontSize(17)
            .fontColor('#3D6B63').backgroundColor('#E8EDEB').borderRadius(12)
            .border({ width: 1, color: '#3D6B63' })
            .onClick(() => { this.locationVM.relocate(); });
        }
      }
    }
    .width('100%')
  }

  @Builder
  guideContent() {
    Column({ space: 16 }) {
      Text('获取当前位置')
        .fontSize(20).fontWeight(FontWeight.Medium).fontColor('#2D2D2D').textAlign(TextAlign.Center);
      Text('用于判断附近未来 1-2 小时天气，\n并在后续推荐附近去处。')
        .fontSize(15).fontColor('#6B6B6B').textAlign(TextAlign.Center).lineHeight(24);
      Row({ space: 8 }) {
        Text('⊙').fontSize(14).fontColor('#999999');
        Text('仅在使用时获取一次大致位置，不会后台持续定位')
          .fontSize(13).fontColor('#999999').flexShrink(1);
      }
      .margin({ top: 12 });
    }
    .width('100%')
  }

  @Builder
  loadingContent(text: string) {
    Column({ space: 24 }) {
      LoadingProgress().width(40).height(40).color('#3D6B63');
      Text(text).fontSize(15).fontColor('#6B6B6B').textAlign(TextAlign.Center);
    }
    .width('100%')
  }

  @Builder
  errorContent(title: string, description: string) {
    Column({ space: 16 }) {
      Text('!').fontSize(40).fontColor('#C99060');
      Text(title).fontSize(20).fontWeight(FontWeight.Medium).fontColor('#2D2D2D').textAlign(TextAlign.Center);
      Text(description).fontSize(15).fontColor('#6B6B6B').textAlign(TextAlign.Center).lineHeight(24);
    }
    .width('100%')
  }

  // ===== 天气相关 Builder =====

  @Builder
  weatherContent() {
    if (this.weatherVM.loadState === WeatherLoadState.LOADING ||
        this.weatherVM.loadState === WeatherLoadState.IDLE) {
      this.weatherLoadingContent();
    } else if (this.weatherVM.loadState === WeatherLoadState.ERROR && this.weatherVM.error) {
      this.weatherErrorContent();
    } else if (this.weatherVM.loadState === WeatherLoadState.CAPABILITY_BLOCKED) {
      this.weatherBlockedContent();
    }
  }

  @Builder
  weatherLoadingContent() {
    Column({ space: 24 }) {
      LoadingProgress().width(40).height(40).color('#3D6B63');
      Text('正在判断未来 1-2 小时\n适合的去处…')
        .fontSize(15).fontColor('#6B6B6B').textAlign(TextAlign.Center).lineHeight(24);
    }
    .width('100%')
  }

  @Builder
  weatherErrorContent() {
    Column({ space: 16 }) {
      Text('!').fontSize(40).fontColor('#C99060');
      Text('天气服务暂不可用')
        .fontSize(20).fontWeight(FontWeight.Medium).fontColor('#2D2D2D').textAlign(TextAlign.Center);
      Text(this.weatherVM.error!.message || '当前无法获取天气数据，请稍后重试。')
        .fontSize(15).fontColor('#6B6B6B').textAlign(TextAlign.Center).lineHeight(24);
      if (this.locationVM.location) {
        Text(`位置已获取 (${this.locationVM.location.latitude.toFixed(4)}, ${this.locationVM.location.longitude.toFixed(4)})`)
          .fontSize(12).fontColor('#B0B0B0').textAlign(TextAlign.Center);
      }
    }
    .width('100%')
  }

  @Builder
  weatherBlockedContent() {
    Column({ space: 16 }) {
      Text('!').fontSize(40).fontColor('#C99060');
      Text('天气数据暂不可用')
        .fontSize(20).fontWeight(FontWeight.Medium).fontColor('#2D2D2D').textAlign(TextAlign.Center);
      Text('请稍后重试，或检查网络连接。')
        .fontSize(15).fontColor('#6B6B6B').textAlign(TextAlign.Center).lineHeight(24);
    }
    .width('100%')
  }
}
