import {
  HomeTimelineItem,
  HomeTimelineState,
  HomeWeatherVisual
} from '../model/HomeWeatherState';

@ComponentV2
export struct WeatherTimeline {
  @Require @Param timeline: HomeTimelineState;
  @Require @Param visual: HomeWeatherVisual;

  build() {
    Column({ space: 12 }) {
      Row() {
        Text(this.timeline.title)
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.visual.textColor);
        Blank();
        Text(this.timeline.helperText)
          .fontSize(11)
          .fontColor(this.visual.mutedTextColor)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis });
      }
      .width('100%');

      Column({ space: 6 }) {
        Row() {
          this.timelineLabel(this.itemAt(0));
          this.timelineLabel(this.itemAt(1));
          this.timelineLabel(this.itemAt(2));
        }
        .width('100%');

        Row({ space: 0 }) {
          this.timelineNode(this.itemAt(0));
          this.timelineSegment(this.segmentActive(0, 1));
          this.timelineNode(this.itemAt(1));
          this.timelineSegment(this.segmentActive(1, 2));
          this.timelineNode(this.itemAt(2));
        }
        .width('100%')
        .height(30)
        .alignItems(VerticalAlign.Center);

        Row({ space: 8 }) {
          this.timelineDetail(this.itemAt(0));
          this.timelineDetail(this.itemAt(1));
          this.timelineDetail(this.itemAt(2));
        }
        .width('100%');
      }
      .width('100%')
      .padding({ left: 2, right: 2, top: 4, bottom: 4 });
    }
    .width('100%')
  }

  private itemAt(index: number): HomeTimelineItem {
    return this.timeline.items[index];
  }

  private segmentActive(start: number, end: number): boolean {
    return this.itemAt(start).highlighted || this.itemAt(end).highlighted;
  }

  @Builder
  private timelineLabel(item: HomeTimelineItem) {
    Text(item.label)
      .fontSize(12)
      .fontWeight(item.highlighted ? FontWeight.Bold : FontWeight.Medium)
      .fontColor(item.highlighted ? this.visual.primaryColor : this.visual.mutedTextColor)
      .textAlign(TextAlign.Center)
      .maxLines(1)
      .textOverflow({ overflow: TextOverflow.Ellipsis })
      .layoutWeight(1);
  }

  @Builder
  private timelineNode(item: HomeTimelineItem) {
    Stack({ alignContent: Alignment.Center }) {
      Circle()
        .width(item.highlighted ? 24 : 18)
        .height(item.highlighted ? 24 : 18)
        .fill(item.highlighted ? this.visual.backgroundColor : this.visual.cardColor);
      Circle()
        .width(item.highlighted ? 13 : 8)
        .height(item.highlighted ? 13 : 8)
        .fill(item.highlighted ? this.visual.primaryColor : this.visual.outlineColor);
    }
    .width(28)
    .height(30)
  }

  @Builder
  private timelineSegment(active: boolean) {
    Blank()
      .height(3)
      .layoutWeight(1)
      .backgroundColor(active ? this.visual.primaryColor : this.visual.outlineColor)
      .opacity(active ? 0.55 : 0.42)
  }

  @Builder
  private timelineDetail(item: HomeTimelineItem) {
    Text(item.detail)
      .fontSize(11)
      .fontColor(item.highlighted ? this.visual.textColor : this.visual.mutedTextColor)
      .fontWeight(item.highlighted ? FontWeight.Medium : FontWeight.Regular)
      .lineHeight(16)
      .textAlign(TextAlign.Center)
      .maxLines(2)
      .textOverflow({ overflow: TextOverflow.Ellipsis })
      .layoutWeight(1);
  }
}
