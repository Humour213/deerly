import { C_SHEET, siteLabel, tripDurationText } from '../common/Data';
import { AmberBtn, GhostBtn, SheetHead } from './Bits';

@Component
export struct TripSheet {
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
          .backgroundColor('rgba(255,255,255,0.24)')
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .margin({ bottom: 12 })

      SheetHead({ kicker: 'WELCOME BACK', onClose: () => this.onNo() })
      Text('鹿了没？')
        .fontSize(23)
        .fontWeight(FontWeight.Bolder)
        .fontColor('#FFFFFF')
        .width('100%')
        .margin({ top: 4 })
      Text(this.subText())
        .fontSize(13)
        .fontColor('rgba(255,255,255,0.78)')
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
    .backgroundColor(C_SHEET)
    .borderRadius({ topLeft: 32, topRight: 32 })
  }
}
