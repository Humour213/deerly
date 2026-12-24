import {DestinationStat, Entry, GrowthLevel, GROWTH_LEVELS, WeeklyChallenge, db, destinationStats, entriesWithPhotos, flightDays, fmtWhen, growthInfo, isDay, palette, weeklyChallenges, accent, accentInk, accentA, cOnArt, cShadow, cTxt, cTxt2, cTxt3, cCard, cSheet, cOverlay} from '../common/Data';
import { AmberBtn, SheetHead } from './Bits';

@Component
export struct GrowthSheet {
  @StorageLink('rev') rev: number = 0;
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
    Scroll() {
      Column() {
        if (this.showLevels) {
          this.levelsView()
        } else {
          this.mainView()
        }
      }.width('100%').alignItems(HorizontalAlign.Start)
    }
    .width('100%').constraintSize({ maxHeight: '92%' }).padding({ left: 18, right: 18, top: 12, bottom: 26 })
    .backgroundColor(cSheet(this.rev)).borderRadius({ topLeft: 32, topRight: 32 }).scrollBar(BarState.Off).edgeEffect(EdgeEffect.None)
  }

  @Builder
  mainView() {
    SheetHead({ kicker: 'ANTLER GROWTH', onHelp: () => { this.showLevels = true; } })
    Text('鹿角成长').fontSize(23).fontWeight(FontWeight.Bold).fontColor(cTxt(this.rev)).width('100%').margin({ top: 4, bottom: 14 })

    Row({ space: 16 }) {
      Stack() {
        Text('鹿').fontSize(32).fontWeight(FontWeight.Bolder).fontColor(cOnArt(this.rev))
      }
      .width(62).height(62).borderRadius(18)
      .linearGradient({ angle: 150, colors: [[palette(this.rev).l4, 0], [palette(this.rev).l3, 0.42], [palette(this.rev).l2, 1]] })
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
    SheetHead({ kicker: 'LEVEL GUIDE · ' + this.level + ' / ' + this.levels.length, onClose: () => { this.showLevels = false; } })
    Text('等级总览').fontSize(23).fontWeight(FontWeight.Bold).fontColor(cTxt(this.rev)).width('100%').margin({ top: 4 })
    Text('按累计起飞天数晋升，每一阶都有属于自己的台词').fontSize(12).fontColor(cTxt2(this.rev)).width('100%').margin({ top: 4, bottom: 14 })

    ForEach(this.levels, (l: GrowthLevel) => {
      Row() {
        Stack() {
          Text(String(l.level))
            .fontSize(13).fontWeight(FontWeight.Bold)
            .fontColor(l.at <= this.days ? accentInk(this.rev) : cTxt3(this.rev))
        }
        .width(30).height(30).borderRadius(15)
        .backgroundColor(l.at <= this.days ? accentA(0.16, this.rev) : cOverlay(0.06, this.rev))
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
    }, (l: GrowthLevel) => 'lv' + l.level)

    AmberBtn({ label: '返回', onTap: () => { this.showLevels = false; } })
      .margin({ top: 6 })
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
  onClose: () => void = () => {};
  onOpenEntry: (id: string) => void = () => {};
  @State items: Entry[] = [];

  aboutToAppear(): void { this.items = entriesWithPhotos(); }

  build() {
    Scroll() {
      Column() {
        SheetHead({ kicker: 'PHOTO MEMORIES' })
        Text('鹿相册').fontSize(23).fontWeight(FontWeight.Bold).fontColor(cTxt(this.rev)).width('100%').margin({ top: 4, bottom: 14 })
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
              .onClick(() => this.onOpenEntry(e.id))
            }, (e: Entry) => e.id)
          }.width('100%')
        }
        AmberBtn({ label: '完成', onTap: () => this.onClose() })
          .margin({ top: 4 })
      }.width('100%').alignItems(HorizontalAlign.Start)
    }
    .width('100%').constraintSize({ maxHeight: '92%' }).padding({ left: 18, right: 18, top: 12, bottom: 26 })
    .backgroundColor(cSheet(this.rev)).borderRadius({ topLeft: 32, topRight: 32 }).scrollBar(BarState.Off).edgeEffect(EdgeEffect.None)
  }
}

@Component
export struct DestinationsSheet {
  @StorageLink('rev') rev: number = 0;
  onClose: () => void = () => {};
  onOpenEntry: (id: string) => void = () => {};
  @State items: DestinationStat[] = [];

  aboutToAppear(): void { this.items = destinationStats(); }

  private colors(i: number): Array<[string, number]> {
    const dayPalettes: Array<Array<[string, number]>> = [
      [['#D9F7E3', 0], ['#A8E6BF', 1]], [['#DCE9FF', 0], ['#A8C8FF', 1]],
      [['#FFE0E6', 0], ['#FFB3C4', 1]], [['#EEE3FF', 0], ['#C6AEFF', 1]]
    ];
    if (isDay(this.rev)) {
      return dayPalettes[i % dayPalettes.length];
    }
    const palettes: Array<Array<[string, number]>> = [
      [['#2E9E5B', 0], ['#0B3B26', 1]], [['#2563EB', 0], ['#0E2159', 1]],
      [['#E0526E', 0], ['#4A1424', 1]], [['#8E44EC', 0], ['#23103F', 1]]
    ];
    return palettes[i % palettes.length];
  }

  build() {
    Scroll() {
      Column() {
        SheetHead({ kicker: 'DESTINATION COLLECTION' })
        Text('目的地收集').fontSize(23).fontWeight(FontWeight.Bold).fontColor(cTxt(this.rev)).width('100%').margin({ top: 4, bottom: 14 })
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
              .onClick(() => this.onOpenEntry(d.id))
            }, (d: DestinationStat) => d.name)
          }.width('100%')
        }
        AmberBtn({ label: '完成', onTap: () => this.onClose() })
          .margin({ top: 4 })
      }.width('100%').alignItems(HorizontalAlign.Start)
    }
    .width('100%').constraintSize({ maxHeight: '92%' }).padding({ left: 18, right: 18, top: 12, bottom: 26 })
    .backgroundColor(cSheet(this.rev)).borderRadius({ topLeft: 32, topRight: 32 }).scrollBar(BarState.Off).edgeEffect(EdgeEffect.None)
  }
}

@Component
export struct ChallengesSheet {
  @StorageLink('rev') rev: number = 0;
  onClose: () => void = () => {};
  @State items: WeeklyChallenge[] = [];

  aboutToAppear(): void { this.items = weeklyChallenges(); }

  build() {
    Scroll() {
      Column() {
        SheetHead({ kicker: 'WEEKLY CHALLENGES' })
        Text('每周挑战').fontSize(23).fontWeight(FontWeight.Bold).fontColor(cTxt(this.rev)).width('100%').margin({ top: 4, bottom: 14 })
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
      }.width('100%').alignItems(HorizontalAlign.Start)
    }
    .width('100%').constraintSize({ maxHeight: '92%' }).padding({ left: 18, right: 18, top: 12, bottom: 26 })
    .backgroundColor(cSheet(this.rev)).borderRadius({ topLeft: 32, topRight: 32 }).scrollBar(BarState.Off).edgeEffect(EdgeEffect.None)
  }
}
