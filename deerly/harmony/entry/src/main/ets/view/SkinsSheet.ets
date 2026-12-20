import { curves } from '@kit.ArkUI';
import { C_RED, C_SHEET, C_TXT2, PALETTES, SKINS, SkinDef, SkinPalette, beep, db, displayWidthVp, palette, save, toast, vibrate } from '../common/Data';
import { SheetHead } from './Bits';

@Component
export struct SkinsSheet {
  onClose: () => void = () => {};
  onBuy: (id: string, name: string, price: number) => void = (id: string, name: string, price: number) => {};
  @StorageLink('rev') rev: number = 0;
  @State downId: string = '';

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
  artGlow(id: string) {
    if (id === 'moss') {
      Column()
        .width('100%')
        .height('100%')
        .radialGradient({ center: ['16%', '8%'], radius: '90%', colors: [['#FFD27A', 0], ['rgba(255,210,122,0)', 1]] })
        .hitTestBehavior(HitTestMode.None)
    } else if (id === 'aurora') {
      Column()
        .width('100%')
        .height('100%')
        .radialGradient({ center: ['84%', '12%'], radius: '90%', colors: [['#FF7CC8', 0], ['rgba(255,124,200,0)', 1]] })
        .hitTestBehavior(HitTestMode.None)
      Column()
        .width('100%')
        .height('100%')
        .radialGradient({ center: ['14%', '86%'], radius: '85%', colors: [['#4FDCD0', 0], ['rgba(79,220,208,0)', 1]] })
        .hitTestBehavior(HitTestMode.None)
    } else if (id === 'tangyuan') {
      Column()
        .width('100%')
        .height('100%')
        .radialGradient({ center: ['20%', '12%'], radius: '90%', colors: [['#FFF1DC', 0], ['rgba(255,241,220,0)', 1]] })
        .hitTestBehavior(HitTestMode.None)
    } else {
      Column()
        .width('100%')
        .height('100%')
        .radialGradient({ center: ['82%', '84%'], radius: '90%', colors: [['#FF4FD8', 0], ['rgba(255,79,216,0)', 1]] })
        .hitTestBehavior(HitTestMode.None)
    }
  }

  @Builder
  skinCard(s: SkinDef) {
    Column() {
      Stack({ alignContent: Alignment.TopEnd }) {
        Stack({ alignContent: Alignment.TopStart }) {
          Column()
            .width(this.cardW())
            .height(this.cardW())
            .linearGradient({ angle: 150, colors: this.artOf(s.id) })
            .hitTestBehavior(HitTestMode.None)
          this.artGlow(s.id)
          Column()
            .width(this.cardW())
            .height(this.cardW())
            .radialGradient({ center: ['80%', '88%'], radius: '72%', colors: [['rgba(255,255,255,0.28)', 0], ['rgba(255,255,255,0)', 1]] })
            .hitTestBehavior(HitTestMode.None)
          Column()
            .width(56)
            .height(26)
            .borderRadius(26)
            .backgroundColor('rgba(255,255,255,0.55)')
            .blur(8)
            .rotate({ angle: -24 })
            .position({ x: 14, y: 12 })
            .hitTestBehavior(HitTestMode.None)
        }
        .width(this.cardW())
        .height(this.cardW())
        .borderRadius(20)
        .clip(true)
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
            .backdropBlur(14)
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
    .margin({ bottom: 16 })
    .scale({ x: this.downId === s.id ? 0.95 : 1, y: this.downId === s.id ? 0.95 : 1 })
    .animation({ duration: 160, curve: curves.cubicBezierCurve(0.3, 1.3, 0.5, 1) })
    .onTouch((e: TouchEvent) => {
      if (e.type === TouchType.Down) {
        this.downId = s.id;
      } else if (e.type === TouchType.Up || e.type === TouchType.Cancel) {
        this.downId = '';
      }
    })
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
