import {C_DANGER, SiteStat, db, deleteSite, fmtHM, fmtWhen, save, siteAppId, siteAppName, siteStats, toast, vibrate, haptic, accent, accentInk, accentSoft, accentA, cCard, cCardDown, cTxt, cTxt2, cTxt3, cOverlay, pressScale, pressCurve} from '../common/Data';
import { SiteIcon } from './Bits';

@Component
struct SiteRow {
  @StorageLink('rev') rev: number = 0;
  @Prop item: SiteStat = { site: '', name: '', count: 0, last: 0 };
  @Prop index: number = 0;
  @Prop appId: string = '';
  @Prop appName: string = '';
  @Prop @Watch('onOpenChange') openSite: string = '';
  @Prop @Watch('onOpenChange') openEdit: string = '';
  onOpenRow: (site: string) => void = (site: string) => {};
  onOpenEditRow: (site: string) => void = (site: string) => {};
  onCloseRow: () => void = () => {};
  onOpenSite: (site: string) => void = (site: string) => {};
  onLaunchApp: (site: string) => void = (site: string) => {};
  onDelete: (site: string) => void = (site: string) => {};
  onEdit: (site: string) => void = (site: string) => {};
  @State downTag: boolean = false;
  // 卡片按下变色（同日志卡片）。
  @State downCard: boolean = false;
  @State x: number = 0;
  @State dragging: boolean = false;
  // 二次滑动到位时给图标一点反馈：对应按钮放大 + 图标左右摆动。
  @State armedView: number = 0;
  @State editRot: number = 0;
  @State delRot: number = 0;
  private startBase: number = 0;
  private armed: number = 0;

  onOpenChange(): void {
    // 手势进行中不回弹，避免与拖动打架造成双次滑动。
    if (this.dragging) {
      return;
    }
    this.armedView = 0;
    this.x = this.openSite === this.item.site ? -76 : (this.openEdit === this.item.site ? 76 : 0);
  }

  // 图标摆动：来回 4 次后回正（dir > 0 摆动编辑，dir < 0 摆动删除）。
  private wiggle(dir: number, step: number): void {
    if (step <= 0) {
      this.getUIContext().animateTo({ duration: 80, curve: Curve.EaseOut }, () => {
        if (dir > 0) {
          this.editRot = 0;
        } else {
          this.delRot = 0;
        }
      });
      return;
    }
    const target: number = step % 2 === 0 ? -12 : 12;
    this.getUIContext().animateTo({ duration: 65, curve: Curve.EaseInOut, onFinish: () => this.wiggle(dir, step - 1) }, () => {
      if (dir > 0) {
        this.editRot = target;
      } else {
        this.delRot = target;
      }
    });
  }

  // 超过展开位置后越拉越沉，最多再拉出 18vp，避免「撞墙」的生硬阻尼。
  private rubber(raw: number): number {
    const open: number = 76;
    const over: number = 18;
    if (raw < -open) {
      return -open - Math.min(over, (-open - raw) * 0.28);
    }
    if (raw > open) {
      return open + Math.min(over, (raw - open) * 0.28);
    }
    return raw;
  }

  private subText(): string {
    if (this.item.count === 0) {
      return '已添加';
    }
    return this.item.count + ' 次 · 最近 ' + fmtWhen(this.item.last) + ' ' + fmtHM(this.item.last);
  }

  private titleText(): string {
    return this.item.name !== '' ? this.item.name : this.item.site;
  }

  private lineText(): string {
    const sub: string = this.subText();
    return this.item.name !== '' ? (this.item.site + ' · ' + sub) : sub;
  }

  build() {
    Stack({ alignContent: Alignment.End }) {
      Column({ space: 1 }) {
        SymbolGlyph($r('sys.symbol.square_and_pencil'))
          .fontSize(18)
          .fontColor(['#FFFFFF'])
          .rotate({ angle: this.editRot })
          .animation({ duration: 60, curve: Curve.EaseInOut })
        Text('编辑')
          .fontSize(10)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
      }
      .width(52)
      .height(52)
      .justifyContent(FlexAlign.Center)
      .borderRadius(26)
      .backgroundColor('#FF9F0A')
      .scale({ x: this.armedView === 1 ? 1.14 : 1, y: this.armedView === 1 ? 1.14 : 1 })
      .animation({ duration: 180, curve: Curve.EaseOut })
      .position({ left: 12, top: 5 })
      .onClick(() => this.onEdit(this.item.site))

      Column({ space: 1 }) {
        SymbolGlyph($r('sys.symbol.trash_fill'))
          .fontSize(18)
          .fontColor(['#FFFFFF'])
          .rotate({ angle: this.delRot })
          .animation({ duration: 60, curve: Curve.EaseInOut })
        Text('删除')
          .fontSize(10)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
      }
      .width(52)
      .height(52)
      .justifyContent(FlexAlign.Center)
      .borderRadius(26)
      .backgroundColor(C_DANGER)
      .scale({ x: this.armedView === -1 ? 1.14 : 1, y: this.armedView === -1 ? 1.14 : 1 })
      .animation({ duration: 180, curve: Curve.EaseOut })
      .margin({ right: 12 })
      .onClick(() => this.onDelete(this.item.site))

      Row() {
        Row({ space: 10 }) {
          Stack() {
            Text(String(this.index + 1))
              .fontSize(11)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
          }
          .width(24)
          .height(24)
          .borderRadius(12)
          .linearGradient({ angle: 150, colors: [[accentSoft(this.rev), 0], [accent(this.rev), 1]] })

          SiteIcon({ site: this.item.site, label: this.titleText() })

          Column() {
            Text(this.titleText())
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor(cTxt(this.rev))
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
            Text(this.lineText())
              .fontSize(11.5)
              .fontColor(cTxt2(this.rev))
              .margin({ top: 2 })
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
        }
        .layoutWeight(1)
        .height('100%')
        .alignItems(VerticalAlign.Center)
        .onClick(() => {
          if (this.openSite === this.item.site || this.openEdit === this.item.site || this.x !== 0) {
            this.onCloseRow();
            return;
          }
          this.onOpenSite(this.item.site);
        })
        .onTouch((ev: TouchEvent) => {
          if (ev.type === TouchType.Down) {
            this.downCard = true;
          } else if (ev.type === TouchType.Up || ev.type === TouchType.Cancel) {
            this.downCard = false;
          }
        })

        if (this.appId !== '') {
          Row({ space: 3 }) {
            SymbolGlyph($r('sys.symbol.airplane'))
              .fontSize(11)
              .fontColor([accentInk(this.rev)])
            Text(this.appName !== '' ? this.appName : this.appId)
              .fontSize(10.5)
              .fontWeight(FontWeight.Medium)
              .fontColor(accentInk(this.rev))
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .constraintSize({ maxWidth: 54 })
          }
          .padding({ left: 8, right: 8, top: 6, bottom: 6 })
          .borderRadius(999)
          .backgroundColor(this.downTag ? accentA(0.30, this.rev) : accentA(0.16, this.rev))
          .border({ width: 1, color: accentA(0.4, this.rev) })
          .alignItems(VerticalAlign.Center)
          .margin({ left: 6 })
          .scale(pressScale(this.downTag, true))
          .animation({ curve: pressCurve() })
          .onTouch((e: TouchEvent) => {
            if (e.type === TouchType.Down) {
              this.downTag = true;
            } else if (e.type === TouchType.Up || e.type === TouchType.Cancel) {
              this.downTag = false;
            }
          })
          .onClick(() => this.onLaunchApp(this.item.site))
        }
      }
      .width('100%')
      .height('100%')
      .padding({ left: 12, right: 12 })
      .borderRadius(16)
      .backgroundColor(this.downCard ? cCardDown(this.rev) : cCard(this.rev))
      .border({ width: 1, color: cOverlay(0.06, this.rev) })
      .alignItems(VerticalAlign.Center)
      .translate({ x: this.x })
      // 拖动时关闭动画跟手，松手回弹时才启用 180ms 缓动。
      .animation({ duration: this.dragging ? 0 : 180, curve: Curve.EaseOut })
    }
    .width('100%')
    .height(62)
    .borderRadius(16)
    .clip(true)
    .priorityGesture(
      PanGesture({ direction: PanDirection.Horizontal, distance: 8 })
        .onActionStart(() => {
          this.dragging = true;
          this.downCard = false;
          this.startBase = this.openSite === this.item.site ? -76 : (this.openEdit === this.item.site ? 76 : 0);
          this.armed = 0;
          this.armedView = 0;
        })
        .onActionUpdate((e: GestureEvent) => {
          const armedNow: number = this.startBase < 0 && e.offsetX < -26 ? -1
            : (this.startBase > 0 && e.offsetX > 26 ? 1 : 0);
          if (armedNow !== this.armed) {
            if (armedNow !== 0) {
              haptic('armed');
              // 再次滑到位：按钮放大并摆一下图标。
              this.armedView = armedNow;
              this.wiggle(armedNow, 4);
            } else {
              this.armedView = 0;
            }
          }
          this.armed = armedNow;
          // 同一时刻只允许一个方向展开：已展开删除时只能继续往左，已展开编辑时只能继续往右，避免左右抢手势。
          let v: number = this.rubber(this.startBase + e.offsetX);
          if (this.startBase < 0) {
            v = Math.min(0, v);
          } else if (this.startBase > 0) {
            v = Math.max(0, v);
          }
          this.x = v;
        })
        .onActionEnd(() => {
          this.dragging = false;
          this.armedView = 0;
          if (this.armed !== 0) {
            const dir: number = this.armed;
            this.armed = 0;
            this.x = 0;
            this.onCloseRow();
            if (dir < 0) {
              this.onDelete(this.item.site);
            } else {
              this.onEdit(this.item.site);
            }
            return;
          }
          if (this.x <= -40) {
            this.x = -76;
            this.onOpenRow(this.item.site);
          } else if (this.x >= 40) {
            this.x = 76;
            this.onOpenEditRow(this.item.site);
          } else {
            this.x = 0;
            this.onCloseRow();
          }
        })
        .onActionCancel(() => {
          this.dragging = false;
          this.armed = 0;
          this.armedView = 0;
          this.x = this.openSite === this.item.site ? -76 : (this.openEdit === this.item.site ? 76 : 0);
        })
    )
  }
}

@Component
export struct SitesView {
  @StorageLink('rev') rev: number = 0;
  @StorageLink('safeTop') safeTop: number = 0;
  @State openSiteKey: string = '';
  @State openEditKey: string = '';
  @State downTrash: boolean = false;
  @State fabDown: boolean = false;
  onOpenSite: (site: string, title: string, sub: string) => void =
    (site: string, title: string, sub: string) => {};
  onLaunchApp: (site: string) => void = (site: string) => {};
  onOpenTrash: () => void = () => {};
  onAddSite: () => void = () => {};
  onEditSite: (site: string) => void = (site: string) => {};

  private list(): SiteStat[] {
    const r: number = this.rev;
    return r < 0 ? [] : siteStats();
  }

  private trashCount(): number {
    const r: number = this.rev;
    return r < 0 ? 0 : ((db().trash ? db().trash.length : 0));
  }

  private deleteOne(site: string): void {
    deleteSite(site);
    save();
    this.openSiteKey = '';
    this.openEditKey = '';
    haptic('delete');
    toast('已移到回收站');
  }

  private editOne(site: string): void {
    this.openSiteKey = '';
    this.openEditKey = '';
    this.onEditSite(site);
  }

  build() {
    Stack({ alignContent: Alignment.BottomEnd }) {
      Scroll() {
        Column() {
          Row() {
            Column() {
              Text('DESTINATIONS · ' + this.list().length + ' 个')
                .fontSize(11)
                .fontWeight(FontWeight.Bold)
                .fontColor(accentInk(this.rev))
                .letterSpacing(1.1)
              Text('起飞路线')
                .fontSize(33)
                .fontWeight(FontWeight.Bolder)
                .fontColor(cTxt(this.rev))
                .margin({ top: 5 })
            }
            .alignItems(HorizontalAlign.Start)

            Blank()

            Row({ space: 4 }) {
              SymbolGlyph($r('sys.symbol.trash_fill'))
                .fontSize(13)
                .fontColor([cTxt2(this.rev)])
              Text('回收站')
                .fontSize(11.5)
                .fontWeight(FontWeight.Medium)
                .fontColor(cTxt2(this.rev))
              Text(String(this.trashCount()))
                .fontSize(10.5)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.trashCount() > 0 ? cTxt(this.rev) : cTxt2(this.rev))
                .padding({ left: 5, right: 5, top: 1, bottom: 1 })
                .borderRadius(999)
                .backgroundColor(this.trashCount() > 0 ? accentA(0.55, this.rev) : cOverlay(0.14, this.rev))
            }
            .padding({ left: 10, right: 10, top: 6, bottom: 6 })
            .borderRadius(999)
            .backgroundColor(cOverlay(0.08, this.rev))
            .border({ width: 1, color: cOverlay(0.07, this.rev) })
            .alignItems(VerticalAlign.Center)
            .margin({ bottom: 4 })
            .scale(pressScale(this.downTrash, true))
            .animation({ curve: pressCurve() })
            .onTouch((e: TouchEvent) => {
              if (e.type === TouchType.Down) {
                this.downTrash = true;
              } else if (e.type === TouchType.Up || e.type === TouchType.Cancel) {
                this.downTrash = false;
              }
            })
            .onClick(() => this.onOpenTrash())
          }
          .width('100%')
          .alignItems(VerticalAlign.Bottom)
          .margin({ bottom: 18 })

          if (this.list().length === 0) {
            Column() {
              SymbolGlyph($r('sys.symbol.compass'))
                .fontSize(38)
                .fontColor([cTxt3(this.rev)])
              Text('还没有起飞路线')
                .fontSize(16)
                .fontColor(cTxt(this.rev))
                .margin({ top: 14 })
              Text('点右下角 ＋ 收藏一个网站')
                .fontSize(12.5)
                .fontColor(cTxt2(this.rev))
                .margin({ top: 4 })
            }
            .width('100%')
            .padding({ top: 70, bottom: 70 })
          } else {
            Column({ space: 8 }) {
              ForEach(this.list(), (item: SiteStat, index: number) => {
                SiteRow({
                  item: item,
                  index: index,
                  appId: siteAppId(item.site),
                  appName: siteAppName(item.site),
                  openSite: this.openSiteKey,
                  openEdit: this.openEditKey,
                  onOpenRow: (site: string) => {
                    this.openEditKey = '';
                    this.openSiteKey = site;
                  },
                  onOpenEditRow: (site: string) => {
                    this.openSiteKey = '';
                    this.openEditKey = site;
                  },
                  onCloseRow: () => {
                    this.openSiteKey = '';
                    this.openEditKey = '';
                  },
                  onOpenSite: (site: string) => {
                    this.onOpenSite(site, item.name !== '' ? item.name : site, item.site);
                  },
                  onLaunchApp: (site: string) => {
                    this.onLaunchApp(site);
                  },
                  onDelete: (site: string) => this.deleteOne(site),
                  onEdit: (site: string) => this.editOne(site)
                })
              }, (item: SiteStat) => 'site-' + this.rev + '-' + item.site + '-' + item.count + '-' + item.last + '-' + siteAppId(item.site) + '-' + siteAppName(item.site))
            }
            .width('100%')
          }
        }
        .width('100%')
        .padding({ left: 18, right: 18, top: 18 + this.safeTop, bottom: 110 })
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
      .linearGradient({ angle: 135, colors: [[accentSoft(this.rev), 0], [accent(this.rev), 1]] })
      .shadow({ radius: 22, color: accentA(0.5, this.rev), offsetY: 12 })
      .margin({ right: 20, bottom: 96 })
      .scale(pressScale(this.fabDown, true))
      .animation({ curve: pressCurve() })
      .onTouch((e: TouchEvent) => {
        if (e.type === TouchType.Down) {
          this.fabDown = true;
        } else if (e.type === TouchType.Up || e.type === TouchType.Cancel) {
          this.fabDown = false;
        }
      })
      .onClick(() => {
        this.onAddSite();
      })
    }
    .width('100%')
    .height('100%')
  }
}
