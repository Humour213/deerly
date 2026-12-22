import {
  C_CARD, C_SHEET, C_TXT2, C_TXT3, Entry, LOG_ART, MOODS, WD, db, dayKey, fmtDur, fmtHM,
  logArtIndex, pad, siteLabel, vibrate, accentInk, accentA
} from '../common/Data';
import { SheetHead, SiteIcon } from './Bits';

@Component
export struct DaySheet {
  dayKeyStr: string = '';
  onClose: () => void = () => {};
  onOpenEntry: (id: string) => void = (id: string) => {};
  @StorageLink('rev') rev: number = 0;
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
          .backgroundColor('#2C2C2E')
      } else if (e.site) {
        SiteIcon({ site: e.site, label: siteLabel(e.site), sz: 52 })
      } else {
        Stack() {
          Text((e.dest || '鹿').slice(0, 1))
            .fontSize(23)
            .fontWeight(FontWeight.Bolder)
            .fontColor('#FFFFFF')
        }
        .width(52)
        .height(52)
        .borderRadius(13)
        .linearGradient({ angle: 150, colors: LOG_ART[logArtIndex(e.dest)] })
      }

      Column() {
        Text(this.metaOf(e))
          .fontSize(9.5)
          .fontColor(C_TXT2)
          .letterSpacing(0.3)
        if (e.note) {
          Text(e.note)
            .fontSize(14.5)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFFFFF')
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
              .fontColor('#8FD3FF')
              .backgroundColor('rgba(90,170,255,0.14)')
              .padding({ left: 9, right: 9, top: 2, bottom: 2 })
              .borderRadius(999)
              .margin({ right: 6, top: 6 })
          }
          ForEach(e.tags || [], (t: string) => {
            Text('#' + t)
              .fontSize(10.5)
              .fontColor(C_TXT2)
              .backgroundColor('rgba(255,255,255,0.08)')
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
    .backgroundColor(this.downId === e.id ? '#242426' : C_CARD)
    .border({ width: 1, color: 'rgba(255,255,255,0.05)' })
    .animation({ duration: 140, curve: Curve.EaseOut })
    .onTouch((ev: TouchEvent) => {
      if (ev.type === TouchType.Down) {
        this.downId = e.id;
      } else if (ev.type === TouchType.Up || ev.type === TouchType.Cancel) {
        this.downId = '';
      }
    })
    .onClick(() => {
      vibrate(10);
      this.onOpenEntry(e.id);
    })
  }

  build() {
    Scroll() {
      Column() {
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

        SheetHead({ kicker: this.kicker(), onClose: () => this.onClose() })
        Text(this.title())
          .fontSize(23)
          .fontWeight(FontWeight.Bolder)
          .fontColor('#FFFFFF')
          .width('100%')
          .margin({ top: 4, bottom: 12 })

        if (this.dayList().length === 0) {
          Column() {
            SymbolGlyph($r('sys.symbol.notepad'))
              .fontSize(34)
              .fontColor([C_TXT3])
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
    }
    .width('100%')
    .constraintSize({ maxHeight: '92%' })
    .padding({ left: 18, right: 18, top: 12, bottom: 26 })
    .backgroundColor(C_SHEET)
    .borderRadius({ topLeft: 32, topRight: 32 })
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.None)
  }
}
