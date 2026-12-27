import {Entry, MOODS, WD, db, dayKey, fmtDur, fmtHM, isDay, logArtOf, pad, siteLabel, vibrate, accentInk, accentA, cTxt, cTxt2, cTxt3, cCard, cCard2, cCardDown, cSheet, cOverlay, pressScale, pressCurve} from '../common/Data';
import { DragBar, SheetHead, SiteIcon } from './Bits';

@Component
export struct DaySheet {
  dayKeyStr: string = '';
  onClose: () => void = () => {};
  onOpenEntry: (id: string) => void = (id: string) => {};
  @StorageLink('rev') rev: number = 0;
  // 固定表头高度：由 onAreaChange 实测，作为滚动内容顶部占位。
  @State headH: number = 110;
  @State downId: string = '';

  private dayList(): Entry[] {
    const r: number = this.rev;
    if (r < 0) {
      return [];
    }
    return db().entries.filter((e: Entry) => dayKey(e.ts) === this.dayKeyStr);
  }

  private title(): string {
    const p: string[] = this.dayKeyStr.split('-');
    if (p.length < 3) {
      return '当天记录';
    }
    const dt = new Date(parseInt(p[0]), parseInt(p[1]) - 1, parseInt(p[2]));
    return parseInt(p[1]) + ' 月 ' + parseInt(p[2]) + ' 日 · ' + WD[dt.getDay()];
  }

  private kicker(): string {
    const n: number = this.dayList().length;
    return n > 0 ? ('DAY LOG · ' + n + ' 次') : 'DAY LOG';
  }

  private metaOf(e: Entry): string {
    const d = new Date(e.ts);
    return (d.getMonth() + 1) + '.' + pad(d.getDate()) + ' ' + WD[d.getDay()] + ' ' + fmtHM(e.ts) + ' · ' + MOODS[e.mood] +
      (e.dur ? ' · ' + fmtDur(e.dur) : '');
  }

  private keyOf(e: Entry): string {
    return e.id + '|' + e.dest + '|' + e.site + '|' + e.note + '|' + (e.tags || []).join(',') + '|' + e.mood + '|' + e.dur + '|' + (e.img || '');
  }

  @Builder
  item(e: Entry) {
    Row() {
      if (e.img) {
        Image('file://' + e.img)
          .width(52)
          .height(52)
          .borderRadius(13)
          .objectFit(ImageFit.Cover)
          .backgroundColor(cCard2(this.rev))
      } else if (e.site) {
        SiteIcon({ site: e.site, label: siteLabel(e.site), sz: 52 })
      } else {
        Stack() {
          Text((e.dest || '鹿').slice(0, 1))
            .fontSize(23)
            .fontWeight(FontWeight.Bolder)
            .fontColor(cTxt(this.rev))
        }
        .width(52)
        .height(52)
        .borderRadius(13)
        .linearGradient({ angle: 150, colors: logArtOf(e.dest, this.rev) })
      }

      Column() {
        Text(this.metaOf(e))
          .fontSize(9.5)
          .fontColor(cTxt2(this.rev))
          .letterSpacing(0.3)
        if (e.note) {
          Text(e.note)
            .fontSize(14.5)
            .fontWeight(FontWeight.Medium)
            .fontColor(cTxt(this.rev))
            .lineHeight(22)
            .margin({ top: 4 })
        }

        Flex({ wrap: FlexWrap.Wrap }) {
          Text('→ ' + e.dest)
            .fontSize(10.5)
            .fontColor(accentInk(this.rev))
            .backgroundColor(accentA(0.13, this.rev))
            .padding({ left: 9, right: 9, top: 2, bottom: 2 })
            .borderRadius(999)
            .margin({ right: 6, top: 6 })
          if (e.site) {
            Text(e.site)
              .fontSize(10.5)
              .fontColor(isDay(this.rev) ? '#1B5FD6' : '#8FD3FF')
              .backgroundColor(isDay(this.rev) ? 'rgba(27,95,214,0.10)' : 'rgba(90,170,255,0.14)')
              .padding({ left: 9, right: 9, top: 2, bottom: 2 })
              .borderRadius(999)
              .margin({ right: 6, top: 6 })
          }
          ForEach(e.tags || [], (t: string) => {
            Text('#' + t)
              .fontSize(10.5)
              .fontColor(cTxt2(this.rev))
              .backgroundColor(cOverlay(0.08, this.rev))
              .padding({ left: 9, right: 9, top: 2, bottom: 2 })
              .borderRadius(999)
              .margin({ right: 6, top: 6 })
          }, (t: string) => e.id + '-' + t)
        }
        .margin({ top: 1 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
      .margin({ left: 12 })
    }
    .width('100%')
    .alignItems(VerticalAlign.Top)
    .padding(12)
    .borderRadius(20)
    .backgroundColor(this.downId === e.id ? cCardDown(this.rev) : cCard(this.rev))
    .border({ width: 1, color: cOverlay(0.05, this.rev) })
    .scale(pressScale(this.downId === e.id))
    .animation({ curve: pressCurve() })
    .onTouch((ev: TouchEvent) => {
      if (ev.type === TouchType.Down) {
        this.downId = e.id;
      } else if (ev.type === TouchType.Up || ev.type === TouchType.Cancel) {
        this.downId = '';
      }
    })
    .onClick(() => {
      this.onOpenEntry(e.id);
    })
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      Scroll() {
        Column() {
          Column().height(this.headH)
          if (this.dayList().length === 0) {
            Column() {
              SymbolGlyph($r('sys.symbol.notepad'))
                .fontSize(34)
                .fontColor([cTxt3(this.rev)])
            }
            .width('100%')
            .padding({ top: 48, bottom: 48 })
          } else {
            Column({ space: 10 }) {
              ForEach(this.dayList(), (e: Entry) => {
                this.item(e)
              }, (e: Entry) => this.keyOf(e))
            }
            .width('100%')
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
        DragBar()

        SheetHead({ kicker: this.kicker(), onClose: () => this.onClose() })
        Text(this.title())
          .fontSize(23)
          .fontWeight(FontWeight.Bolder)
          .fontColor(cTxt(this.rev))
          .width('100%')
          .margin({ top: 4, bottom: 12 })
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
