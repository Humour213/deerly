import {
  C_CARD, C_SHEET, C_TXT2, C_TXT3, DestinationStat, Entry, WeeklyChallenge, db,
  destinationStats, entriesWithPhotos, flightDays, fmtWhen, growthInfo, palette,
  weeklyChallenges, accent, accentInk
} from '../common/Data';
import { AmberBtn, SheetHead } from './Bits';

@Component
export struct GrowthSheet {
  @StorageLink('rev') rev: number = 0;
  onClose: () => void = () => {};
  @State level: number = 1;
  @State name: string = '幼鹿';
  @State pct: number = 0;
  @State nextAt: number = 3;
  @State nextName: string = '';
  @State days: number = 0;
  @State hours: number = 0;
  @State total: number = 0;

  aboutToAppear(): void {
    const g = growthInfo();
    this.level = g.level;
    this.name = g.name;
    this.pct = g.pct;
    this.nextAt = g.nextAt;
    this.nextName = g.nextName;
    this.days = flightDays();
    this.total = db().entries.length;
    let mins = 0;
    db().entries.forEach((e: Entry) => { mins += e.dur || 0; });
    this.hours = Math.round(mins / 60);
  }

  build() {
    Scroll() {
      Column() {
        SheetHead({ kicker: 'ANTLER GROWTH', onClose: () => this.onClose() })
        Text('鹿角成长').fontSize(23).fontWeight(FontWeight.Bold).fontColor('#FFFFFF').width('100%').margin({ top: 4, bottom: 14 })

        Row({ space: 16 }) {
          Stack() {
            Text('鹿').fontSize(32).fontWeight(FontWeight.Bolder).fontColor('#FFFFFF')
          }
          .width(62).height(62).borderRadius(18)
          .linearGradient({ angle: 150, colors: [[palette(this.rev).l4, 0], [palette(this.rev).l3, 0.42], [palette(this.rev).l2, 1]] })
          .shadow({ radius: 18, color: 'rgba(0,0,0,0.55)', offsetY: 10 })

          Column() {
            Text('LV.' + this.level).fontSize(10).fontWeight(FontWeight.Bold).fontColor(accentInk(this.rev)).letterSpacing(1.2)
            Text(this.name).fontSize(25).fontWeight(FontWeight.Bold).fontColor('#FFFFFF').margin({ top: 2 })
            Text(this.nextAt > this.days ? ('再起飞 ' + (this.nextAt - this.days) + ' 天，长成' + this.nextName) : '已长成鹿王')
              .fontSize(12).fontColor(C_TXT2).margin({ top: 2 })
          }
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%').padding(18).borderRadius(22)
        .backgroundColor(C_CARD)
        .linearGradient({ angle: 135, colors: [['rgba(63,201,140,0.20)', 0], ['rgba(255,210,122,0.10)', 1]] })
        .border({ width: 1, color: 'rgba(255,255,255,0.08)' })

        Row() {
          this.growthStat(String(this.days), '起飞天数')
          this.growthStat(String(this.hours), '累计小时')
          this.growthStat(String(this.total), '总记录')
        }
        .width('100%').margin({ top: 14 }).padding({ top: 16, bottom: 16 })
        .borderRadius(22).backgroundColor(C_CARD).border({ width: 1, color: 'rgba(255,255,255,0.06)' })

        Column() {
          Row() {
            Text('成长进度').fontSize(14).fontWeight(FontWeight.Medium).fontColor('#FFFFFF')
            Blank()
            Text(this.pct + '%').fontSize(12).fontColor(C_TXT2)
          }.width('100%')
          Stack({ alignContent: Alignment.Start }) {
            Column().width('100%').height(7).borderRadius(999).backgroundColor('rgba(255,255,255,0.10)')
            Column().width(this.pct + '%').height(7).borderRadius(999)
              .linearGradient({ angle: 90, colors: [[accent(this.rev), 0], [accentInk(this.rev), 1]] })
          }.width('100%').height(7).margin({ top: 12 })
        }
        .width('100%').padding(16).margin({ top: 14 }).borderRadius(20).backgroundColor(C_CARD)

        AmberBtn({ label: '完成', onTap: () => this.onClose() })
          .margin({ top: 14 })
      }.width('100%').alignItems(HorizontalAlign.Start)
    }
    .width('100%').constraintSize({ maxHeight: '92%' }).padding({ left: 18, right: 18, top: 12, bottom: 26 })
    .backgroundColor(C_SHEET).borderRadius({ topLeft: 32, topRight: 32 }).scrollBar(BarState.Off).edgeEffect(EdgeEffect.None)
  }

  @Builder
  growthStat(value: string, label: string) {
    Column() {
      Text(value).fontSize(27).fontWeight(FontWeight.Bold).fontColor('#FFFFFF')
      Text(label).fontSize(11.5).fontColor(C_TXT2).margin({ top: 3 })
    }.layoutWeight(1).alignItems(HorizontalAlign.Center)
  }
}

@Component
export struct GallerySheet {
  onClose: () => void = () => {};
  onOpenEntry: (id: string) => void = () => {};
  @State items: Entry[] = [];

  aboutToAppear(): void { this.items = entriesWithPhotos(); }

  build() {
    Scroll() {
      Column() {
        SheetHead({ kicker: 'PHOTO MEMORIES', onClose: () => this.onClose() })
        Text('鹿相册').fontSize(23).fontWeight(FontWeight.Bold).fontColor('#FFFFFF').width('100%').margin({ top: 4, bottom: 14 })
        if (this.items.length === 0) {
          Column() {
            SymbolGlyph($r('sys.symbol.picture')).fontSize(40).fontColor([C_TXT3])
          }.width('100%').padding({ top: 56, bottom: 56 })
        } else {
          Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
            ForEach(this.items, (e: Entry) => {
              Stack({ alignContent: Alignment.BottomStart }) {
                Image('file://' + e.img)
                  .width('100%')
                  .aspectRatio(1)
                  .objectFit(ImageFit.Cover)
                  .backgroundColor(C_CARD)
                Text(fmtWhen(e.ts))
                  .fontSize(10).fontColor('#FFFFFF')
                  .padding({ left: 8, right: 8, top: 3, bottom: 3 })
                  .borderRadius(999)
                  .backgroundColor('rgba(0,0,0,0.55)')
                  .margin({ left: 8, bottom: 8 })
              }
              .width('48.5%').margin({ bottom: 10 }).borderRadius(18).clip(true)
              .border({ width: 1, color: 'rgba(255,255,255,0.07)' })
              .onClick(() => this.onOpenEntry(e.id))
            }, (e: Entry) => e.id)
          }.width('100%')
        }
        AmberBtn({ label: '完成', onTap: () => this.onClose() })
          .margin({ top: 4 })
      }.width('100%').alignItems(HorizontalAlign.Start)
    }
    .width('100%').constraintSize({ maxHeight: '92%' }).padding({ left: 18, right: 18, top: 12, bottom: 26 })
    .backgroundColor(C_SHEET).borderRadius({ topLeft: 32, topRight: 32 }).scrollBar(BarState.Off).edgeEffect(EdgeEffect.None)
  }
}

@Component
export struct DestinationsSheet {
  onClose: () => void = () => {};
  onOpenEntry: (id: string) => void = () => {};
  @State items: DestinationStat[] = [];

  aboutToAppear(): void { this.items = destinationStats(); }

  private colors(i: number): Array<[string, number]> {
    const palettes: Array<Array<[string, number]>> = [
      [['#0D6349', 0], ['#052E23', 1]], [['#2736C9', 0], ['#0D1040', 1]],
      [['#D94A64', 0], ['#4F1F2E', 1]], [['#4B1FD6', 0], ['#13023F', 1]]
    ];
    return palettes[i % palettes.length];
  }

  build() {
    Scroll() {
      Column() {
        SheetHead({ kicker: 'DESTINATION COLLECTION', onClose: () => this.onClose() })
        Text('目的地收集').fontSize(23).fontWeight(FontWeight.Bold).fontColor('#FFFFFF').width('100%').margin({ top: 4, bottom: 14 })
        if (this.items.length === 0) {
          Column() {
            SymbolGlyph($r('sys.symbol.airplane')).fontSize(40).fontColor([C_TXT3])
          }.width('100%').padding({ top: 56, bottom: 56 })
        } else {
          Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
            ForEach(this.items, (d: DestinationStat, i: number) => {
              Column() {
                Text('→').fontSize(20).fontColor('rgba(255,255,255,0.60)')
                Text(d.name).fontSize(16).fontWeight(FontWeight.Bold).fontColor('#FFFFFF').margin({ top: 5 }).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
                Text(d.count + ' 次').fontSize(11).fontColor('rgba(255,255,255,0.62)').margin({ top: 2 })
              }.width('48.5%').height(112).padding(14).borderRadius(18).justifyContent(FlexAlign.End).alignItems(HorizontalAlign.Start)
              .linearGradient({ angle: 155, colors: this.colors(i) })
              .border({ width: 1, color: 'rgba(255,255,255,0.08)' }).margin({ bottom: 10 })
              .onClick(() => this.onOpenEntry(d.id))
            }, (d: DestinationStat) => d.name)
          }.width('100%')
        }
        AmberBtn({ label: '完成', onTap: () => this.onClose() })
          .margin({ top: 4 })
      }.width('100%').alignItems(HorizontalAlign.Start)
    }
    .width('100%').constraintSize({ maxHeight: '92%' }).padding({ left: 18, right: 18, top: 12, bottom: 26 })
    .backgroundColor(C_SHEET).borderRadius({ topLeft: 32, topRight: 32 }).scrollBar(BarState.Off).edgeEffect(EdgeEffect.None)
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
        SheetHead({ kicker: 'WEEKLY CHALLENGES', onClose: () => this.onClose() })
        Text('每周挑战').fontSize(23).fontWeight(FontWeight.Bold).fontColor('#FFFFFF').width('100%').margin({ top: 4, bottom: 14 })
        Column({ space: 10 }) {
          ForEach(this.items, (c: WeeklyChallenge) => {
            Column() {
              Row() {
                Text(c.name).fontSize(14).fontWeight(FontWeight.Medium).fontColor('#FFFFFF')
                Blank()
                Text(c.value + ' / ' + c.target).fontSize(12).fontColor(C_TXT2)
              }.width('100%')
              Stack({ alignContent: Alignment.Start }) {
                Column().width('100%').height(7).borderRadius(999).backgroundColor('rgba(255,255,255,0.10)')
                Column().width(c.pct + '%').height(7).borderRadius(999)
                  .linearGradient({ angle: 90, colors: c.done ? [['#3FC98C', 0], ['#7BE7B8', 1]] : [[accent(this.rev), 0], [accentInk(this.rev), 1]] })
              }.width('100%').height(7).margin({ top: 10 })
            }.width('100%').padding(14).borderRadius(18).backgroundColor(c.done ? 'rgba(63,201,140,0.09)' : C_CARD)
            .border({ width: 1, color: c.done ? 'rgba(63,201,140,0.28)' : 'rgba(255,255,255,0.06)' })
          }, (c: WeeklyChallenge) => c.name)
        }.width('100%').margin({ top: 12 })
        AmberBtn({ label: '完成', onTap: () => this.onClose() })
          .margin({ top: 14 })
      }.width('100%').alignItems(HorizontalAlign.Start)
    }
    .width('100%').constraintSize({ maxHeight: '92%' }).padding({ left: 18, right: 18, top: 12, bottom: 26 })
    .backgroundColor(C_SHEET).borderRadius({ topLeft: 32, topRight: 32 }).scrollBar(BarState.Off).edgeEffect(EdgeEffect.None)
  }
}
