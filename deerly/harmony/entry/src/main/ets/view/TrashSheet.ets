import {clearTrash, db, restoreSage, restoreSite, save, siteLabel, siteName, toast, haptic, accentInk, accentA, cTxt, cTxt2, cTxt3, cSheet, cOverlay, pressScale, pressCurve, SHEET_IN_MS, SHEET_OUT_MS, slideCurve} from '../common/Data';
import { AmberBtn, DeerInput, DragBar, GhostBtn, SheetHead, SiteIcon, sheetSwapTransition } from './Bits';

@Component
export struct TrashSheet {
  onClose: () => void = () => {};
  @StorageLink('rev') rev: number = 0;
  // 固定表头高度：由 onAreaChange 实测，作为滚动内容顶部占位。
  @State headH: number = 110;
  @State sage: boolean = false;
  @State sageInput: string = '';
  @State sageFocus: boolean = false;
  @State downSite: string = '';

  private trashList(): string[] {
    const r: number = this.rev;
    if (r < 0) {
      return [];
    }
    const t: string[] = db().trash ? db().trash : [];
    return t.slice();
  }

  private sageList(): string[] {
    const r: number = this.rev;
    if (r < 0) {
      return [];
    }
    const t: string[] = db().sage ? db().sage : [];
    return t.slice();
  }

  private clearAndHide(): void {
    const n: number = clearTrash();
    if (n <= 0) {
      toast('回收站是空的');
      return;
    }
    // 包裹在 animateTo 里：清空后列表消失、半窗高度变化走平滑动画，不瞬跳。
    this.getUIContext().animateTo({ duration: SHEET_IN_MS, curve: slideCurve() }, () => {
      save();
    });
    haptic('delete');
    toast('已清空 ' + n + ' 个路线 · 仍可用反贤者模式找回');
  }

  private restoreOne(site: string): void {
    // 恢复一条后列表少一行、半窗高度变化同样走平滑动画。
    this.getUIContext().animateTo({ duration: SHEET_IN_MS, curve: slideCurve() }, () => {
      restoreSite(site);
      save();
    });
    haptic('success');
    toast('已恢复 ' + siteLabel(site));
  }

  private openSage(): void {
    if (this.sageList().length === 0) {
      toast('没有可找回的路线');
      return;
    }
    this.sageInput = '';
    this.getUIContext().animateTo({ duration: SHEET_IN_MS, curve: slideCurve() }, () => {
      this.sage = true;
    });
  }

  private normalized(v: string): string {
    return v.replace(/\s+/g, '').replace(/[,，]/g, '，');
  }

  private confess(): void {
    const phrase: string = '我错了，我不该删掉路线';
    if (this.normalized(this.sageInput) !== phrase) {
      toast('还没忏悔到位，请手打：' + phrase);
      haptic('error');
      return;
    }
    const n: number = restoreSage();
    save();
    haptic('success');
    toast(n > 0 ? ('已忏悔 · ' + n + ' 个路线都回来了') : '已忏悔 · 路线都回来了');
    this.sageInput = '';
    this.onClose();
  }

  @Builder
  dragBar() {
    DragBar()
  }

  @Builder
  trashView() {
    Column() {
      Text('回收站')
        .fontSize(23)
        .fontWeight(FontWeight.Bolder)
        .fontColor(cTxt(this.rev))
        .width('100%')
        .margin({ top: 4 })
      Text('左滑删掉的路线会先躺在这里，随时可以恢复；清空后只是隐藏，仍可用反贤者模式找回。')
        .fontSize(12)
        .fontColor(cTxt2(this.rev))
        .width('100%')
        .margin({ top: 4, bottom: 12 })

      if (this.trashList().length === 0) {
        Column() {
          SymbolGlyph($r('sys.symbol.compass'))
            .fontSize(38)
            .fontColor([cTxt3(this.rev)])
          Text('回收站是空的')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor(cTxt(this.rev))
            .margin({ top: 12 })
          Text(this.sageList().length > 0
            ? ('清空的 ' + this.sageList().length + ' 个路线还留在本地，可用反贤者模式找回')
            : '左滑路线可以把它暂时丢进来')
            .fontSize(12)
            .fontColor(cTxt2(this.rev))
            .margin({ top: 3 })
        }
        .width('100%')
        .padding({ top: 48, bottom: 48 })
      } else {
        Column({ space: 8 }) {
          ForEach(this.trashList(), (site: string) => {
            Row({ space: 10 }) {
              SiteIcon({ site: site, label: siteLabel(site) })
              Column() {
                Text(siteLabel(site))
                  .fontSize(14)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(cTxt(this.rev))
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                Text(siteName(site) !== '' ? site : '已删路线')
                  .fontSize(11.5)
                  .fontColor(cTxt2(this.rev))
                  .margin({ top: 2 })
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              Text('恢复')
                .fontSize(12)
                .fontWeight(600)
                .fontColor(accentInk(this.rev))
                .padding({ left: 13, right: 13, top: 7, bottom: 7 })
                .borderRadius(999)
                .backgroundColor(accentA(0.16, this.rev))
                .border({ width: 1, color: accentA(0.45, this.rev) })
                .scale(pressScale(this.downSite === site, true))
                .animation({ curve: pressCurve() })
                .onTouch((e: TouchEvent) => {
                  if (e.type === TouchType.Down) {
                    this.downSite = site;
                  } else if (e.type === TouchType.Up || e.type === TouchType.Cancel) {
                    this.downSite = '';
                  }
                })
                .onClick(() => this.restoreOne(site))
            }
            .width('100%')
            .padding({ left: 11, right: 11, top: 9, bottom: 9 })
            .borderRadius(16)
            .backgroundColor(cOverlay(0.06, this.rev))
            .border({ width: 1, color: cOverlay(0.06, this.rev) })
            .alignItems(VerticalAlign.Center)
          }, (site: string) => 'trash-' + site + '-' + this.rev)
        }
        .width('100%')
      }

      if (this.trashList().length > 0) {
        AmberBtn({ label: '清空回收站', onTap: () => this.clearAndHide() })
          .margin({ top: 16 })
      }
      if (this.sageList().length > 0) {
        AmberBtn({ label: '反贤者模式', onTap: () => this.openSage() })
          .margin({ top: this.trashList().length > 0 ? 10 : 16 })
      }
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  sageView() {
    Column() {
      Text('真心忏悔，路线就还给你')
        .fontSize(22)
        .fontWeight(FontWeight.Bolder)
        .fontColor(cTxt(this.rev))
        .width('100%')
        .margin({ top: 4 })
      Text('被你清空的 ' + this.sageList().length + ' 个路线其实还留在本地，没有真的删掉。\n它们也曾陪你度过一些时刻。请手打下面这句话，悔过之后，路线会全部回到列表。')
        .fontSize(13)
        .fontColor(cOverlay(0.78, this.rev))
        .lineHeight(23)
        .width('100%')
        .margin({ top: 8 })
      Text('我错了，我不该删掉路线')
        .width('100%')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor(cTxt(this.rev))
        .textAlign(TextAlign.Center)
        .padding({ top: 12, bottom: 12, left: 14, right: 14 })
        .borderRadius(16)
        .linearGradient({ angle: 140, colors: [[accentA(0.16, this.rev), 0], [accentA(0.03, this.rev), 1]] })
        .border({ width: 1, color: cOverlay(0.10, this.rev) })
        .margin({ top: 12, bottom: 10 })
      DeerInput({
        value: this.sageInput,
        onChange: (v: string) => {
          this.sageInput = v;
        },
        placeholder: '请手打上面的忏悔语',
        maxLen: 40,
        minH: 48,
        fs: 15,
        padH: 14
      })
      AmberBtn({ label: '诚心忏悔 · 把路线还回来', onTap: () => this.confess() })
        .margin({ top: 14 })
      GhostBtn({ label: '再想想', onTap: () => {
        this.getUIContext().animateTo({ duration: SHEET_OUT_MS, curve: slideCurve() }, () => {
          this.sage = false;
        });
        this.sageInput = '';
      } })
        .margin({ top: 10 })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      Scroll() {
        Column() {
          Column().height(this.headH)
          // 回收站 ↔ 反贤者模式：与其它半窗一致的衔接动画（旧视图淡出微上移、新视图自下淡入）。
          if (this.sage) {
            Column() {
              this.sageView()
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
            .transition(sheetSwapTransition())
          } else {
            Column() {
              this.trashView()
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
            .transition(sheetSwapTransition())
          }
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding({ left: 18, right: 18, bottom: 26 })
      }
      .width('100%')
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.None)

      Column() {
        this.dragBar()
        if (this.sage) {
          Column() {
            SheetHead({
              kicker: 'ANTI-SAGE MODE · 反贤者模式',
              onClose: () => this.onClose()
            })
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .transition(sheetSwapTransition())
        } else {
          Column() {
            SheetHead({
              kicker: 'TRASH · 回收站',
              onClose: () => this.onClose()
            })
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .transition(sheetSwapTransition())
        }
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
    .constraintSize({ maxHeight: '86%' })
    .backgroundColor(cSheet(this.rev))
    .borderRadius({ topLeft: 32, topRight: 32 })
    .clip(true)
  }
}
