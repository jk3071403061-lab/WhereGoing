import { StageFourSelectionContract } from '../../model/HomeWeatherState';
import {
  NearbyPlace,
  PlaceLatLng,
  PlaceRouteStatus,
  PlaceSearchLoadState,
  RouteLoadState
} from '../../model/PlaceState';
import { PlacesViewModel } from '../../viewmodel/PlacesViewModel';
import { RouteMapPreview } from './RouteMapPreview';

@ComponentV2
export struct NearbyPlacesView {
  @Require @Param viewModel: PlacesViewModel;
  @Require @Param onBack: () => void;

  build() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          direction: GradientDirection.Bottom,
          colors: [
            ['#E9F2EE', 0.0],
            ['#FFFDF8', 0.72],
            ['#FFFFFF', 1.0]
          ]
        });

      Scroll() {
        Column({ space: 16 }) {
          this.header();
          this.contextCard();
          this.content();
        }
        .width('100%')
        .padding({ left: 22, right: 22, top: 38, bottom: 30 })
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#FFFDF8')
  }

  @Builder
  private header() {
    Row({ space: 12 }) {
      Button('‹')
        .width(42)
        .height(42)
        .fontSize(26)
        .fontColor('#2F5F56')
        .backgroundColor('#FFFFFF')
        .borderRadius(21)
        .border({ width: 1, color: '#C9D8D1' })
        .onClick(() => {
          this.onBack();
        });

      Column({ space: 3 }) {
        Text(this.activityTitle())
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#17231F')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis });
        Text(this.cityLine())
          .fontSize(13)
          .fontColor('#64736D');
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start);
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  private contextCard() {
    Column({ space: 10 }) {
      Text(this.weatherHeadline())
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#17231F')
        .lineHeight(24);
      if (this.restrictOutdoor()) {
        Text('当前天气下优先选择近处和室内地点。')
          .fontSize(13)
          .fontColor('#8A5F2A')
          .padding({ left: 10, right: 10, top: 6, bottom: 6 })
          .borderRadius(12)
          .backgroundColor('#FFF3D8');
      }
      Text(`范围：${this.viewModel.radiusMeters} m${this.viewModel.isExpandedRadius ? '，已扩大搜索' : ''}`)
        .fontSize(12)
        .fontColor('#64736D');
    }
    .width('100%')
    .padding(16)
    .borderRadius(20)
    .backgroundColor('#FFFFFF')
    .border({ width: 1, color: '#D8E2DD' })
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  private content() {
    if (this.viewModel.loadState === PlaceSearchLoadState.LOADING) {
      this.loadingState();
    } else if (this.viewModel.loadState === PlaceSearchLoadState.SUCCESS) {
      this.successState();
    } else if (this.viewModel.loadState === PlaceSearchLoadState.EMPTY) {
      this.emptyState();
    } else if (this.viewModel.loadState === PlaceSearchLoadState.LOCATION_UNAVAILABLE) {
      this.errorState('需要当前位置才能找附近地点', '返回首页重新定位后再试。', true);
    } else if (this.viewModel.loadState === PlaceSearchLoadState.SERVICE_UNAVAILABLE) {
      this.errorState('地点服务暂不可用', this.errorMessage(), false);
    } else if (this.viewModel.loadState === PlaceSearchLoadState.ERROR) {
      this.errorState('地点查询失败', this.errorMessage(), false);
    } else {
      this.loadingState();
    }
  }

  @Builder
  private loadingState() {
    Column({ space: 14 }) {
      LoadingProgress()
        .width(38)
        .height(38)
        .color('#2F6B5E');
      Text('正在查找附近地点和步行路线…')
        .fontSize(15)
        .fontColor('#64736D')
        .textAlign(TextAlign.Center);
    }
    .width('100%')
    .height(260)
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  private successState() {
    Column({ space: 16 }) {
      Row() {
        Text('附近可去')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#17231F');
        Blank();
        Text(`${this.viewModel.places.length} 个结果`)
          .fontSize(12)
          .fontColor('#2F6B5E')
          .padding({ left: 10, right: 10, top: 5, bottom: 5 })
          .borderRadius(12)
          .backgroundColor('#FFFFFF')
          .border({ width: 1, color: '#C9D8D1' });
      }
      .width('100%');

      if (this.viewModel.routeNotice.length > 0) {
        Text(this.viewModel.routeNotice)
          .fontSize(13)
          .fontColor('#6A6259')
          .padding({ left: 12, right: 12, top: 8, bottom: 8 })
          .borderRadius(14)
          .backgroundColor('#F7F1E7');
      }

      ForEach(this.viewModel.places, (place: NearbyPlace) => {
        this.placeCard(place);
      }, (place: NearbyPlace) => `${place.siteId}:${place.routeStatus}:${this.viewModel.selectedPlaceId}`);

      this.routePreview();
    }
    .width('100%')
  }

  @Builder
  private placeCard(place: NearbyPlace) {
    Column({ space: 10 }) {
      Row({ space: 10 }) {
        Column({ space: 4 }) {
          Text(place.name)
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.isSelected(place) ? '#FFFFFF' : '#17231F')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis });
          Text(place.address)
            .fontSize(13)
            .fontColor(this.isSelected(place) ? '#EDF7F2' : '#64736D')
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis });
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start);

        Text(place.categoryLabel)
          .fontSize(12)
          .fontColor('#2F6B5E')
          .padding({ left: 9, right: 9, top: 5, bottom: 5 })
          .borderRadius(12)
          .backgroundColor(this.isSelected(place) ? '#FFFFFF' : '#EAF3EF');
      }
      .width('100%');

      Row({ space: 8 }) {
        this.routeMetric(place);
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .borderRadius(20)
    .backgroundColor(this.isSelected(place) ? '#2F6B5E' : '#FFFFFF')
    .border({
      width: this.isSelected(place) ? 2 : 1,
      color: this.isSelected(place) ? '#E6C45A' : '#D8E2DD'
    })
    .onClick(() => {
      this.viewModel.selectPlace(place.siteId);
    })
  }

  @Builder
  private routeMetric(place: NearbyPlace) {
    if (place.routeStatus === PlaceRouteStatus.AVAILABLE && place.route !== null) {
      Text(place.route.durationText)
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.viewModel.selectedPlaceId === place.siteId ? '#FFFFFF' : '#2F6B5E');
      Text(place.route.distanceText)
        .fontSize(14)
        .fontColor(this.viewModel.selectedPlaceId === place.siteId ? '#EDF7F2' : '#64736D');
    } else if (place.routeStatus === PlaceRouteStatus.LOADING) {
      Text('正在计算步行路线…')
        .fontSize(14)
        .fontColor(this.viewModel.selectedPlaceId === place.siteId ? '#EDF7F2' : '#64736D');
    } else {
      Text(place.routeFallbackText.length > 0 ? place.routeFallbackText : place.straightDistanceText)
        .fontSize(14)
        .fontColor(this.viewModel.selectedPlaceId === place.siteId ? '#EDF7F2' : '#64736D');
    }
  }

  @Builder
  private routePreview() {
    if (this.selectedPlaceHasPolyline()) {
      Column({ space: 10 }) {
        Text('路线预览')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#17231F');
        RouteMapPreview({
          polyline: this.selectedRoutePolyline(),
          fallbackCenter: this.selectedRouteCenter()
        });
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
    } else if (this.viewModel.routeState === RouteLoadState.UNAVAILABLE ||
      this.viewModel.routeState === RouteLoadState.PARTIAL) {
      Text('当前选中地点暂无可展示路线折线。')
        .fontSize(13)
        .fontColor('#64736D')
        .width('100%')
        .textAlign(TextAlign.Center)
        .padding({ top: 8, bottom: 8 });
    }
  }

  @Builder
  private emptyState() {
    Column({ space: 14 }) {
      Text(`附近暂时没找到合适的${this.categoryName()}`)
        .fontSize(19)
        .fontWeight(FontWeight.Bold)
        .fontColor('#17231F')
        .textAlign(TextAlign.Center);
      Text('可以换一个活动，或把范围扩大到 5000 m 再试。')
        .fontSize(14)
        .fontColor('#64736D')
        .textAlign(TextAlign.Center)
        .lineHeight(21);
      Row({ space: 12 }) {
        Button('换一个活动')
          .layoutWeight(1)
          .height(48)
          .fontSize(16)
          .fontColor('#2F6B5E')
          .backgroundColor('#EAF3EF')
          .borderRadius(24)
          .onClick(() => {
            this.onBack();
          });
        Button('扩大范围')
          .layoutWeight(1)
          .height(48)
          .fontSize(16)
          .fontColor('#FFFFFF')
          .backgroundColor('#2F6B5E')
          .borderRadius(24)
          .enabled(!this.viewModel.isExpandedRadius)
          .onClick(() => {
            this.viewModel.expandRadiusAndRetry();
          });
      }
      .width('100%')
    }
    .width('100%')
    .padding({ top: 60 })
  }

  @Builder
  private errorState(title: string, description: string, backOnly: boolean) {
    Column({ space: 14 }) {
      Text(title)
        .fontSize(19)
        .fontWeight(FontWeight.Bold)
        .fontColor('#17231F')
        .textAlign(TextAlign.Center);
      Text(description)
        .fontSize(14)
        .fontColor('#64736D')
        .textAlign(TextAlign.Center)
        .lineHeight(21);
      Row({ space: 12 }) {
        Button('返回首页')
          .layoutWeight(1)
          .height(48)
          .fontSize(16)
          .fontColor('#2F6B5E')
          .backgroundColor('#EAF3EF')
          .borderRadius(24)
          .onClick(() => {
            this.onBack();
          });
        if (!backOnly) {
          Button('重试')
            .layoutWeight(1)
            .height(48)
            .fontSize(16)
            .fontColor('#FFFFFF')
            .backgroundColor('#2F6B5E')
            .borderRadius(24)
            .onClick(() => {
              this.viewModel.retry();
            });
        }
      }
      .width('100%')
    }
    .width('100%')
    .padding({ top: 60 })
  }

  private selectedPlace(): NearbyPlace | null {
    for (let i = 0; i < this.viewModel.places.length; i++) {
      if (this.viewModel.places[i].siteId === this.viewModel.selectedPlaceId) {
        return this.viewModel.places[i];
      }
    }
    return null;
  }

  private isSelected(place: NearbyPlace): boolean {
    return this.viewModel.selectedPlaceId === place.siteId;
  }

  private selectedPlaceHasPolyline(): boolean {
    const place: NearbyPlace | null = this.selectedPlace();
    return place !== null && place.route !== null && place.route.hasPolyline;
  }

  private selectedRoutePolyline(): PlaceLatLng[] {
    const place: NearbyPlace | null = this.selectedPlace();
    if (place !== null && place.route !== null) {
      return place.route.polyline;
    }
    return [];
  }

  private selectedRouteCenter(): PlaceLatLng | null {
    const place: NearbyPlace | null = this.selectedPlace();
    return place === null ? null : place.location;
  }

  private activityTitle(): string {
    const selection: StageFourSelectionContract | null = this.viewModel.selection;
    return selection === null ? '附近地点' : selection.activityDisplayName;
  }

  private categoryName(): string {
    const selection: StageFourSelectionContract | null = this.viewModel.selection;
    if (selection === null) {
      return '地点';
    }
    return selection.ctaText.replace('查看附近', '');
  }

  private cityLine(): string {
    const selection: StageFourSelectionContract | null = this.viewModel.selection;
    if (selection !== null && selection.cityName !== null && selection.cityName.length > 0) {
      return `${selection.cityName}附近`;
    }
    return '当前位置附近';
  }

  private weatherHeadline(): string {
    const selection: StageFourSelectionContract | null = this.viewModel.selection;
    return selection === null ? '根据当前天气选择附近地点' : selection.weatherHeadline;
  }

  private restrictOutdoor(): boolean {
    const selection: StageFourSelectionContract | null = this.viewModel.selection;
    return selection !== null && selection.restrictOutdoor;
  }

  private errorMessage(): string {
    return this.viewModel.error === null ? '请稍后重试。' : this.viewModel.error.message;
  }
}
