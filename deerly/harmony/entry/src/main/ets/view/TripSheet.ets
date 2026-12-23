import {siteLabel, tripDurationText, cTxt, cSheet, cOverlay} from '../common/Data';
import { AmberBtn, GhostBtn, SheetHead } from './Bits';

@Component
export struct TripSheet {
  @StorageLink('rev') rev: number = 0;
  site: string = '';
  ms: number = 0;
  onYes: () => void = () => {};
  onNo: () => void = () => {};

  private subText(): string {
    return '刚从 ' + siteLabel(this.site) + ' 回来 · 待了 ' + tripDurationText(this.ms);
  }

  build() {
    Column() {
      Row() {
        Column()
          .width(40)
          .height(5)
          .borderRadius(999)
          .backgroundColor(cOverlay(0.24, this.rev))
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .margin({ bottom: 12 })

      SheetHead({ kicker: 'WELCOME BACK' })
      Text('鹿了没？')
        .fontSize(23)
        .fontWeight(FontWeight.Bolder)
        .fontColor(cTxt(this.rev))
        .width('100%')
        .margin({ top: 4 })
      Text(this.subText())
        .fontSize(13)
        .fontColor(cOverlay(0.78, this.rev))
        .width('100%')
        .margin({ top: 6 })
      AmberBtn({ label: '鹿了 · 记一笔', onTap: () => this.onYes() })
        .margin({ top: 14 })
      GhostBtn({ label: '还没鹿', onTap: () => this.onNo() })
        .margin({ top: 10 })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .padding({ left: 18, right: 18, top: 12, bottom: 26 })
    .backgroundColor(cSheet(this.rev))
    .borderRadius({ topLeft: 32, topRight: 32 })
  }
}
