import { curves } from '@kit.ArkUI';
import { C_INPUT_BG, C_RED, C_RED_INK, C_TXT2, C_TXT3, beep, db, displayWidthVp, hash, palette, save, toast, vibrate } from '../common/Data';
import { AmberBtn, PadKey, PinDots } from './Bits';

@Component
export struct OnboardView {
  onDone: () => void = () => {};
  @State step: number = 1;
  @State buf: string = '';
  @State first: string = '';
  @State name: string = '';
  @State enter: boolean = false;
  @State shakeX: number = 0;
  @State nameFocus: boolean = false;
  private padRows: string[][] = [['1', '2', '3'], ['4', '5', '6'], ['7', '8', '9'], ['', '0', '⌫']];
  private items: string[][] = [
    ['只存本机', '没有账号，不联网，数据都在你自己的手机里'],
    ['娱乐向收集', '星图、涂装、登机牌、周报，图个乐'],
    ['18+ 且不较真', '不是健康或医疗工具，不作为任何凭证']
  ];

  aboutToAppear(): void {
    setTimeout(() => {
      this.enter = true;
    }, 50);
  }

  private goStep(n: number): void {
    this.enter = false;
    this.shakeX = 0;
    this.step = n;
    setTimeout(() => {
      this.enter = true;
    }, 30);
  }

  private padW(): number {
    const w: number = Math.min(displayWidthVp(), 480);
    return Math.min(252, Math.max(200, w - 48));
  }

  private keySize(): number {
    return Math.floor((this.padW() - 20) / 3 * 100) / 100;
  }

  private shakeDots(): void {
    this.shakeX = -7;
    setTimeout(() => {
      this.shakeX = 7;
    }, 90);
    setTimeout(() => {
      this.shakeX = 0;
    }, 270);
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
        }, 160);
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
        toast('两次不一样，重新设一次。');
        this.shakeDots();
        setTimeout(() => {
          this.first = '';
          this.buf = '';
        }, 360);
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
        .fontColor('#FFFFFF')
    }
    .width(sz)
    .height(sz)
    .borderRadius(radius)
    .linearGradient({ angle: 150, colors: [[palette().l4, 0], [palette().l3, 0.34], [palette().l2, 0.68], [palette().l1, 1]] })
    .border({ width: 1, color: 'rgba(255,255,255,0.16)' })
    .shadow({ radius: 24, color: 'rgba(0,0,0,0.7)', offsetY: 14 })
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
        Text('鹿了吗').fontSize(60).fontWeight(FontWeight.Bolder).fontColor('#FFFFFF').letterSpacing(-2.4)
        Text('。').fontSize(60).fontWeight(FontWeight.Bolder).fontColor(C_RED)
      }
      .width('100%')
      .margin({ top: 24 })

      Text('DEERLY · PRIVATE FLIGHT LOG')
        .fontSize(10)
        .fontColor(C_TXT2)
        .letterSpacing(2.2)
        .margin({ top: 2, bottom: 20 })

      Row() {
        Text('把每一次起飞，记成一张').fontSize(21).fontWeight(FontWeight.Medium).fontColor('rgba(255,255,255,0.88)')
        Text('登机牌').fontSize(21).fontWeight(FontWeight.Medium).fontColor(C_RED_INK)
        Text('。').fontSize(21).fontWeight(FontWeight.Medium).fontColor('rgba(255,255,255,0.88)')
      }
      .margin({ bottom: 22 })

      Column({ space: 10 }) {
        ForEach(this.items, (it: string[]) => {
          Column() {
            Text(it[0]).fontSize(14.5).fontWeight(FontWeight.Medium).fontColor('#FFFFFF')
            Text(it[1]).fontSize(12.5).fontColor(C_TXT2).margin({ top: 2 })
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding({ left: 16, right: 16, top: 13, bottom: 13 })
          .borderRadius(20)
          .backgroundColor('rgba(28,28,30,0.72)')
          .border({ width: 1, color: 'rgba(255,255,255,0.07)' })
        }, (it: string[]) => it[0])
      }
      .width('100%')

      AmberBtn({ label: '我已满 18 岁，开始使用', onTap: () => {
        vibrate(14);
        this.goStep(2);
      } })
        .margin({ top: 26 })

      Text('继续即表示你已阅读并同意：本应用仅供成年人自我记录与娱乐，不构成任何医疗、心理或健康建议。')
        .fontSize(11)
        .fontColor(C_TXT3)
        .lineHeight(19)
        .textAlign(TextAlign.Center)
        .margin({ top: 14 })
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
      this.mark(62, 18, 32, 0, 16)

      Text(this.first ? '再输一次' : '设一个 4 位口令')
        .fontSize(26)
        .fontWeight(FontWeight.Bolder)
        .fontColor('#FFFFFF')
        .textAlign(TextAlign.Center)

      Text(this.first ? '两次输入要一样，别忘了它。' : '打开时需要输入；如果被同事或室友拿到，它看起来只是一台计算器。')
        .fontSize(13)
        .fontColor(C_TXT2)
        .lineHeight(20)
        .textAlign(TextAlign.Center)
        .margin({ top: 8, bottom: 24 })
        .padding({ left: 12, right: 12 })

      PinDots({ count: this.buf.length, shakeX: this.shakeX })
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
      this.mark(62, 18, 32, 0, 16)

      Text('怎么称呼你？').fontSize(26).fontWeight(FontWeight.Bolder).fontColor('#FFFFFF').textAlign(TextAlign.Center)
      Text('只显示在本机，随时可以改。').fontSize(13).fontColor(C_TXT2).textAlign(TextAlign.Center).margin({ top: 8, bottom: 24 })

      TextInput({ text: this.name, placeholder: '机长' })
        .maxLength(8)
        .width('100%')
        .height(50)
        .fontSize(15)
        .fontColor('#FFFFFF')
        .placeholderColor(C_TXT3)
        .backgroundColor(C_INPUT_BG)
        .borderRadius(14)
        .border({ width: 1, color: this.nameFocus ? 'rgba(250,45,72,0.65)' : 'rgba(255,255,255,0.0)' })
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
    .edgeEffect(EdgeEffect.Spring)
  }
}
