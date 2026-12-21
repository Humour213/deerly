import { C_SHEET, C_TXT2, C_TXT3, SiteStat, fmtHM, fmtWhen, accent, accentInk, accentSoft, accentA } from '../common/Data';
import { AmberBtn, GhostBtn, SheetHead } from './Bits';

@Component
export struct TextSheet {
  @StorageLink('rev') rev: number = 0;
  kicker: string = 'INFO';
  title: string = '';
  body: string = '';
  note: string = '';
  icon: Resource | null = null;
  sites: SiteStat[] = [];
  exportJson: string = '';
  hasInput: boolean = false;
  inputValue: string = '';
  numeric: boolean = false;
  maxLen: number = 8;
  okLabel: string = '知道了';
  showCancel: boolean = false;
  cancelLabel: string = '再想想';
  onOk: (v: string) => void = (v: string) => {};
  onClose: () => void = () => {};
  @State val: string = '';
  @State inputFocus: boolean = false;

  aboutToAppear(): void {
    this.val = this.inputValue || '';
  }

  private longContent(): boolean {
    return this.sites.length > 0 || this.exportJson !== '' || this.body.length > 150 || this.body.indexOf('\n') >= 0;
  }

  private siteSub(x: SiteStat): string {
    return x.count + ' 次 · 最近 ' + fmtWhen(x.last) + ' ' + fmtHM(x.last);
  }

  @Builder
  bodyCol() {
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

    SheetHead({ kicker: this.kicker, onClose: () => this.onClose() })
    Text(this.title)
      .fontSize(23)
      .fontWeight(FontWeight.Bolder)
      .fontColor('#FFFFFF')
      .width('100%')
      .margin({ top: 4 })

    if (this.sites.length > 0) {
      Column({ space: 8 }) {
        ForEach(this.sites, (x: SiteStat, i: number) => {
          Row({ space: 12 }) {
            Stack() {
              Text(String(i + 1))
                .fontSize(11)
                .fontWeight(FontWeight.Bold)
                .fontColor(i === 0 ? '#FFFFFF' : accentInk(this.rev))
            }
            .width(24)
            .height(24)
            .borderRadius(12)
            .linearGradient(i === 0
              ? { angle: 150, colors: [[accentSoft(this.rev), 0], [accent(this.rev), 1]] }
              : { angle: 150, colors: [[accentA(0.16, this.rev), 0], [accentA(0.16, this.rev), 1]] })

            Column() {
              Text(x.site)
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor('#FFFFFF')
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
              Text(this.siteSub(x))
                .fontSize(11)
                .fontColor(C_TXT2)
                .margin({ top: 2 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)
          .padding({ left: 13, right: 13, top: 11, bottom: 11 })
          .borderRadius(16)
          .backgroundColor('rgba(255,255,255,0.06)')
          .border({ width: 1, color: 'rgba(255,255,255,0.06)' })
        }, (x: SiteStat, i: number) => 'site-' + i + '-' + x.site)
      }
      .width('100%')
      .margin({ top: 10 })

      if (this.body) {
        Text(this.body)
          .fontSize(12.5)
          .fontColor(C_TXT2)
          .lineHeight(21)
          .width('100%')
          .margin({ top: 12 })
      }
    } else if (this.exportJson) {
      if (this.note) {
        Text(this.note)
          .fontSize(12)
          .fontColor(C_TXT2)
          .lineHeight(20)
          .width('100%')
          .margin({ top: 8, bottom: 10 })
      }
      Text(this.exportJson)
        .fontSize(11.5)
        .fontColor('rgba(255,255,255,0.78)')
        .lineHeight(18)
        .fontFamily('monospace')
        .copyOption(CopyOptions.LocalDevice)
        .width('100%')
        .padding(12)
        .borderRadius(14)
        .backgroundColor('rgba(255,255,255,0.06)')
        .border({ width: 1, color: 'rgba(255,255,255,0.07)' })
    } else {
      if (this.icon) {
        SymbolGlyph(this.icon)
          .fontSize(34)
          .fontColor([C_TXT3])
          .margin({ top: 24, bottom: 8 })
      }
      if (this.hasInput) {
        TextInput({ text: this.val, placeholder: '' })
          .width('100%')
          .height(48)
          .fontSize(16)
          .fontColor('#FFFFFF')
          .placeholderColor(C_TXT3)
          .backgroundColor('rgba(118,118,128,0.24)')
          .borderRadius(14)
          .border({ width: 1, color: this.inputFocus ? accentA(0.65, this.rev) : 'rgba(255,255,255,0.0)' })
          .animation({ duration: 180, curve: Curve.EaseOut })
          .maxLength(this.maxLen)
          .type(this.numeric ? InputType.Number : InputType.Normal)
          .margin({ top: 12 })
          .onFocus(() => {
            this.inputFocus = true;
          })
          .onBlur(() => {
            this.inputFocus = false;
          })
          .onChange((v: string) => {
            this.val = v;
          })
      } else if (this.body) {
        Text(this.body)
          .fontSize(14)
          .fontColor('rgba(255,255,255,0.80)')
          .lineHeight(25)
          .width('100%')
          .margin({ top: 8 })
      }
    }

    Row({ space: 10 }) {
      if (this.showCancel) {
        Column() {
          GhostBtn({ label: this.cancelLabel, onTap: () => this.onClose() })
        }
        .layoutWeight(1)
      }
      Column() {
        AmberBtn({ label: this.okLabel, onTap: () => this.onOk(this.val) })
      }
      .layoutWeight(1)
    }
    .width('100%')
    .margin({ top: 18 })
  }

  build() {
    if (this.longContent()) {
      Scroll() {
        Column() {
          this.bodyCol()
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
    } else {
      Column() {
        this.bodyCol()
      }
      .width('100%')
      .constraintSize({ maxHeight: '92%' })
      .padding({ left: 18, right: 18, top: 12, bottom: 26 })
      .backgroundColor(C_SHEET)
      .borderRadius({ topLeft: 32, topRight: 32 })
      .alignItems(HorizontalAlign.Start)
    }
  }
}
