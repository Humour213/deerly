import { C_RED, C_SHEET, C_TXT2, PALETTES, SKINS, SkinDef, SkinPalette, beep, db, displayWidthVp, palette, save, toast, vibrate } from '../common/Data';
import { SheetHead } from './Bits';

@Component
export struct SkinsSheet {
  onClose: () => void = () => {};
  onBuy: (id: string, name: string, price: number) => void = (id: string, name: string, price: number) => {};
  @StorageLink('rev') rev: number = 0;

  private dust(): number {
    const r: number = this.rev;
    return r < 0 ? 0 : db().stardust;
  }

  private owned(id: string): boolean {
    const r: number = this.rev;
    return r < 0 ? false : db().owned.indexOf(id) >= 0;
  }

  private current(id: string): boolean {
    const r: number = this.rev;
    return r < 0 ? false : db().skin === id;
  }

  private cardW(): number {
    return (Math.min(displayWidthVp(), 480) - 36 - 14) / 2;
  }

  private artOf(id: string): Array<[string, number]> {
    const p: SkinPalette | undefined = PALETTES[id];
    return p ? p.art : palette().art;
  }

  private tapSkin(s: SkinDef): void {
    vibrate(8);
    if (this.owned(s.id)) {
      if (!this.current(s.id)) {
        db().skin = s.id;
        save();
        beep('ding');
        toast('已换上 ' + s.name);
      }
      return;
    }
    if (db().stardust >= s.price) {
      this.onBuy(s.id, s.name, s.price);
      return;
    }
    toast('星尘还差 ' + (s.price - db().stardust) + ' ✦，多飞几次就攒够了');
  }

  @Builder
  skinCard(s: SkinDef) {
    Column() {
      Stack({ alignContent: Alignment.TopEnd }) {
        Column()
          .width(this.cardW())
          .height(this.cardW())
          .borderRadius(20)
          .linearGradient({ angle: 150, colors: this.artOf(s.id) })
          .border({ width: this.current(s.id) ? 2.5 : 0, color: C_RED })

        if (this.current(s.id)) {
          Text('使用中')
            .fontSize(10.5)
            .fontWeight(FontWeight.Bold)
            .fontColor('#111111')
            .padding({ left: 9, right: 9, top: 4, bottom: 4 })
            .borderRadius(999)
            .backgroundColor('rgba(255,255,255,0.95)')
            .margin({ top: 10, right: 10 })
        } else if (!this.owned(s.id)) {
          Text('✦ ' + s.price)
            .fontSize(10.5)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFFFFF')
            .padding({ left: 9, right: 9, top: 4, bottom: 4 })
            .borderRadius(999)
            .backgroundColor('rgba(0,0,0,0.42)')
            .border({ width: 1, color: 'rgba(255,255,255,0.18)' })
            .margin({ top: 10, right: 10 })
        }
      }
      .width(this.cardW())
      .height(this.cardW())

      Text(s.name)
        .fontSize(14.5)
        .fontWeight(FontWeight.Medium)
        .fontColor('#FFFFFF')
        .margin({ top: 8 })
      Text(this.owned(s.id) ? (this.current(s.id) ? '当前涂装' : '点击换上') : s.desc)
        .fontSize(12)
        .fontColor(C_TXT2)
        .margin({ top: 1 })
    }
    .alignItems(HorizontalAlign.Start)
    .width(this.cardW())
    .onClick(() => this.tapSkin(s))
  }

  build() {
    Scroll() {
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

        SheetHead({ kicker: 'THEMES · 星尘兑换', onClose: () => this.onClose() })
        Text('涂装')
          .fontSize(23)
          .fontWeight(FontWeight.Bolder)
          .fontColor('#FFFFFF')
          .width('100%')
          .margin({ top: 4 })

        Row() {
          Text('换一款配色。星尘来自每次记录，当前 ')
            .fontSize(12)
            .fontColor(C_TXT2)
          Text('✦ ' + this.dust())
            .fontSize(12.5)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFD27A')
        }
        .width('100%')
        .margin({ top: 4, bottom: 16 })

        Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
          ForEach(SKINS, (s: SkinDef) => {
            this.skinCard(s)
          }, (s: SkinDef) => 'skin-' + s.id + '-' + (this.current(s.id) ? 'c' : '') + (this.owned(s.id) ? 'o' : 'n') + '-' + this.dust())
        }
        .width('100%')
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .constraintSize({ maxHeight: '92%' })
    .padding({ left: 18, right: 18, top: 12, bottom: 26 })
    .backgroundColor(C_SHEET)
    .borderRadius({ topLeft: 32, topRight: 32 })
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.None)
  }
}
