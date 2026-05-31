import {
  HomeTimelineItem,
  HomeTimelineMode,
  HomeTimelineSegmentTone,
  HomeTimelineState,
  HomeWeatherVisual
} from '../model/HomeWeatherState';

@ComponentV2
export struct WeatherTimeline {
  @Require @Param timeline: HomeTimelineState;
  @Require @Param visual: HomeWeatherVisual;

  build() {
    Column({ space: 10 }) {
      Row() {
        Text(this.timeline.title)
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.visual.textColor);
        Blank();
        if (this.timeline.helperText.length > 0) {
          Text(this.timeline.helperText)
            .fontSize(11)
            .fontColor(this.visual.primaryColor)
            .padding({ left: 8, right: 8, top: 4, bottom: 4 })
            .borderRadius(10)
            .backgroundColor(this.visual.backgroundColor)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis });
        }
      }
      .width('100%');

      if (this.timeline.mode === HomeTimelineMode.SAFETY_RESTRICTION) {
        this.safetyTimeline();
      } else {
        this.trendTimeline();
      }
    }
    .width('100%')
  }

  private itemAt(index: number): HomeTimelineItem {
    return this.timeline.items[index];
  }

  @Builder
  private trendTimeline() {
    Column({ space: 8 }) {
      Row({ space: 0 }) {
        this.timePoint(this.itemAt(0));
        this.timePoint(this.itemAt(1));
        this.timePoint(this.itemAt(2));
      }
      .width('100%');

      Row({ space: 0 }) {
        this.timelineNode(this.itemAt(0));
        this.timelineSegment(this.itemAt(1));
        this.timelineNode(this.itemAt(1));
        this.timelineSegment(this.itemAt(2));
        this.timelineNode(this.itemAt(2));
      }
      .width('100%')
      .height(34)
      .alignItems(VerticalAlign.Center);

      Row({ space: 8 }) {
        this.timelineDetail(this.itemAt(0));
        this.timelineDetail(this.itemAt(1));
        this.timelineDetail(this.itemAt(2));
      }
      .width('100%');
    }
    .width('100%')
    .padding({ left: 2, right: 2, top: 2, bottom: 2 });
  }

  @Builder
  private safetyTimeline() {
    Row({ space: 10 }) {
      Blank()
        .width(4)
        .height(68)
        .borderRadius(2)
        .backgroundColor(this.visual.primaryColor);

      Column({ space: 6 }) {
        Text(this.itemAt(0).detail)
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.visual.textColor)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis });
        Text(this.itemAt(1).detail)
          .fontSize(12)
          .fontColor(this.visual.mutedTextColor)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis });
        Text(this.itemAt(2).detail)
          .fontSize(12)
          .fontColor(this.visual.primaryColor)
          .fontWeight(FontWeight.Medium)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis });
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start);
    }
    .width('100%')
    .padding({ left: 12, right: 12, top: 12, bottom: 12 })
    .borderRadius(18)
    .backgroundColor(this.visual.backgroundColor)
    .border({ width: 1, color: this.visual.outlineColor });
  }

  @Builder
  private timePoint(item: HomeTimelineItem) {
    Column({ space: 4 }) {
      if (item.isRecommendedDeparture) {
        Text('推荐')
          .fontSize(11)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .padding({ left: 9, right: 9, top: 4, bottom: 4 })
          .borderRadius(12)
          .backgroundColor(this.visual.primaryColor);
      } else {
        Blank()
          .height(24);
      }

      Text(item.label)
        .fontSize(12)
        .fontWeight(item.highlighted ? FontWeight.Bold : FontWeight.Medium)
        .fontColor(item.highlighted ? this.visual.textColor : this.visual.mutedTextColor)
        .textAlign(TextAlign.Center)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis });
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Center);
  }

  @Builder
  private timelineNode(item: HomeTimelineItem) {
    Stack({ alignContent: Alignment.Center }) {
      Circle()
        .width(item.highlighted ? 28 : 18)
        .height(item.highlighted ? 28 : 18)
        .fill(item.highlighted ? this.visual.backgroundColor : this.visual.cardColor);
      Circle()
        .width(item.highlighted ? 15 : 8)
        .height(item.highlighted ? 15 : 8)
        .fill(item.highlighted ? this.toneColor(item.segmentTone) : this.visual.outlineColor);
    }
    .width(32)
    .height(34)
  }

  @Builder
  private timelineSegment(item: HomeTimelineItem) {
    Blank()
      .height(item.isRecommendedDeparture ? 4 : 3)
      .layoutWeight(1)
      .backgroundColor(this.toneColor(item.segmentTone))
      .opacity(item.highlighted || item.isRecommendedDeparture ? 0.62 : 0.34)
  }

  @Builder
  private timelineDetail(item: HomeTimelineItem) {
    Column({ space: 3 }) {
      Text(item.conditionText)
        .fontSize(12)
        .fontWeight(item.highlighted ? FontWeight.Bold : FontWeight.Medium)
        .fontColor(item.highlighted ? this.visual.primaryColor : this.visual.mutedTextColor)
        .textAlign(TextAlign.Center)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis });
      Text(item.detail)
        .fontSize(11)
        .fontColor(item.highlighted ? this.visual.textColor : this.visual.mutedTextColor)
        .lineHeight(15)
        .textAlign(TextAlign.Center)
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis });
      if (item.temperatureText.length > 0) {
        Text(item.temperatureText)
          .fontSize(11)
          .fontColor(this.visual.mutedTextColor)
          .textAlign(TextAlign.Center)
          .maxLines(1);
      }
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Center);
  }

  private toneColor(tone: HomeTimelineSegmentTone): string {
    switch (tone) {
      case HomeTimelineSegmentTone.OPEN:
        return this.visual.accentColor;
      case HomeTimelineSegmentTone.RESTRICTED:
        return this.visual.primaryColor;
      case HomeTimelineSegmentTone.CAUTION:
        return this.visual.primaryColor;
      case HomeTimelineSegmentTone.NEUTRAL:
      default:
        return this.visual.outlineColor;
    }
  }
}
