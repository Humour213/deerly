import {SiteStat, fmtHM, fmtWhen, accent, accentInk, accentSoft, accentA, cTxt, cTxt2, cTxt3, cSheet, cOverlay, launchExternalApp, toast} from '../common/Data';
import { AmberBtn, DragBar, GhostBtn, SheetHead } from './Bits';

@Component
export struct TextSheet {
  @StorageLink('rev') rev: number = 0;
  // 固定表头高度：由 onAreaChange 实测，作为滚动内容顶部占位。
  @State headH: number = 110;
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
  link: string = '';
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
  headCol() {
    DragBar()

    SheetHead({ kicker: this.kicker })
    Text(this.title)
      .fontSize(23)
      .fontWeight(FontWeight.Bolder)
      .fontColor(cTxt(this.rev))
      .width('100%')
      .margin({ top: 4 })
  }

  @Builder
  bodyCol() {
    this.headCol()
    // 标题与正文之间留出呼吸间距（与长内容时的表头浮层 padding 底部一致）。
    Column().height(18)
    this.bodyOnly()
  }

  @Builder
  bodyOnly() {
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
                .fontColor(cTxt(this.rev))
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
              Text(this.siteSub(x))
                .fontSize(11)
                .fontColor(cTxt2(this.rev))
                .margin({ top: 2 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)
          .padding({ left: 13, right: 13, top: 11, bottom: 11 })
          .borderRadius(16)
          .backgroundColor(cOverlay(0.06, this.rev))
          .border({ width: 1, color: cOverlay(0.06, this.rev) })
        }, (x: SiteStat, i: number) => 'site-' + i + '-' + x.site)
      }
      .width('100%')
      .margin({ top: 10 })

      if (this.body) {
        Text(this.body)
          .fontSize(12.5)
          .fontColor(cTxt2(this.rev))
          .lineHeight(21)
          .width('100%')
          .margin({ top: 12 })
      }
    } else if (this.exportJson) {
      if (this.note) {
        Text(this.note)
          .fontSize(12)
          .fontColor(cTxt2(this.rev))
          .lineHeight(20)
          .width('100%')
          .margin({ top: 8, bottom: 10 })
      }
      Text(this.exportJson)
        .fontSize(11.5)
        .fontColor(cOverlay(0.78, this.rev))
        .lineHeight(18)
        .fontFamily('monospace')
        .copyOption(CopyOptions.LocalDevice)
        .width('100%')
        .padding(12)
        .borderRadius(14)
        .backgroundColor(cOverlay(0.06, this.rev))
        .border({ width: 1, color: cOverlay(0.07, this.rev) })
    } else {
      if (this.icon) {
        SymbolGlyph(this.icon)
          .fontSize(34)
          .fontColor([cTxt3(this.rev)])
          .margin({ top: 24, bottom: 8 })
      }
      if (this.hasInput) {
        TextInput({ text: this.val, placeholder: '' })
          .width('100%')
          .height(48)
          .fontSize(16)
          .fontColor(cTxt(this.rev))
          .placeholderColor(cTxt3(this.rev))
          .backgroundColor('rgba(118,118,128,0.24)')
          .borderRadius(14)
          .border({ width: 1, color: this.inputFocus ? accentA(0.65, this.rev) : cOverlay(0.0, this.rev) })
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
          .fontColor(cOverlay(0.80, this.rev))
          .lineHeight(25)
          .width('100%')
          .margin({ top: 8 })
      }
      if (this.link !== '') {
        // 外部链接（如开源仓库）：下划线强调色，点击用系统浏览器打开。
        Text(this.link.replace('https://', ''))
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor(accentInk(this.rev))
          .decoration({ type: TextDecorationType.Underline, color: accentInk(this.rev) })
          .margin({ top: 10 })
          .onClick(() => {
            launchExternalApp(this.link).then((ok: boolean) => {
              if (!ok) {
                toast('无法打开浏览器');
              }
            });
          })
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
      Stack({ alignContent: Alignment.Top }) {
        Scroll() {
          Column() {
            Column().height(this.headH)
            this.bodyOnly()
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding({ left: 18, right: 18, bottom: 26 })
        }
        .width('100%')
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.None)

        Column() {
          this.headCol()
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding({ left: 18, right: 18, top: 12, bottom: 18 })
        .backgroundColor(cSheet(this.rev))
        .onAreaChange((oldV: Area, newV: Area) => {
          const h: string = newV.height.toString();
          this.headH = parseFloat(h);
        })
      }
      .width('100%')
      .constraintSize({ maxHeight: '92%' })
      .backgroundColor(cSheet(this.rev))
      .borderRadius({ topLeft: 32, topRight: 32 })
      .clip(true)
    } else {
      Column() {
        this.bodyCol()
      }
      .width('100%')
      .constraintSize({ maxHeight: '92%' })
      .padding({ left: 18, right: 18, top: 12, bottom: 26 })
      .backgroundColor(cSheet(this.rev))
      .borderRadius({ topLeft: 32, topRight: 32 })
      .alignItems(HorizontalAlign.Start)
    }
  }
}
