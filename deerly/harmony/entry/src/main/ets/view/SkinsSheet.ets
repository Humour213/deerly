import { curves } from '@kit.ArkUI';
import { SKINS, SkinDef, SkinPalette, beep, cCard, cGold, cOnArt, cOverlay, cSheet, cTxt, cTxt2, db, displayWidthVp, dustText, infiniteDust, isDay, palette, paletteById, save, toast, vibrate, accent } from '../common/Data';
import { SheetHead } from './Bits';

function fadeOf(hex: string): string {
  const r = parseInt(hex.slice(1, 3), 16);
  const g = parseInt(hex.slice(3, 5), 16);
  const b = parseInt(hex.slice(5, 7), 16);
  return 'rgba(' + r + ',' + g + ',' + b + ',0)';
}

@Component
export struct SkinsSheet {
  onClose: () => void = () => {};
  onBuy: (id: string, name: string, price: number) => void = (id: string, name: string, price: number) => {};
  @StorageLink('rev') rev: number = 0;
  @State downId: string = '';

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
    const r: number = this.rev;
    const p: SkinPalette | undefined = paletteById(id);
    return p ? p.art : palette(r).art;
  }

  /** 涂装预览卡的高光色：直接取该涂装当前模式的调色板，避免散落硬编码颜色。 */
  private l4Of(id: string): string {
    const r: number = this.rev;
    const p: SkinPalette | undefined = paletteById(id);
    return p ? p.l4 : palette(r).l4;
  }

  private l3Of(id: string): string {
    const r: number = this.rev;
    const p: SkinPalette | undefined = paletteById(id);
    return p ? p.l3 : palette(r).l3;
  }

  private day(): boolean {
    const r: number = this.rev;
    return r < 0 ? false : isDay(this.rev);
  }

  private setDay(v: boolean): void {
    const r: number = this.rev;
    if (r < 0 || isDay(this.rev) === v) {
      return;
    }
    vibrate(8);
    db().day = v;
    save();
    beep('ding');
    toast(v ? '已切换到白天模式' : '已切换到黑夜模式');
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
    if (infiniteDust() || db().stardust >= s.price) {
      this.onBuy(s.id, s.name, s.price);
      return;
    }
    toast('星尘不足，还差 ' + (s.price - db().stardust) + ' ✦');
  }

  @Builder
  artGlow(id: string) {
    if (id === 'moss') {
      Column()
        .width('100%')
        .height('100%')
        .radialGradient({ center: ['16%', '8%'], radius: '90%', colors: [[this.l4Of(id), 0], [fadeOf(this.l4Of(id)), 1]] })
        .hitTestBehavior(HitTestMode.None)
    } else if (id === 'aurora') {
      Column()
        .width('100%')
        .height('100%')
        .radialGradient({ center: ['84%', '12%'], radius: '90%', colors: [[this.l4Of(id), 0], [fadeOf(this.l4Of(id)), 1]] })
        .hitTestBehavior(HitTestMode.None)
      Column()
        .width('100%')
        .height('100%')
        .radialGradient({ center: ['14%', '86%'], radius: '85%', colors: [[this.l3Of(id), 0], [fadeOf(this.l3Of(id)), 1]] })
        .hitTestBehavior(HitTestMode.None)
    } else if (id === 'tangyuan') {
      Column()
        .width('100%')
        .height('100%')
        .radialGradient({ center: ['20%', '12%'], radius: '90%', colors: [[this.l4Of(id), 0], [fadeOf(this.l4Of(id)), 1]] })
        .hitTestBehavior(HitTestMode.None)
    } else {
      Column()
        .width('100%')
        .height('100%')
        .radialGradient({ center: ['82%', '84%'], radius: '90%', colors: [[this.l4Of(id), 0], [fadeOf(this.l4Of(id)), 1]] })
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
        .border({ width: this.current(s.id) ? 2.5 : 0, color: accent(this.rev) })

        if (this.current(s.id)) {
          SymbolGlyph($r('sys.symbol.checkmark'))
            .fontSize(12)
            .fontWeight(FontWeight.Bold)
            .fontColor(['#111111'])
            .padding({ left: 7, right: 7, top: 4, bottom: 4 })
            .borderRadius(999)
            .backgroundColor('rgba(255,255,255,0.95)')
            .margin({ top: 10, right: 10 })
        } else if (!this.owned(s.id)) {
          Text('✦ ' + s.price)
            .fontSize(10.5)
            .fontWeight(FontWeight.Medium)
            .fontColor(cOnArt(this.rev))
            .padding({ left: 9, right: 9, top: 4, bottom: 4 })
            .borderRadius(999)
            .backgroundColor(isDay(this.rev) ? 'rgba(255,255,255,0.78)' : 'rgba(0,0,0,0.42)')
            .border({ width: 1, color: isDay(this.rev) ? 'rgba(20,38,31,0.10)' : 'rgba(255,255,255,0.18)' })
            .backdropBlur(14)
            .margin({ top: 10, right: 10 })
        }
      }
      .width(this.cardW())
      .height(this.cardW())

      Text(s.name)
        .fontSize(14.5)
        .fontWeight(FontWeight.Medium)
        .fontColor(cTxt(this.rev))
        .margin({ top: 8 })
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
            .backgroundColor(cOverlay(0.24, this.rev))
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .margin({ bottom: 12 })

        SheetHead({ kicker: 'THEMES · 星尘兑换', onClose: () => this.onClose() })
        Text('涂装')
          .fontSize(23)
          .fontWeight(FontWeight.Bolder)
          .fontColor(cTxt(this.rev))
          .width('100%')
          .margin({ top: 4 })

        Row() {
          Text('✦ ' + dustText())
            .fontSize(12.5)
            .fontWeight(FontWeight.Bold)
            .fontColor(cGold(this.rev))
        }
        .width('100%')
        .margin({ top: 4, bottom: 14 })

        Row() {
          Column() {
            Text('显示模式')
              .fontSize(14.5)
              .fontWeight(FontWeight.Medium)
              .fontColor(cTxt(this.rev))
            Text(this.day() ? '白天模式 · 明亮清爽' : '黑夜模式 · 沉浸护眼')
              .fontSize(11.5)
              .fontColor(cTxt2(this.rev))
              .margin({ top: 2 })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          Row() {
            ModeOption({ label: '黑夜', on: !this.day(), tap: () => this.setDay(false) })
            ModeOption({ label: '白天', on: this.day(), tap: () => this.setDay(true) })
          }
          .padding(3)
          .borderRadius(999)
          .backgroundColor(cOverlay(0.08, this.rev))
          .border({ width: 1, color: cOverlay(0.06, this.rev) })
        }
        .width('100%')
        .padding({ left: 16, right: 12, top: 12, bottom: 12 })
        .margin({ bottom: 16 })
        .borderRadius(20)
        .backgroundColor(cCard(this.rev))
        .border({ width: 1, color: cOverlay(0.08, this.rev) })

        Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
          ForEach(SKINS, (s: SkinDef) => {
            this.skinCard(s)
          }, (s: SkinDef) => 'skin-' + s.id + '-' + (this.current(s.id) ? 'c' : '') + (this.owned(s.id) ? 'o' : 'n') + '-' + dustText())
        }
        .width('100%')
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .constraintSize({ maxHeight: '92%' })
    .padding({ left: 18, right: 18, top: 12, bottom: 26 })
    .backgroundColor(cSheet(this.rev))
    .borderRadius({ topLeft: 32, topRight: 32 })
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.None)
  }
}

@Component
export struct ModeOption {
  @StorageLink('rev') rev: number = 0;
  @Prop label: string = '';
  @Prop on: boolean = false;
  tap: () => void = () => {};
  @State down: boolean = false;

  build() {
    Text(this.label)
      .fontSize(12.5)
      .fontWeight(FontWeight.Bold)
      .fontColor(this.on ? '#FFFFFF' : cTxt2(this.rev))
      .textAlign(TextAlign.Center)
      .padding({ left: 16, right: 16, top: 7, bottom: 7 })
      .borderRadius(999)
      .backgroundColor(this.on ? accent(this.rev) : '#00000000')
      .scale({ x: this.down ? 0.94 : 1, y: this.down ? 0.94 : 1 })
      .animation({ duration: 110, curve: Curve.EaseOut })
      .onTouch((e: TouchEvent) => {
        if (e.type === TouchType.Down) {
          this.down = true;
        } else if (e.type === TouchType.Up || e.type === TouchType.Cancel) {
          this.down = false;
        }
      })
      .onClick(() => this.tap())
  }
}
