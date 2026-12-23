import { curves } from '@kit.ArkUI';
import {beep, db, displayWidthVp, hash, markArt, palette, save, toast, vibrate, accent, accentInk, accentA, cOnArt, cShadow, cTxt, cTxt2, cTxt3, cCard, cInputBg, cOverlay} from '../common/Data';
import { AmberBtn, PadKey, PinDots } from './Bits';

@Component
export struct OnboardView {
  @StorageLink('rev') rev: number = 0;
  onDone: () => void = () => {};
  @State step: number = 1;
  @State buf: string = '';
  @State first: string = '';
  @State name: string = '';
  @State enter: boolean = false;
  @State pinError: boolean = false;
  @State showRepeat: boolean = false;
  @State nameFocus: boolean = false;
  private padRows: string[][] = [['1', '2', '3'], ['4', '5', '6'], ['7', '8', '9'], ['', '0', '⌫']];
  private items: string[] = ['只存本机', '仅供娱乐', '18 岁以上'];

  aboutToAppear(): void {
    setTimeout(() => {
      this.enter = true;
    }, 50);
  }

  private goStep(n: number): void {
    this.enter = false;
    this.pinError = false;
    this.showRepeat = false;
    this.step = n;
    setTimeout(() => {
      this.enter = true;
    }, 30);
    if (n === 3) {
      setTimeout(() => {
        try {
          this.getUIContext().getFocusController().requestFocus('obName');
        } catch (err) {
        }
      }, 150);
    }
  }

  private padW(): number {
    const w: number = Math.min(displayWidthVp(), 480);
    return Math.min(252, Math.max(200, w - 48));
  }

  private keySize(): number {
    return Math.floor((this.padW() - 20) / 3 * 100) / 100;
  }

  onKey(k: string): void {
    if (k === '⌫') {
      this.buf = this.buf.slice(0, -1);
      return;
    }
    if (this.buf.length >= 4) {
      return;
    }
    this.buf += k;
    vibrate(12);
    if (this.buf.length === 4) {
      const v = this.buf;
      if (!this.first) {
        this.first = v;
        setTimeout(() => {
          this.buf = '';
          this.showRepeat = true;
        }, 180);
      } else if (v === this.first) {
        db().profile.pass = hash(this.first);
        save();
        setTimeout(() => {
          this.buf = '';
          this.first = '';
          this.goStep(3);
        }, 180);
      } else {
        vibrate(70);
        this.pinError = true;
        setTimeout(() => {
          this.first = '';
          this.buf = '';
          this.pinError = false;
          this.showRepeat = false;
          toast('两次不一样');
        }, 380);
      }
    }
  }

  private finish(): void {
    const nm: string = this.name.trim().slice(0, 8);
    db().profile.name = nm || '机长';
    db().onboarded = true;
    save();
    beep('star');
    this.onDone();
  }

  @Builder
  mark(sz: number, radius: number, fs: number, top: number, bottom: number) {
    Stack() {
      Text('鹿')
        .fontSize(fs)
        .fontWeight(FontWeight.Bolder)
        .fontColor(cOnArt(this.rev))
    }
    .width(sz)
    .height(sz)
    .borderRadius(radius)
    .linearGradient({ angle: 150, colors: markArt(this.rev) })
    .border({ width: 1, color: cOverlay(0.16, this.rev) })
    .shadow({ radius: 24, color: cShadow(0.7, this.rev), offsetY: 14 })
    .margin({ top: top, bottom: bottom })
  }

  @Builder
  pinPad() {
    Column({ space: 10 }) {
      ForEach(this.padRows, (row: string[], ri: number) => {
        Row({ space: 10 }) {
          ForEach(row, (k: string) => {
            if (k === '') {
              Row()
                .width(this.keySize())
                .height(this.keySize())
            } else {
              PadKey({
                k: k,
                ghost: k === '⌫',
                sz: this.keySize(),
                onTap: (kk: string) => {
                  this.onKey(kk);
                }
              })
            }
          }, (k: string) => ri + '-' + k)
        }
      }, (row: string[], ri: number) => 'row-' + ri)
    }
    .width(this.padW())
  }

  @Builder
  stepOne() {
    Column() {
      this.mark(74, 20, 40, 0, 0)

      Row() {
        Text('鹿了吗').fontSize(60).fontWeight(FontWeight.Bolder).fontColor(cTxt(this.rev)).letterSpacing(-2.7)
        Text('。').fontSize(60).fontWeight(FontWeight.Bolder).fontColor(accent(this.rev))
      }
      .width('100%')
      .margin({ top: 26 })

      Text('DEERLY · PRIVATE FLIGHT LOG')
        .fontSize(10)
        .fontColor(cTxt2(this.rev))
        .letterSpacing(2.6)
        .margin({ top: 0, bottom: 22 })

      Column({ space: 10 }) {
        ForEach(this.items, (it: string, i: number) => {
          Row({ space: 12 }) {
            if (i === 0) {
              SymbolGlyph($r('sys.symbol.lock_fill')).fontSize(18).fontColor([accentInk(this.rev)])
            } else if (i === 1) {
              SymbolGlyph($r('sys.symbol.star_fill')).fontSize(18).fontColor([accentInk(this.rev)])
            } else {
              SymbolGlyph($r('sys.symbol.person_fill')).fontSize(18).fontColor([accentInk(this.rev)])
            }
            Text(it).fontSize(14.5).fontWeight(FontWeight.Medium).fontColor(cTxt(this.rev))
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)
          .padding({ left: 16, right: 16, top: 14, bottom: 14 })
          .borderRadius(20)
          .backgroundColor(cCard(this.rev))
          .border({ width: 1, color: cOverlay(0.07, this.rev) })
        }, (it: string, i: number) => 'ob-' + i)
      }
      .width('100%')

      AmberBtn({ label: '我已满 18 岁，开始使用', onTap: () => {
        vibrate(14);
        this.goStep(2);
      } })
        .margin({ top: 26 })

    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .opacity(this.enter ? 1 : 0)
    .translate({ y: this.enter ? 0 : 12 })
    .animation({ duration: 450, curve: curves.cubicBezierCurve(0.2, 0.8, 0.2, 1) })
  }

  @Builder
  stepTwo() {
    Column() {
      this.mark(62, 18, 34, 0, 16)

      Text(this.showRepeat ? '再输一次' : '设一个 4 位口令')
        .fontSize(26)
        .fontWeight(FontWeight.Bolder)
        .fontColor(cTxt(this.rev))
        .letterSpacing(-0.65)
        .textAlign(TextAlign.Center)
        .margin({ bottom: 8 })

      PinDots({ count: this.buf.length, error: this.pinError })
      this.pinPad()
    }
    .width('100%')
    .alignItems(HorizontalAlign.Center)
    .opacity(this.enter ? 1 : 0)
    .translate({ y: this.enter ? 0 : 12 })
    .animation({ duration: 450, curve: curves.cubicBezierCurve(0.2, 0.8, 0.2, 1) })
  }

  @Builder
  stepThree() {
    Column() {
      this.mark(62, 18, 34, 0, 16)

      Text('怎么称呼你？').fontSize(26).fontWeight(FontWeight.Bolder).fontColor(cTxt(this.rev)).letterSpacing(-0.65).textAlign(TextAlign.Center)
      TextInput({ text: this.name, placeholder: '机长' })
        .id('obName')
        .margin({ top: 24 })
        .maxLength(8)
        .width('100%')
        .height(50)
        .fontSize(15)
        .fontColor(cTxt(this.rev))
        .placeholderColor(cTxt3(this.rev))
        .backgroundColor(cInputBg(this.rev))
        .borderRadius(14)
        .border({ width: 1, color: this.nameFocus ? accentA(0.65, this.rev) : cOverlay(0.0, this.rev) })
        .animation({ duration: 180, curve: Curve.EaseOut })
        .onFocus(() => {
          this.nameFocus = true;
        })
        .onBlur(() => {
          this.nameFocus = false;
        })
        .onChange((v: string) => {
          this.name = v;
        })

      AmberBtn({ label: '开始使用', onTap: () => this.finish() })
        .margin({ top: 24 })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Center)
    .opacity(this.enter ? 1 : 0)
    .translate({ y: this.enter ? 0 : 12 })
    .animation({ duration: 450, curve: curves.cubicBezierCurve(0.2, 0.8, 0.2, 1) })
  }

  build() {
    Scroll() {
      Column() {
        if (this.step === 1) {
          this.stepOne()
        } else if (this.step === 2) {
          this.stepTwo()
        } else {
          this.stepThree()
        }
      }
      .width('100%')
      .padding({ left: 24, right: 24, top: 42, bottom: 30 })
      .constraintSize({ maxWidth: 480 })
    }
    .width('100%')
    .height('100%')
    .align(Alignment.Top)
    .scrollBar(BarState.Off)
    // 口令步骤（step 2）禁止拖动/回弹：数字键盘占满整屏，误触拖动会让整页跟着滑动。
    .enableScrollInteraction(this.step !== 2)
    .edgeEffect(this.step === 2 ? EdgeEffect.None : EdgeEffect.Spring)
  }
}
