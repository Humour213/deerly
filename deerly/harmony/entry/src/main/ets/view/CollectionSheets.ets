import {DEST_ART, DEST_ART_DAY, DestinationStat, Entry, GrowthLevel, GROWTH_LEVELS, SHEET_IN_MS, SHEET_OUT_MS, WeeklyChallenge, db, destinationStats, entriesWithPhotos, fmtWhen, growthInfo, isDay, levelArt, palette, slideCurve, tileStops, weeklyChallenges, accent, accentInk, accentA, cOnArt, cShadow, cTxt, cTxt2, cTxt3, cCard, cSheet, cOverlay, pressScale, pressCurve} from '../common/Data';
import { AmberBtn, SheetHead, sheetSwapTransition } from './Bits';

@Component
export struct GrowthSheet {
  @StorageLink('rev') rev: number = 0;
  // 固定表头高度：由 onAreaChange 实测，作为滚动内容顶部占位。
  @State headH: number = 110;
  onClose: () => void = () => {};
  @State level: number = 1;
  @State name: string = '鹿之气';
  @State pct: number = 0;
  @State nextAt: number = 3;
  @State nextName: string = '';
  @State quote: string = '';
  @State days: number = 0;
  @State hours: number = 0;
  @State total: number = 0;
  @State showLevels: boolean = false;
  @State levels: GrowthLevel[] = [];
  // 点开的等级大图（0 = 未打开）。
  @State peekLevel: number = 0;
  @State downKey: string = '';
  private scroller: Scroller = new Scroller();

  aboutToAppear(): void {
    this.levels = GROWTH_LEVELS;
    const g = growthInfo();
    this.level = g.level;
    this.name = g.name;
    this.pct = g.pct;
    this.nextAt = g.nextAt;
    this.nextName = g.nextName;
    this.quote = g.quote;
    this.days = g.days;
    this.total = db().entries.length;
    let mins = 0;
    db().entries.forEach((e: Entry) => { mins += e.dur || 0; });
    this.hours = Math.round(mins / 60);
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      Scroll(this.scroller) {
        Column() {
          // 表头浮在滚动内容之上，用等高占位把正文顶到表头下方（高度由表头 onAreaChange 实测）。
          Column().height(this.headH)
          // 半窗内视图切换：旧视图淡出微上移、新视图自下淡入（sheetSwapTransition）。
          if (this.peekLevel > 0) {
            Column() {
              this.peekView()
            }.width('100%').alignItems(HorizontalAlign.Start).transition(sheetSwapTransition())
          } else if (this.showLevels) {
            Column() {
              this.levelsView()
            }.width('100%').alignItems(HorizontalAlign.Start).transition(sheetSwapTransition())
          } else {
            Column() {
              this.mainView()
            }.width('100%').alignItems(HorizontalAlign.Start).transition(sheetSwapTransition())
          }
        }.width('100%').alignItems(HorizontalAlign.Start)
        .padding({ left: 18, right: 18, bottom: 26 })
      }
      .width('100%').scrollBar(BarState.Off).edgeEffect(EdgeEffect.None)

      Column() {
        if (this.peekLevel > 0) {
          Column() {
            this.peekHead()
          }.width('100%').alignItems(HorizontalAlign.Start).transition(sheetSwapTransition())
        } else if (this.showLevels) {
          Column() {
            this.levelsHead()
          }.width('100%').alignItems(HorizontalAlign.Start).transition(sheetSwapTransition())
        } else {
          Column() {
            this.mainHead()
          }.width('100%').alignItems(HorizontalAlign.Start).transition(sheetSwapTransition())
        }
      }
      .width('100%').alignItems(HorizontalAlign.Start).padding({ left: 18, right: 18, top: 12, bottom: 18 })
      .backgroundColor(cSheet(this.rev))
      .onAreaChange((oldV: Area, newV: Area) => {
        const h: string = newV.height.toString();
        this.headH = parseFloat(h);
      })
    }
    .width('100%').constraintSize({ maxHeight: '92%' })
    .backgroundColor(cSheet(this.rev)).borderRadius({ topLeft: 32, topRight: 32 }).clip(true)
  }

  @Builder
  mainHead() {
    SheetHead({ kicker: 'ANTLER GROWTH', onHelp: () => { this.openLevels(); } })
    Text('鹿角成长').fontSize(23).fontWeight(FontWeight.Bold).fontColor(cTxt(this.rev)).width('100%').margin({ top: 4 })
  }

  @Builder
  levelsHead() {
    SheetHead({ kicker: 'LEVEL GUIDE · ' + this.level + ' / ' + this.levels.length, onClose: () => { this.closeLevels(); } })
    Text('等级总览').fontSize(23).fontWeight(FontWeight.Bold).fontColor(cTxt(this.rev)).width('100%').margin({ top: 4 })
  }

  @Builder
  peekHead() {
    SheetHead({ kicker: 'LV.' + this.peekLevel + ' / ' + this.levels.length, onClose: () => { this.closePeek(); } })
  }

  @Builder
  mainView() {

    Row({ space: 16 }) {
      Stack({ alignContent: Alignment.Center }) {
        Image(levelArt(this.level, isDay(this.rev)))
          .width(50).height(50).objectFit(ImageFit.Contain)
      }
      .width(62).height(62).borderRadius(18)
      .linearGradient({ angle: 150, colors: tileStops(this.rev) })
      .shadow({ radius: 18, color: cShadow(0.55, this.rev), offsetY: 10 })

      Column() {
        Text('LV.' + this.level + ' · 共 11 阶').fontSize(10).fontWeight(FontWeight.Bold).fontColor(accentInk(this.rev)).letterSpacing(1.2)
        Text(this.name).fontSize(25).fontWeight(FontWeight.Bold).fontColor(cTxt(this.rev)).margin({ top: 2 })
        Text('“' + this.quote + '”')
          .fontSize(12).lineHeight(18).fontColor(accentInk(this.rev)).margin({ top: 6 })
        Text(this.nextAt > this.days ? ('再起飞 ' + (this.nextAt - this.days) + ' 天，晋升' + this.nextName) : '已登临鹿帝')
          .fontSize(12).fontColor(cTxt2(this.rev)).margin({ top: 6 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%').padding(18).borderRadius(22)
    .backgroundColor(cCard(this.rev))
    .linearGradient({ angle: 135, colors: [['rgba(52,199,89,0.12)', 0], ['rgba(255,204,0,0.06)', 1]] })
    .border({ width: 1, color: cOverlay(0.08, this.rev) })

    Row() {
      this.growthStat(String(this.days), '起飞天数')
      this.growthStat(String(this.hours), '累计小时')
      this.growthStat(String(this.total), '总记录')
    }
    .width('100%').margin({ top: 14 }).padding({ top: 16, bottom: 16 })
    .borderRadius(22).backgroundColor(cCard(this.rev)).border({ width: 1, color: cOverlay(0.06, this.rev) })

    Column() {
      Row() {
        Text('成长进度').fontSize(14).fontWeight(FontWeight.Medium).fontColor(cTxt(this.rev))
        Blank()
        Text(this.pct + '%').fontSize(12).fontColor(cTxt2(this.rev))
      }.width('100%')
      Stack({ alignContent: Alignment.Start }) {
        Column().width('100%').height(7).borderRadius(999).backgroundColor(cOverlay(0.10, this.rev))
        Column().width(this.pct + '%').height(7).borderRadius(999)
          .linearGradient({ angle: 90, colors: [[accent(this.rev), 0], [accentInk(this.rev), 1]] })
      }.width('100%').height(7).margin({ top: 12 })
    }
    .width('100%').padding(16).margin({ top: 14 }).borderRadius(20).backgroundColor(cCard(this.rev))

    AmberBtn({ label: '完成', onTap: () => this.onClose() })
      .margin({ top: 14 })
  }

  @Builder
  levelsView() {
    Text('按累计起飞天数晋升，点击任意等级可查看大图').fontSize(12).fontColor(cTxt2(this.rev)).width('100%').margin({ top: 4, bottom: 14 })

    ForEach(this.levels, (l: GrowthLevel) => {
      Row() {
        Stack({ alignContent: Alignment.Center }) {
          Image(levelArt(l.level, isDay(this.rev)))
            .width(28).height(28).objectFit(ImageFit.Contain)
        }
        .width(34).height(34).borderRadius(10)
        .linearGradient({ angle: 150, colors: tileStops(this.rev) })
        .margin({ top: 1 })

        Column() {
          Row() {
            Text(l.name)
              .fontSize(15).fontWeight(FontWeight.Bold)
              .fontColor(l.at <= this.days ? cTxt(this.rev) : cTxt3(this.rev))
            if (l.level === this.level) {
              Text('当前')
                .fontSize(9.5).fontWeight(FontWeight.Bold).fontColor(accentInk(this.rev))
                .padding({ left: 6, right: 6, top: 2, bottom: 2 }).borderRadius(999)
                .backgroundColor(accentA(0.16, this.rev)).margin({ left: 6 })
            }
            Blank()
            Text(l.at <= this.days ? (l.at + ' 天') : ('需 ' + l.at + ' 天'))
              .fontSize(11).fontColor(l.at <= this.days ? cTxt2(this.rev) : cTxt3(this.rev))
          }.width('100%').alignItems(VerticalAlign.Center)
          Text('“' + l.quote + '”')
            .fontSize(11.5).lineHeight(17)
            .fontColor(l.at <= this.days ? cTxt2(this.rev) : cTxt3(this.rev))
            .margin({ top: 4 }).width('100%')
        }
        .layoutWeight(1).alignItems(HorizontalAlign.Start).margin({ left: 10 })
      }
      .width('100%').alignItems(VerticalAlign.Top).padding(12).borderRadius(16)
      .backgroundColor(l.level === this.level ? accentA(0.10, this.rev) : cCard(this.rev))
      .border({ width: 1, color: l.level === this.level ? accentA(0.35, this.rev) : cOverlay(0.05, this.rev) })
      .opacity(l.at <= this.days ? 1 : 0.62)
      .margin({ bottom: 8 })
      .scale(pressScale(this.downKey === ('lv' + l.level)))
      .animation({ curve: pressCurve() })
      .onTouch((e: TouchEvent) => {
        if (e.type === TouchType.Down) {
          this.downKey = ('lv' + l.level);
        } else if (e.type === TouchType.Up || e.type === TouchType.Cancel) {
          this.downKey = '';
        }
      })
      .onClick(() => {
        this.openPeek(l.level);
      })
    }, (l: GrowthLevel) => 'lv' + l.level)

    AmberBtn({ label: '返回', onTap: () => { this.closeLevels(); } })
      .margin({ top: 6 })
  }

  private openLevels(): void {
    this.getUIContext().animateTo({ duration: SHEET_IN_MS, curve: slideCurve() }, () => {
      this.showLevels = true;
    });
  }

  private closeLevels(): void {
    this.getUIContext().animateTo({ duration: SHEET_OUT_MS, curve: slideCurve() }, () => {
      this.showLevels = false;
    });
  }

  private openPeek(level: number): void {
    this.getUIContext().animateTo({ duration: SHEET_IN_MS, curve: slideCurve() }, () => {
      this.peekLevel = level;
    });
    this.scrollTop();
  }

  private closePeek(): void {
    this.getUIContext().animateTo({ duration: SHEET_OUT_MS, curve: slideCurve() }, () => {
      this.peekLevel = 0;
    });
    this.scrollTop();
  }

  private scrollTop(): void {
    setTimeout(() => {
      try {
        this.scroller.scrollEdge(Edge.Top);
      } catch (err) {
      }
    }, 0);
  }

  private peekItem(): GrowthLevel {
    for (let i = 0; i < this.levels.length; i++) {
      if (this.levels[i].level === this.peekLevel) {
        return this.levels[i];
      }
    }
    return this.levels[0];
  }

  @Builder
  peekView() {
    Column() {
      Stack({ alignContent: Alignment.Center }) {
        Image(levelArt(this.peekItem().level, isDay(this.rev)))
          .width(184).height(184).objectFit(ImageFit.Contain)
      }
      .width(228).height(228).borderRadius(46)
      .linearGradient({ angle: 150, colors: tileStops(this.rev) })
      .shadow({ radius: 22, color: cShadow(0.55, this.rev), offsetY: 12 })
      .opacity(this.peekItem().at <= this.days ? 1 : 0.72)
      .margin({ top: 16 })

      Text(this.peekItem().level === this.level ? '当前等级' : (this.peekItem().at <= this.days ? '已解锁' : '尚未解锁'))
        .fontSize(10).fontWeight(FontWeight.Bold)
        .fontColor(this.peekItem().at <= this.days ? accentInk(this.rev) : cTxt3(this.rev))
        .letterSpacing(1)
        .padding({ left: 10, right: 10, top: 4, bottom: 4 })
        .borderRadius(999)
        .backgroundColor(this.peekItem().at <= this.days ? accentA(0.16, this.rev) : cOverlay(0.06, this.rev))
        .margin({ top: 18 })

      Text(this.peekItem().name)
        .fontSize(26).fontWeight(FontWeight.Bold)
        .fontColor(this.peekItem().at <= this.days ? cTxt(this.rev) : cTxt3(this.rev))
        .margin({ top: 10 })

      Text('“' + this.peekItem().quote + '”')
        .fontSize(13).lineHeight(20).textAlign(TextAlign.Center)
        .fontColor(this.peekItem().at <= this.days ? accentInk(this.rev) : cTxt2(this.rev))
        .margin({ top: 8 })

      Text(this.peekItem().at <= 0 ? '起点等级' : (this.peekItem().at <= this.days ? ('累计起飞 ' + this.peekItem().at + ' 天解锁') : ('累计起飞 ' + this.peekItem().at + ' 天解锁 · 还差 ' + (this.peekItem().at - this.days) + ' 天')))
        .fontSize(12).fontColor(cTxt2(this.rev)).margin({ top: 10 })

      AmberBtn({ label: '返回', onTap: () => { this.closePeek(); } })
        .margin({ top: 18 })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  growthStat(value: string, label: string) {
    Column() {
      Text(value).fontSize(27).fontWeight(FontWeight.Bold).fontColor(cTxt(this.rev))
      Text(label).fontSize(11.5).fontColor(cTxt2(this.rev)).margin({ top: 3 })
    }.layoutWeight(1).alignItems(HorizontalAlign.Center)
  }
}

@Component
export struct GallerySheet {
  @StorageLink('rev') rev: number = 0;
  // 固定表头高度：由 onAreaChange 实测，作为滚动内容顶部占位。
  @State headH: number = 110;
  onClose: () => void = () => {};
  onOpenEntry: (id: string) => void = () => {};
  @State items: Entry[] = [];
  @State downKey: string = '';

  aboutToAppear(): void { this.items = entriesWithPhotos(); }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      Scroll() {
        Column() {
          // 表头浮在滚动内容之上，用等高占位把正文顶到表头下方（高度由表头 onAreaChange 实测）。
          Column().height(this.headH)
          if (this.items.length === 0) {
            Column() {
              SymbolGlyph($r('sys.symbol.picture')).fontSize(40).fontColor([cTxt3(this.rev)])
            }.width('100%').padding({ top: 56, bottom: 56 })
          } else {
            Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
              ForEach(this.items, (e: Entry) => {
                Stack({ alignContent: Alignment.BottomStart }) {
                  Image('file://' + e.img)
                    .width('100%')
                    .aspectRatio(1)
                    .objectFit(ImageFit.Cover)
                    .backgroundColor(cCard(this.rev))
                  Text(fmtWhen(e.ts))
                    .fontSize(10).fontColor('#FFFFFF')
                    .padding({ left: 8, right: 8, top: 3, bottom: 3 })
                    .borderRadius(999)
                    .backgroundColor('rgba(0,0,0,0.55)')
                    .margin({ left: 8, bottom: 8 })
                }
                .width('48.5%').margin({ bottom: 10 }).borderRadius(18).clip(true)
                .border({ width: 1, color: cOverlay(0.07, this.rev) })
                .scale(pressScale(this.downKey === e.id, true))
                .animation({ curve: pressCurve() })
                .onTouch((ev: TouchEvent) => {
                  if (ev.type === TouchType.Down) {
                    this.downKey = e.id;
                  } else if (ev.type === TouchType.Up || ev.type === TouchType.Cancel) {
                    this.downKey = '';
                  }
                })
                .onClick(() => this.onOpenEntry(e.id))
              }, (e: Entry) => e.id)
            }.width('100%')
          }
          AmberBtn({ label: '完成', onTap: () => this.onClose() })
            .margin({ top: 4 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding({ left: 18, right: 18, bottom: 26 })
      }
      .width('100%')
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.None)

      Column() {
        SheetHead({ kicker: 'PHOTO MEMORIES' })
        Text('鹿相册').fontSize(23).fontWeight(FontWeight.Bold).fontColor(cTxt(this.rev)).width('100%').margin({ top: 4 })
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
  }
}

@Component
export struct DestinationsSheet {
  @StorageLink('rev') rev: number = 0;
  // 固定表头高度：由 onAreaChange 实测，作为滚动内容顶部占位。
  @State headH: number = 110;
  onClose: () => void = () => {};
  onOpenEntry: (id: string) => void = () => {};
  @State items: DestinationStat[] = [];
  @State downKey: string = '';

  aboutToAppear(): void { this.items = destinationStats(); }

  private colors(i: number): Array<[string, number]> {
    const list: Array<Array<[string, number]>> = isDay(this.rev) ? DEST_ART_DAY : DEST_ART;
    return list[i % list.length];
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      Scroll() {
        Column() {
          // 表头浮在滚动内容之上，用等高占位把正文顶到表头下方（高度由表头 onAreaChange 实测）。
          Column().height(this.headH)
          if (this.items.length === 0) {
            Column() {
              SymbolGlyph($r('sys.symbol.airplane')).fontSize(40).fontColor([cTxt3(this.rev)])
            }.width('100%').padding({ top: 56, bottom: 56 })
          } else {
            Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
              ForEach(this.items, (d: DestinationStat, i: number) => {
                Column() {
                  Text('→').fontSize(20).fontColor(cOverlay(0.60, this.rev))
                  Text(d.name).fontSize(16).fontWeight(FontWeight.Bold).fontColor(cTxt(this.rev)).margin({ top: 5 }).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
                  Text(d.count + ' 次').fontSize(11).fontColor(cOverlay(0.62, this.rev)).margin({ top: 2 })
                }.width('48.5%').height(112).padding(14).borderRadius(18).justifyContent(FlexAlign.End).alignItems(HorizontalAlign.Start)
                .linearGradient({ angle: 155, colors: this.colors(i) })
                .border({ width: 1, color: cOverlay(0.08, this.rev) }).margin({ bottom: 10 })
                .scale(pressScale(this.downKey === d.id, true))
                .animation({ curve: pressCurve() })
                .onTouch((e: TouchEvent) => {
                  if (e.type === TouchType.Down) {
                    this.downKey = d.id;
                  } else if (e.type === TouchType.Up || e.type === TouchType.Cancel) {
                    this.downKey = '';
                  }
                })
                .onClick(() => this.onOpenEntry(d.id))
              }, (d: DestinationStat) => d.name)
            }.width('100%')
          }
          AmberBtn({ label: '完成', onTap: () => this.onClose() })
            .margin({ top: 4 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding({ left: 18, right: 18, bottom: 26 })
      }
      .width('100%')
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.None)

      Column() {
        SheetHead({ kicker: 'DESTINATION COLLECTION' })
        Text('目的地收集').fontSize(23).fontWeight(FontWeight.Bold).fontColor(cTxt(this.rev)).width('100%').margin({ top: 4 })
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
  }
}

@Component
export struct ChallengesSheet {
  @StorageLink('rev') rev: number = 0;
  // 固定表头高度：由 onAreaChange 实测，作为滚动内容顶部占位。
  @State headH: number = 110;
  onClose: () => void = () => {};
  @State items: WeeklyChallenge[] = [];

  aboutToAppear(): void { this.items = weeklyChallenges(); }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      Scroll() {
        Column() {
          // 表头浮在滚动内容之上，用等高占位把正文顶到表头下方（高度由表头 onAreaChange 实测）。
          Column().height(this.headH)
          Column({ space: 10 }) {
            ForEach(this.items, (c: WeeklyChallenge) => {
              Column() {
                Row() {
                  Text(c.name).fontSize(14).fontWeight(FontWeight.Medium).fontColor(cTxt(this.rev))
                  Blank()
                  Text(c.value + ' / ' + c.target).fontSize(12).fontColor(cTxt2(this.rev))
                }.width('100%')
                Stack({ alignContent: Alignment.Start }) {
                  Column().width('100%').height(7).borderRadius(999).backgroundColor(cOverlay(0.10, this.rev))
                  Column().width(c.pct + '%').height(7).borderRadius(999)
                    .linearGradient({ angle: 90, colors: c.done ? (isDay(this.rev) ? [['#248A3D', 0], ['#34C759', 1]] : [['#30D158', 0], ['#5BE38C', 1]]) : [[accent(this.rev), 0], [accentInk(this.rev), 1]] })
                }.width('100%').height(7).margin({ top: 10 })
              }.width('100%').padding(14).borderRadius(18).backgroundColor(c.done ? (isDay(this.rev) ? 'rgba(52,199,89,0.10)' : 'rgba(48,209,88,0.12)') : cCard(this.rev))
              .border({ width: 1, color: c.done ? (isDay(this.rev) ? 'rgba(52,199,89,0.24)' : 'rgba(48,209,88,0.26)') : cOverlay(0.06, this.rev) })
            }, (c: WeeklyChallenge) => c.name)
          }.width('100%').margin({ top: 12 })
          AmberBtn({ label: '完成', onTap: () => this.onClose() })
            .margin({ top: 14 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding({ left: 18, right: 18, bottom: 26 })
      }
      .width('100%')
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.None)

      Column() {
        SheetHead({ kicker: 'WEEKLY CHALLENGES' })
        Text('每周挑战').fontSize(23).fontWeight(FontWeight.Bold).fontColor(cTxt(this.rev)).width('100%').margin({ top: 4 })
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
  }
}
