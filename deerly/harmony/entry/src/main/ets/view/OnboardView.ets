import { C_CARD, C_INPUT_BG, C_RED, C_RED_INK, C_TXT2, C_TXT3, beep, db, hash, palette, save, toast, vibrate } from '../common/Data';
import { AmberBtn } from './Bits';

@Component
export struct OnboardView {
  onDone: () => void = () => {};
  @State step: number = 1;
  @State buf: string = '';
  @State first: string = '';
  @State name: string = '';
  private padRows: string[][] = [['1', '2', '3'], ['4', '5', '6'], ['7', '8', '9'], ['', '0', '⌫']];
  private dots: number[] = [0, 1, 2, 3];
  private items: string[][] = [
    ['只存本机', '没有账号，不联网，数据都在你自己的手机里'],
    ['娱乐向收集', '星图、涂装、登机牌、周报，图个乐'],
    ['18+ 且不较真', '不是健康或医疗工具，不作为任何凭证']
  ];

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
          this.step = 3;
        }, 180);
      } else {
        vibrate(70);
        toast('两次不一样，重新设一次。');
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
  pinPad() {
    Column({ space: 10 }) {
      ForEach(this.padRows, (row: string[], ri: number) => {
        Row() {
          ForEach(row, (k: string) => {
            Stack() {
              Text(k === '⌫' ? '⌫' : k)
                .fontSize(k === '⌫' ? 19 : 27)
                .fontWeight(FontWeight.Regular)
                .fontColor(k === '⌫' ? C_TXT2 : '#FFFFFF')
            }
            .width(66)
            .height(66)
            .borderRadius(33)
            .backgroundColor(k === '⌫' ? 'rgba(255,255,255,0.04)' : 'rgba(255,255,255,0.10)')
            .border({ width: 1, color: 'rgba(255,255,255,0.08)' })
            .onClick(() => {
              if (k !== '') {
                this.onKey(k);
              }
            })
          }, (k: string) => ri + '-' + k)
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
      }, (row: string[], ri: number) => 'row-' + ri)
    }
    .width(230)
  }

  @Builder
  dotsRow() {
    Row({ space: 16 }) {
      ForEach(this.dots, (i: number) => {
        Circle()
          .width(13)
          .height(13)
          .fill(i < this.buf.length ? C_RED : 'rgba(255,255,255,0.18)')
          .shadow(i < this.buf.length ? { radius: 8, color: 'rgba(250,45,72,0.7)' } : { radius: 0, color: '#00000000' })
      }, (i: number) => 'd' + i)
    }
    .margin({ top: 8, bottom: 26 })
  }

  build() {
    Scroll() {
      Column() {
        if (this.step === 1) {
          Stack() {
            Text('鹿')
              .fontSize(40)
              .fontWeight(FontWeight.Bolder)
              .fontColor('#FFFFFF')
          }
          .width(74)
          .height(74)
          .borderRadius(20)
          .linearGradient({ angle: 150, colors: [[palette().l4, 0], [palette().l3, 0.34], [palette().l2, 0.68], [palette().l1, 1]] })
          .border({ width: 1, color: 'rgba(255,255,255,0.16)' })
          .shadow({ radius: 24, color: 'rgba(0,0,0,0.7)', offsetY: 14 })

          Row() {
            Text('鹿了吗').fontSize(58).fontWeight(FontWeight.Bolder).fontColor('#FFFFFF').letterSpacing(-2)
            Text('。').fontSize(58).fontWeight(FontWeight.Bolder).fontColor(C_RED)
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
            this.step = 2;
          } })
            .margin({ top: 26 })

          Text('继续即表示你已阅读并同意：本应用仅供成年人自我记录与娱乐，不构成任何医疗、心理或健康建议。')
            .fontSize(11)
            .fontColor(C_TXT3)
            .lineHeight(19)
            .textAlign(TextAlign.Center)
            .margin({ top: 14 })
        } else if (this.step === 2) {
          Stack() {
            Text('鹿').fontSize(32).fontWeight(FontWeight.Bolder).fontColor('#FFFFFF')
          }
          .width(62)
          .height(62)
          .borderRadius(18)
          .linearGradient({ angle: 150, colors: [[palette().l4, 0], [palette().l3, 0.34], [palette().l2, 0.68], [palette().l1, 1]] })
          .margin({ top: 30, bottom: 16 })

          Text(this.first ? '再输一次' : '设一个 4 位口令')
            .fontSize(26)
            .fontWeight(FontWeight.Bolder)
            .fontColor('#FFFFFF')
          Text(this.first ? '两次输入要一样，别忘了它。' : '打开时需要输入；如果被同事或室友拿到，它看起来只是一台计算器。')
            .fontSize(13)
            .fontColor(C_TXT2)
            .textAlign(TextAlign.Center)
            .margin({ top: 8, bottom: 24 })

          this.dotsRow()
          this.pinPad()
        } else {
          Stack() {
            Text('鹿').fontSize(32).fontWeight(FontWeight.Bolder).fontColor('#FFFFFF')
          }
          .width(62)
          .height(62)
          .borderRadius(18)
          .linearGradient({ angle: 150, colors: [[palette().l4, 0], [palette().l3, 0.34], [palette().l2, 0.68], [palette().l1, 1]] })
          .margin({ top: 30, bottom: 16 })

          Text('怎么称呼你？').fontSize(26).fontWeight(FontWeight.Bolder).fontColor('#FFFFFF')
          Text('只显示在本机，随时可以改。').fontSize(13).fontColor(C_TXT2).margin({ top: 8, bottom: 24 })

          TextInput({ text: this.name, placeholder: '机长' })
            .maxLength(8)
            .height(50)
            .fontSize(15)
            .fontColor('#FFFFFF')
            .placeholderColor(C_TXT3)
            .backgroundColor(C_INPUT_BG)
            .borderRadius(14)
            .onChange((v: string) => {
              this.name = v;
            })

          AmberBtn({ label: '开始使用', onTap: () => this.finish() })
            .margin({ top: 24 })
        }
      }
      .width('100%')
      .padding({ left: 24, right: 24, top: 42, bottom: 30 })
      .alignItems(HorizontalAlign.Start)
      .constraintSize({ maxWidth: 480 })
    }
    .width('100%')
    .height('100%')
    .align(Alignment.Top)
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
  }
}
