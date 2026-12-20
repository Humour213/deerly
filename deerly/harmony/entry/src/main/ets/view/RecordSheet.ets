import {
  C_INPUT_BG, C_RED_INK, C_SHEET, C_TXT2, C_TXT3, CARE, DEST, DURS, Entry, GATES, MOODS, SEATS, TAGS,
  WD, db, flightNum, normSite, pad, pick, quickSites, save, starsLit, vibrate
} from '../common/Data';
import { AmberBtn, Chip, SheetHead } from './Bits';

@Component
export struct RecordSheet {
  onClose: () => void = () => {};
  onSaved: (idx: number, lit: boolean, dust: number) => void = (idx: number, lit: boolean, dust: number) => {};
  @State dur: number = 30;
  @State mood: number = 4;
  @State tags: string[] = [];
  @State note: string = '';
  @State site: string = '';
  @State quick: string[] = [];
  @State noText: string = '';
  @State timeText: string = '';
  private dots: number[] = [1, 2, 3, 4, 5];

  aboutToAppear(): void {
    const now = new Date();
    this.noText = 'NO.' + flightNum(db().entries.length);
    this.timeText = (now.getMonth() + 1) + '.' + pad(now.getDate()) + ' ' + WD[now.getDay()] + ' · ' +
      pad(now.getHours()) + ':' + pad(now.getMinutes()) + ' · 自动填入';
    this.quick = quickSites();
  }

  private durLabel(d: number): string {
    return d >= 60 ? '1 小时+' : d + ' 分钟';
  }

  private hasTag(t: string): boolean {
    return this.tags.indexOf(t) >= 0;
  }

  private toggleTag(t: string): void {
    if (this.hasTag(t)) {
      this.tags = this.tags.filter((x: string) => x !== t);
    } else {
      this.tags = this.tags.concat([t]);
    }
    vibrate(8);
  }

  private quickOn(s: string): boolean {
    return normSite(this.site) === s;
  }

  private onSave(): void {
    const now: number = Date.now();
    const note: string = this.note.trim().slice(0, 120);
    const before: number = starsLit();
    const entry: Entry = {
      id: 'e' + now + Math.floor(Math.random() * 1000),
      ts: now,
      dur: this.dur || 0,
      mood: this.mood,
      tags: this.tags.slice(),
      note: note,
      site: normSite(this.site),
      dest: pick(DEST),
      gate: pick(GATES),
      seat: pick(SEATS),
      hideTime: false,
      care: pick(CARE)
    };
    db().entries.push(entry);
    const after: number = starsLit();
    const lit: boolean = after > before;
    const dust: number = 10 + (note ? 5 : 0);
    db().stardust += dust;
    save();
    this.onSaved(db().entries.length - 1, lit, dust);
  }

  @Builder
  handle() {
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
  }

  @Builder
  fieldLabel(label: string, small: string) {
    Row() {
      Text(label)
        .fontSize(13.5)
        .fontWeight(FontWeight.Medium)
        .fontColor('#E8E8ED')
      Blank()
      if (small) {
        Text(small)
          .fontSize(11)
          .fontColor(C_TXT3)
      }
    }
    .width('100%')
    .margin({ bottom: 9 })
  }

  build() {
    Scroll() {
      Column() {
        this.handle()
        SheetHead({ kicker: 'FLIGHT LOG · ' + this.noText, onClose: () => this.onClose() })
        Text('记录这次起飞')
          .fontSize(23)
          .fontWeight(FontWeight.Bolder)
          .fontColor('#FFFFFF')
          .width('100%')
          .margin({ top: 4 })
        Text(this.timeText)
          .fontSize(12)
          .fontColor(C_TXT2)
          .width('100%')
          .margin({ top: 2, bottom: 16 })

        Column() {
          this.fieldLabel('飞了多久', '可不填')
          Flex({ wrap: FlexWrap.Wrap }) {
            ForEach(DURS, (d: number) => {
              Chip({
                label: this.durLabel(d),
                on: this.dur === d,
                onTap: () => {
                  this.dur = this.dur === d ? 0 : d;
                  vibrate(10);
                }
              })
                .margin({ right: 8, bottom: 8 })
            }, (d: number) => 'dur-' + d)
          }
          .width('100%')
        }
        .width('100%')
        .margin({ bottom: 12 })

        Column() {
          this.fieldLabel('之后的感觉', '')
          Row() {
            Text('有点空')
              .fontSize(11.5)
              .fontColor(C_TXT2)
            Row({ space: 12 }) {
              ForEach(this.dots, (m: number) => {
                Stack() {
                  if (this.mood === m) {
                    Circle()
                      .width(27)
                      .height(27)
                      .fill('#FA2D48')
                  } else {
                    Circle()
                      .width(27)
                      .height(27)
                      .fill('rgba(255,255,255,0.07)')
                      .stroke('rgba(255,255,255,0.16)')
                      .strokeWidth(1)
                  }
                }
                .onClick(() => {
                  this.mood = m;
                  vibrate(10);
                })
              }, (m: number) => 'mood-' + m)
            }
            .layoutWeight(1)
            .justifyContent(FlexAlign.SpaceEvenly)
            .margin({ left: 6, right: 6 })

            Text('很松弛')
              .fontSize(11.5)
              .fontColor(C_TXT2)
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)

          Text(MOODS[this.mood])
            .fontSize(12.5)
            .fontWeight(FontWeight.Medium)
            .fontColor(C_RED_INK)
            .margin({ top: 6 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .margin({ bottom: 14 })

        Column() {
          this.fieldLabel('起飞的网址', '可不填 · 只存本机')
          TextInput({ text: this.site, placeholder: '粘贴网址或域名，比如 example.com' })
            .height(46)
            .fontSize(14.5)
            .fontColor('#FFFFFF')
            .placeholderColor(C_TXT3)
            .backgroundColor(C_INPUT_BG)
            .borderRadius(14)
            .maxLength(60)
            .onChange((v: string) => {
              this.site = v;
            })
          if (this.quick.length > 0) {
            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(this.quick, (s: string) => {
                Chip({
                  label: s,
                  on: this.quickOn(s),
                  onTap: () => {
                    this.site = this.quickOn(s) ? '' : s;
                    vibrate(8);
                  }
                })
                  .margin({ right: 8, top: 8 })
              }, (s: string) => 'q-' + s)
            }
            .width('100%')
          }
        }
        .width('100%')
        .margin({ bottom: 14 })

        Column() {
          this.fieldLabel('写一句（可选）', '会进入起飞记录')
          TextArea({ text: this.note, placeholder: '比如：加班到十一点，本来只想放松…' })
            .height(88)
            .fontSize(14.5)
            .fontColor('#FFFFFF')
            .placeholderColor(C_TXT3)
            .backgroundColor(C_INPUT_BG)
            .borderRadius(14)
            .maxLength(120)
            .onChange((v: string) => {
              this.note = v;
            })
        }
        .width('100%')
        .margin({ bottom: 14 })

        Flex({ wrap: FlexWrap.Wrap }) {
          ForEach(TAGS, (t: string) => {
            Chip({
              label: '#' + t,
              on: this.hasTag(t),
              onTap: () => this.toggleTag(t)
            })
              .margin({ right: 8, bottom: 8 })
          }, (t: string) => 'tag-' + t)
        }
        .width('100%')
        .margin({ bottom: 6 })

        AmberBtn({ label: '保存这次记录', onTap: () => this.onSave() })
          .margin({ top: 10 })

        Text('仅存本机 · 娱乐向记录 · 不构成任何健康建议')
          .fontSize(11)
          .fontColor(C_TXT3)
          .textAlign(TextAlign.Center)
          .width('100%')
          .margin({ top: 12 })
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
