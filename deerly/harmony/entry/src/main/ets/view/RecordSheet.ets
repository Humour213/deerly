import { common } from '@kit.AbilityKit';
import { BusinessError, pasteboard } from '@kit.BasicServicesKit';
import { fileIo as fs } from '@kit.CoreFileKit';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import {
  C_INPUT_BG, C_RED_INK, C_SHEET, C_TXT2, C_TXT3, DEST, DURS, Entry, GATES, MOODS, SEATS, TAGS,
  WD, db, dropImg, flightNum, normSite, pad, pick, quickSites, save, flightDays, toast, vibrate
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
  @State siteFocus: boolean = false;
  @State noteFocus: boolean = false;
  @State imgPath: string = '';
  private dots: number[] = [1, 2, 3, 4, 5];
  private saved: boolean = false;

  aboutToAppear(): void {
    const now = new Date();
    this.noText = 'NO.' + flightNum(db().entries.length);
    this.timeText = (now.getMonth() + 1) + '.' + pad(now.getDate()) + ' ' + WD[now.getDay()] + ' · ' +
      pad(now.getHours()) + ':' + pad(now.getMinutes());
    this.quick = quickSites();
  }

  aboutToDisappear(): void {
    if (!this.saved && this.imgPath !== '') {
      dropImg(this.imgPath);
    }
  }

  private async pickImage(): Promise<void> {
    try {
      const opt = new photoAccessHelper.PhotoSelectOptions();
      opt.MIMEType = photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE;
      opt.maxSelectNumber = 1;
      const picker = new photoAccessHelper.PhotoViewPicker();
      const res = await picker.select(opt);
      if (!res || !res.photoUris || res.photoUris.length === 0) {
        return;
      }
      const host = this.getUIContext().getHostContext();
      if (!host) {
        return;
      }
      const ctx = host as common.UIAbilityContext;
      const dir: string = ctx.filesDir + '/imgs';
      if (!fs.accessSync(dir)) {
        fs.mkdirSync(dir, true);
      }
      const old: string = this.imgPath;
      const dest: string = dir + '/img_' + Date.now() + '.jpg';
      const src: fs.File = fs.openSync(res.photoUris[0], fs.OpenMode.READ_ONLY);
      try {
        fs.copyFileSync(src.fd, dest);
      } finally {
        fs.closeSync(src);
      }
      this.imgPath = dest;
      if (old !== '' && old !== dest) {
        dropImg(old);
      }
      vibrate(10);
    } catch (err) {
      toast('选择图片失败');
    }
  }

  private async pasteSite(): Promise<void> {
    try {
      const data: pasteboard.PasteData = await new Promise<pasteboard.PasteData>((resolve, reject) => {
        pasteboard.getSystemPasteboard().getData((err: BusinessError, value: pasteboard.PasteData) => {
          if (err) {
            reject(err);
          } else {
            resolve(value);
          }
        });
      });
      const text: string = await data.getPrimaryText();
      const value: string = text.trim();
      if (value === '') {
        toast('剪贴板是空的');
        return;
      }
      this.site = value.slice(0, 60);
      vibrate(10);
    } catch (err) {
      toast('请长按输入框粘贴');
    }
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

  private tagRows(): string[][] {
    const rows: string[][] = [];
    for (let i = 0; i < TAGS.length; i += 3) {
      rows.push(TAGS.slice(i, i + 3));
    }
    return rows;
  }

  private quickOn(s: string): boolean {
    return normSite(this.site) === s;
  }

  private onSave(): void {
    const now: number = Date.now();
    const note: string = this.note.trim().slice(0, 120);
    const before: number = flightDays();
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
      img: this.imgPath
    };
    this.saved = true;
    db().entries.push(entry);
    const after: number = flightDays();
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
        .fontSize(12.5)
        .fontWeight(FontWeight.Medium)
        .fontColor('rgba(255,255,255,0.86)')
      Blank()
      if (small) {
        Text(small)
          .fontSize(11)
          .fontWeight(FontWeight.Regular)
          .fontColor(C_TXT3)
      }
    }
    .width('100%')
    .alignItems(VerticalAlign.Bottom)
    .margin({ bottom: 8 })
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
          this.fieldLabel('飞了多久', '')
          Row({ space: 7 }) {
            ForEach(DURS, (d: number) => {
              Column() {
                Chip({
                  label: this.durLabel(d),
                  on: this.dur === d,
                  fontSize: 12,
                  padH: 2,
                  padV: 9,
                  onTap: () => {
                    this.dur = this.dur === d ? 0 : d;
                    vibrate(10);
                  }
                })
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Center)
            }, (d: number) => 'dur-' + d)
          }
          .width('100%')
        }
        .width('100%')
        .margin({ bottom: 16 })

        Column() {
          this.fieldLabel('之后的感觉', '')
          Row() {
            Row() {
              ForEach(this.dots, (m: number) => {
                Stack() {
                  Column()
                    .width(27)
                    .height(27)
                    .borderRadius(13.5)
                    .linearGradient(this.mood === m
                      ? { angle: 145, colors: [['#FF9CAD', 0], ['#FA2D48', 0.72]] }
                      : { angle: 145, colors: [['rgba(255,255,255,0.13)', 0], ['rgba(255,255,255,0.13)', 1]] })
                    .border({ width: 1, color: this.mood === m ? 'rgba(255,255,255,0.0)' : 'rgba(255,255,255,0.07)' })
                    .shadow(this.mood === m
                      ? { radius: 9, color: 'rgba(250,45,72,0.6)', offsetY: 4 }
                      : { radius: 0, color: '#00000000' })
                    .animation({ duration: 180, curve: Curve.EaseOut })
                }
                .width(35)
                .height(35)
                .borderRadius(17.5)
                .backgroundColor(this.mood === m ? 'rgba(250,45,72,0.16)' : '#00000000')
                .animation({ duration: 180, curve: Curve.EaseOut })
                .onClick(() => {
                  this.mood = m;
                  vibrate(10);
                })
              }, (m: number) => 'mood-' + m)
            }
            .layoutWeight(1)
            .justifyContent(FlexAlign.SpaceBetween)
            .margin({ left: 8, right: 8 })

          }
          .width('100%')
          .alignItems(VerticalAlign.Center)

          Text(MOODS[this.mood])
            .fontSize(12.5)
            .fontWeight(FontWeight.Bold)
            .fontColor(C_RED_INK)
            .letterSpacing(1.8)
            .margin({ top: 8 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .margin({ bottom: 16 })

        Column() {
          this.fieldLabel('起飞的网址', '')
          Row() {
            TextInput({ text: this.site, placeholder: '' })
              .layoutWeight(1)
              .height(46)
              .fontSize(14.5)
              .fontColor('#FFFFFF')
              .placeholderColor(C_TXT3)
              .backgroundColor('#00000000')
              .padding({ left: 14, right: 6 })
              .maxLength(60)
              .onFocus(() => {
                this.siteFocus = true;
              })
              .onBlur(() => {
                this.siteFocus = false;
              })
              .onChange((v: string) => {
                this.site = v;
              })
            PasteButton({ icon: PasteIconStyle.LINES, text: PasteDescription.PASTE, buttonType: ButtonType.Capsule })
              .fontSize(12)
              .fontColor('#FFFFFF')
              .height(36)
              .padding({ left: 10, right: 10 })
              .backgroundColor('rgba(255,255,255,0.11)')
              .onClick((event: ClickEvent, result: PasteButtonOnClickResult) => {
                if (result === PasteButtonOnClickResult.SUCCESS) {
                  this.pasteSite();
                }
              })
          }
          .width('100%')
          .height(46)
          .backgroundColor(C_INPUT_BG)
          .borderRadius(14)
          .border({ width: 1, color: this.siteFocus ? 'rgba(250,45,72,0.65)' : 'rgba(255,255,255,0.0)' })
          .animation({ duration: 180, curve: Curve.EaseOut })
          .alignItems(VerticalAlign.Center)
          if (this.quick.length > 0) {
            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(this.quick, (s: string) => {
                Chip({
                  label: s,
                  on: this.quickOn(s),
                  fontSize: 12,
                  padH: 12,
                  padV: 6,
                  onTap: () => {
                    this.site = this.quickOn(s) ? '' : s;
                    vibrate(8);
                  }
                })
                  .margin({ right: 7, top: 8 })
              }, (s: string) => 'q-' + s)
            }
            .width('100%')
          }
        }
        .width('100%')
        .margin({ bottom: 16 })

        Column() {
          this.fieldLabel('图片', '')
          if (this.imgPath !== '') {
            Stack({ alignContent: Alignment.TopEnd }) {
              Image('file://' + this.imgPath)
                .width(96)
                .height(96)
                .borderRadius(16)
                .objectFit(ImageFit.Cover)
                .backgroundColor(C_INPUT_BG)
              Stack() {
                SymbolGlyph($r('sys.symbol.xmark'))
                  .fontSize(11)
                  .fontColor(['#FFFFFF'])
              }
              .width(24)
              .height(24)
              .borderRadius(12)
              .backgroundColor('rgba(0,0,0,0.62)')
              .margin({ top: 6, right: 6 })
              .onClick(() => {
                const old: string = this.imgPath;
                this.imgPath = '';
                dropImg(old);
                vibrate(8);
              })
            }
            .width(96)
            .height(96)
          } else {
            Stack({ alignContent: Alignment.Center }) {
              SymbolGlyph($r('sys.symbol.picture'))
                .fontSize(28)
                .fontColor(['#FFFFFF'])
            }
            .width(96)
            .height(96)
            .borderRadius(16)
            .backgroundColor(C_INPUT_BG)
            .border({ width: 1, color: 'rgba(235,235,245,0.25)', style: BorderStyle.Dashed })
            .onClick(() => {
              this.pickImage();
            })
          }
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .margin({ bottom: 16 })

        Column() {
          this.fieldLabel('写一句', '')
          TextArea({ text: this.note, placeholder: '' })
            .width('100%')
            .height(88)
            .fontSize(14.5)
            .fontColor('#FFFFFF')
            .placeholderColor(C_TXT3)
            .backgroundColor(C_INPUT_BG)
            .borderRadius(14)
            .border({ width: 1, color: this.noteFocus ? 'rgba(250,45,72,0.65)' : 'rgba(255,255,255,0.0)' })
            .animation({ duration: 180, curve: Curve.EaseOut })
            .maxLength(120)
            .onFocus(() => {
              this.noteFocus = true;
            })
            .onBlur(() => {
              this.noteFocus = false;
            })
            .onChange((v: string) => {
              this.note = v;
            })
        }
        .width('100%')
        .margin({ bottom: 16 })

        Column({ space: 8 }) {
          ForEach(this.tagRows(), (row: string[]) => {
            Row({ space: 8 }) {
              ForEach(row, (t: string) => {
                Column() {
                  Chip({
                    label: '#' + t,
                    on: this.hasTag(t),
                    fontSize: 13,
                    padH: 4,
                    padV: 9,
                    onTap: () => this.toggleTag(t)
                  })
                }
                .layoutWeight(1)
                .alignItems(HorizontalAlign.Center)
              }, (t: string) => 'tag-' + t)
            }
            .width('100%')
          }, (row: string[]) => 'tagrow-' + row.join('|'))
        }
        .width('100%')
        .margin({ bottom: 10 })

        AmberBtn({ label: '保存这次记录', onTap: () => this.onSave() })
          .margin({ top: 6 })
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
