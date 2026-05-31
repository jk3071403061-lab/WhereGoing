import { ActivityCategory } from '../model/WeatherState';
import {
  HomeActivityItem,
  HomeActivityVisualEmphasis,
  HomeWeatherVisual,
  getActivityItemRenderKey
} from '../model/HomeWeatherState';

@ComponentV2
export struct ActivityMenu {
  @Require @Param items: HomeActivityItem[];
  @Require @Param visual: HomeWeatherVisual;
  @Require @Param selectedCategory: ActivityCategory | null;
  @Require @Param onSelect: (category: ActivityCategory) => void;

  build() {
    Column({ space: 12 }) {
      Row() {
        Text('今天适合这样过')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.visual.textColor);
        Blank();
        Text(`${this.items.length} 个选择`)
          .fontSize(12)
          .fontColor(this.visual.primaryColor)
          .padding({ left: 10, right: 10, top: 5, bottom: 5 })
          .borderRadius(12)
          .backgroundColor(this.visual.cardColor)
          .border({ width: 1, color: this.visual.outlineColor });
      }
      .width('100%');

      ForEach(this.items, (item: HomeActivityItem) => {
        this.activityRow(item);
      }, (item: HomeActivityItem) => getActivityItemRenderKey(item, this.selectedCategory));
    }
    .width('100%')
  }

  @Builder
  private activityRow(item: HomeActivityItem) {
    Stack({ alignContent: Alignment.TopEnd }) {
      Row({ space: 14 }) {
        Text(item.iconGlyph)
          .fontSize(23)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.isSelected(item) ? this.visual.primaryColor : (item.recommended ? this.visual.accentColor : this.visual.primaryColor))
          .width(54)
          .height(54)
          .textAlign(TextAlign.Center)
          .borderRadius(27)
          .backgroundColor(this.isSelected(item) ? '#FFFFFF' : this.visual.backgroundColor)
          .border({ width: item.recommended && !item.selected ? 1 : 0, color: this.visual.accentColor });

        Column({ space: 4 }) {
          Row({ space: 8 }) {
            Text(item.displayName)
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.isSelected(item) ? '#FFFFFF' : this.visual.textColor)
              .layoutWeight(1)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis });
            if (item.outdoorRestricted) {
              Text('谨慎')
                .fontSize(11)
                .fontColor(this.visual.primaryColor)
                .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                .borderRadius(10)
                .backgroundColor(this.isSelected(item) ? '#FFFFFF' : this.visual.backgroundColor)
                .border({ width: this.isSelected(item) ? 0 : 1, color: this.visual.primaryColor });
            }
          }
          .width('100%');

          Text(item.supportText)
            .fontSize(13)
            .fontColor(this.isSelected(item) ? '#F7F8F4' : this.visual.mutedTextColor)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis });
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start);
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 14, bottom: 14 })
      .alignItems(VerticalAlign.Center);

      if (this.isSelected(item)) {
        Text(item.selectionBadgeText ? item.selectionBadgeText : '\u5DF2\u9009')
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.visual.primaryColor)
          .padding({ left: 14, right: 14, top: 6, bottom: 6 })
          .borderRadius({ topRight: 22, bottomLeft: 18 })
          .backgroundColor('#FFFFFF');
      } else if (item.recommended) {
        Text('最推荐')
          .fontSize(13)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .padding({ left: 14, right: 14, top: 6, bottom: 6 })
          .borderRadius({ topRight: 22, bottomLeft: 18 })
          .backgroundColor(this.visual.accentColor);
      }
    }
    .width('100%')
    .backgroundColor(this.isSelected(item) ? this.visual.primaryColor : (item.recommended ? this.visual.backgroundColor : this.visual.cardColor))
    .borderRadius(22)
    .border({
      width: this.isSelected(item) ? 2 : (item.recommended ? 1.5 : 1),
      color: this.isSelected(item) ? this.visual.accentColor : (item.recommended ? this.visual.accentColor : this.visual.outlineColor)
    })
    .opacity(item.visualEmphasis === HomeActivityVisualEmphasis.MUTED && !this.isSelected(item) ? 0.58 : 1)
    .onClick(() => {
      this.onSelect(item.category);
    })
  }

  private isSelected(item: HomeActivityItem): boolean {
    return item.selected || this.selectedCategory === item.category;
  }
}
