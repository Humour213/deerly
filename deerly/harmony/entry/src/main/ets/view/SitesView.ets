import { C_CARD, C_RED_INK, C_TXT2, C_TXT3, SiteStat, fmtHM, fmtWhen, siteStats } from '../common/Data';

@Component
export struct SitesView {
  @StorageLink('rev') rev: number = 0;

  private list(): SiteStat[] {
    const r: number = this.rev;
    return r < 0 ? [] : siteStats();
  }

  build() {
    Scroll() {
      Column() {
        Column() {
          Text('DESTINATIONS')
            .fontSize(11)
            .fontWeight(FontWeight.Bold)
            .fontColor(C_RED_INK)
            .letterSpacing(1.1)
          Text('起飞网址')
            .fontSize(33)
            .fontWeight(FontWeight.Bolder)
            .fontColor('#FFFFFF')
            .margin({ top: 5 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .margin({ bottom: 18 })

        if (this.list().length === 0) {
          Column() {
            SymbolGlyph($r('sys.symbol.compass'))
              .fontSize(38)
              .fontColor([C_TXT3])
            Text('还没有起飞网址')
              .fontSize(16)
              .fontColor('#FFFFFF')
              .margin({ top: 14 })
            Text('记录时添加，会自动出现在这里')
              .fontSize(12.5)
              .fontColor(C_TXT2)
              .margin({ top: 4 })
          }
          .width('100%')
          .padding({ top: 70, bottom: 70 })
        } else {
          Column({ space: 8 }) {
            ForEach(this.list(), (item: SiteStat, index: number) => {
              Row({ space: 12 }) {
                Text(String(index + 1))
                  .fontSize(11)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(C_RED_INK)
                  .width(28)
                  .height(28)
                  .borderRadius(14)
                  .backgroundColor('rgba(250,45,72,0.16)')
                  .textAlign(TextAlign.Center)
                Column() {
                  Text(item.site)
                    .fontSize(14)
                    .fontColor('#FFFFFF')
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                  Text(item.count + ' 次 · 最近 ' + fmtWhen(item.last) + ' ' + fmtHM(item.last))
                    .fontSize(11.5)
                    .fontColor(C_TXT2)
                    .margin({ top: 2 })
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
              }
              .width('100%')
              .padding(13)
              .borderRadius(18)
              .backgroundColor(C_CARD)
              .border({ width: 1, color: 'rgba(255,255,255,0.05)' })
            }, (item: SiteStat) => item.site)
          }
          .width('100%')
        }
      }
      .width('100%')
      .padding({ left: 18, right: 18, top: 18, bottom: 30 })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('100%')
    .align(Alignment.Top)
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
  }
}
