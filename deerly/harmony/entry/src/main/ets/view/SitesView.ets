import { common } from '@kit.AbilityKit';
import { BusinessError, pasteboard } from '@kit.BasicServicesKit';
import { curves } from '@kit.ArkUI';
import { C_INPUT_BG, C_RED_INK, C_SHEET, C_TXT2, C_TXT3, SiteStat, db, fmtHM, fmtWhen, normSite, save, siteStats, toast, vibrate } from '../common/Data';

@Component
export struct SitesView {
  @StorageLink('rev') rev: number = 0;
  @State addOpen: boolean = false;
  @State addIn: boolean = false;
  @State draft: string = '';

  private list(): SiteStat[] {
    const r: number = this.rev;
    return r < 0 ? [] : siteStats();
  }

  private openAdd(): void {
    this.draft = '';
    this.addOpen = true;
    this.addIn = false;
    setTimeout(() => {
      this.getUIContext().animateTo({ duration: 260, curve: curves.cubicBezierCurve(0.22, 0.9, 0.28, 1) }, () => {
        this.addIn = true;
      });
    }, 16);
  }

  private closeAdd(): void {
    this.getUIContext().animateTo({ duration: 180, curve: Curve.EaseIn, onFinish: () => {
      this.addOpen = false;
      this.addIn = false;
    } }, () => {
      this.addIn = false;
    });
  }

  private paste(): void {
    try {
      const data: pasteboard.PasteData = pasteboard.getSystemPasteboard().getDataSync();
      const value: string = (data.getPrimaryText() || '').trim();
      this.draft = value === '' ? '' : value.slice(0, 60);
      vibrate(10);
    } catch (err) {
      toast('请长按输入框粘贴');
    }
  }

  private addSite(): void {
    const value: string = normSite(this.draft);
    if (value === '') {
      toast('网址格式不对');
      return;
    }
    if (db().sites.indexOf(value) < 0) {
      db().sites.push(value);
      save();
    }
    vibrate(12);
    this.closeAdd();
  }

  private openSite(site: string): void {
    const host = this.getUIContext().getHostContext();
    if (!host) return;
    const ctx = host as common.UIAbilityContext;
    ctx.startAbility({
      action: 'ohos.want.action.view',
      uri: 'https://' + site
    }).catch((err: BusinessError) => {
      toast('没有可用的浏览器');
    });
    vibrate(8);
  }

  private siteSub(item: SiteStat): string {
    if (item.count === 0) return '已添加';
    return item.count + ' 次 · 最近 ' + fmtWhen(item.last) + ' ' + fmtHM(item.last);
  }

  build() {
    Stack({ alignContent: Alignment.BottomEnd }) {
      Scroll() {
        Column() {
          Row() {
            Column() {
              Text('DESTINATIONS')
                .fontSize(11)
                .fontWeight(FontWeight.Bold)
                .fontColor(C_RED_INK)
                .letterSpacing(1.1)
              Text('起飞网址')
                .fontSize(33)
                .fontWeight(FontWeight.Bolder)
                .fontColor('#FFFFFF')
                .margin({ top: 5 })
            }
            .alignItems(HorizontalAlign.Start)

            Blank()

            Text(this.list().length + ' 个')
              .fontSize(11.5)
              .fontWeight(FontWeight.Medium)
              .fontColor(C_TXT2)
              .padding({ left: 11, right: 11, top: 5, bottom: 5 })
              .borderRadius(999)
              .backgroundColor('rgba(255,255,255,0.08)')
              .border({ width: 1, color: 'rgba(255,255,255,0.07)' })
              .margin({ bottom: 4 })
          }
          .width('100%')
          .alignItems(VerticalAlign.Bottom)
          .margin({ bottom: 18 })

          if (this.list().length === 0) {
            Column() {
              SymbolGlyph($r('sys.symbol.compass'))
                .fontSize(38)
                .fontColor([C_TXT3])
              Text('还没有起飞网址')
                .fontSize(16)
                .fontColor('#FFFFFF')
                .margin({ top: 14 })
            }
            .width('100%')
            .padding({ top: 70, bottom: 70 })
          } else {
            Column({ space: 8 }) {
              ForEach(this.list(), (item: SiteStat, index: number) => {
                Row({ space: 12 }) {
                  Stack() {
                    Text(String(index + 1))
                      .fontSize(11)
                      .fontWeight(FontWeight.Bold)
                      .fontColor(index === 0 ? '#FFFFFF' : C_RED_INK)
                  }
                  .width(24)
                  .height(24)
                  .borderRadius(12)
                  .linearGradient(index === 0
                    ? { angle: 150, colors: [['#FF6B84', 0], ['#FA2D48', 1]] }
                    : { angle: 150, colors: [['rgba(250,45,72,0.16)', 0], ['rgba(250,45,72,0.16)', 1]] })

                  Column() {
                    Text(item.site)
                      .fontSize(14)
                      .fontWeight(FontWeight.Medium)
                      .fontColor('#FFFFFF')
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                    Text(this.siteSub(item))
                      .fontSize(11.5)
                      .fontColor(C_TXT2)
                      .margin({ top: 2 })
                  }
                  .alignItems(HorizontalAlign.Start)
                  .layoutWeight(1)
                }
                .width('100%')
                .padding({ left: 13, right: 13, top: 11, bottom: 11 })
                .borderRadius(16)
                .backgroundColor('rgba(255,255,255,0.06)')
                .border({ width: 1, color: 'rgba(255,255,255,0.06)' })
                .onClick(() => this.openSite(item.site))
              }, (item: SiteStat) => item.site)
            }
            .width('100%')
          }
        }
        .width('100%')
        .padding({ left: 18, right: 18, top: 18, bottom: 110 })
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .height('100%')
      .align(Alignment.Top)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)

      Stack() {
        SymbolGlyph($r('sys.symbol.plus'))
          .fontSize(25)
          .fontWeight(FontWeight.Medium)
          .fontColor(['#FFFFFF'])
      }
      .width(56)
      .height(56)
      .borderRadius(28)
      .linearGradient({ angle: 135, colors: [['#FF6B84', 0], ['#FA2D48', 1]] })
      .shadow({ radius: 22, color: 'rgba(250,45,72,0.5)', offsetY: 12 })
      .margin({ right: 20, bottom: 94 })
      .onClick(() => this.openAdd())

      if (this.addOpen) {
        Stack({ alignContent: Alignment.Bottom }) {
          Column()
            .width('100%')
            .height('100%')
            .backgroundColor('rgba(0,0,0,0.55)')
            .opacity(this.addIn ? 1 : 0)
            .onClick(() => this.closeAdd())
          Column() {
            Row() {
              Text('NEW DESTINATION')
                .fontSize(11)
                .fontWeight(FontWeight.Bold)
                .fontColor(C_RED_INK)
                .letterSpacing(1.1)
              Blank()
              Stack() {
                SymbolGlyph($r('sys.symbol.xmark'))
                  .fontSize(15)
                  .fontColor(['rgba(235,235,245,0.62)'])
              }
              .width(32)
              .height(32)
              .borderRadius(16)
              .backgroundColor('rgba(255,255,255,0.10)')
              .border({ width: 1, color: 'rgba(255,255,255,0.07)' })
              .onClick(() => this.closeAdd())
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)

            Text('添加起飞网址')
              .fontSize(22)
              .fontWeight(FontWeight.Bolder)
              .fontColor('#FFFFFF')
              .width('100%')
              .margin({ top: 4, bottom: 14 })
            Row() {
              TextInput({ text: this.draft, placeholder: '' })
                .layoutWeight(1)
                .height(46)
                .fontSize(15)
                .fontColor('#FFFFFF')
                .placeholderColor(C_TXT3)
                .maxLength(60)
                .onChange((v: string) => { this.draft = v; })
              PasteButton({ icon: PasteIconStyle.LINES, text: PasteDescription.PASTE, buttonType: ButtonType.Capsule })
                .fontSize(14)
                .fontColor('#FFFFFF')
                .height(40)
                .padding({ left: 12, right: 12 })
                .backgroundColor('#2C2C30')
                .onClick((event: ClickEvent, result: PasteButtonOnClickResult) => {
                  if (result === PasteButtonOnClickResult.SUCCESS) {
                    this.paste();
                  } else {
                    toast('请长按输入框粘贴');
                  }
                })
            }
            .width('100%')
            .height(46)
            .padding({ left: 4, right: 4 })
            .borderRadius(14)
            .backgroundColor(C_INPUT_BG)
            .alignItems(VerticalAlign.Center)
            Text('添加')
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
              .textAlign(TextAlign.Center)
              .width('100%')
              .height(48)
              .borderRadius(15)
              .linearGradient({ angle: 135, colors: [['#FF6B84', 0], ['#FA2D48', 1]] })
              .margin({ top: 16 })
              .onClick(() => this.addSite())
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 22, bottom: 30 })
          .backgroundColor(C_SHEET)
          .borderRadius({ topLeft: 28, topRight: 28 })
          .translate({ y: this.addIn ? 0 : 40 })
          .opacity(this.addIn ? 1 : 0)
        }
        .width('100%')
        .height('100%')
        .zIndex(20)
      }
    }
    .width('100%')
    .height('100%')
  }
}
