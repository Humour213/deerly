import { common } from '@kit.AbilityKit';
import { pasteboard } from '@kit.BasicServicesKit';
import { fileIo as fs } from '@kit.CoreFileKit';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import {DEST, DURS, Entry, GATES, MOODS, SEATS, TAGS, WD, db, destFor, dropImg, findEntryIndex, flightNum, normSite, pad, pick, quickSites, saveAsync, flightDays, siteLabel, toast, vibrate, accent, accentInk, accentA, cCard2, cTxt, cTxtA, cTxt2, cTxt3, cSheet, cInputBg, cOverlay} from '../common/Data';
import { AmberBtn, Chip, SheetHead } from './Bits';

@Component
export struct RecordSheet {
  onClose: () => void = () => {};
  onSaved: (idx: number, lit: boolean, dust: number) => void = (idx: number, lit: boolean, dust: number) => {};
  onAddSite: () => void = () => {};
  initSite: string = '';
  initDur: number = 0;
  initUrl: string = '';
  fixedDur: boolean = false;
  editEntryId: string = '';
  @StorageLink('rev') rev: number = 0;
  @State dur: number = 30;
  @State mood: number = 4;
  @State tags: string[] = [];
  @State note: string = '';
  @State site: string = '';
  @State url: string = '';
  @State noText: string = '';
  @State timeTs: number = 0;
  @State timeText: string = '';
  @State siteFocus: boolean = false;
  @State noteFocus: boolean = false;
  @State imgPath: string = '';
  private dots: number[] = [1, 2, 3, 4, 5];
  private saved: boolean = false;
  private origin: Entry | null = null;
  private origImg: string = '';
  private pendingDrops: string[] = [];

  aboutToAppear(): void {
    const now: number = Date.now();
    if (this.editEntryId !== '') {
      const i: number = findEntryIndex(this.editEntryId);
      if (i >= 0) {
        this.origin = db().entries[i];
      }
    }
    const o: Entry | null = this.origin;
    if (o) {
      const idx: number = findEntryIndex(o.id);
      this.noText = 'NO.' + flightNum(idx + 1);
      this.timeTs = o.ts;
      this.timeText = this.fmtTime(o.ts);
      this.site = o.site;
      this.url = o.url || '';
      this.dur = o.dur;
      this.mood = o.mood;
      this.tags = o.tags.slice();
      this.note = o.note;
      this.origImg = o.img || '';
      this.imgPath = this.origImg;
    } else {
      this.noText = 'NO.' + flightNum(db().entries.length + 1);
      this.timeTs = now;
      this.timeText = this.fmtTime(now);
      // 网页快捷起飞：路线锁定为当时的具体页面网址，时长按停留时长固定不可改。
      this.url = this.initUrl || '';
      this.site = this.initSite || (this.url !== '' ? normSite(this.url) : '');
      if (this.lockDur()) {
        this.dur = Math.max(1, Math.round(this.initDur / 60000));
      } else if (this.initDur > 0) {
        const mins: number = Math.max(1, Math.round(this.initDur / 60000));
        let best: number = DURS[0];
        for (let i = 0; i < DURS.length; i++) {
          if (Math.abs(DURS[i] - mins) < Math.abs(best - mins)) {
            best = DURS[i];
          }
        }
        this.dur = best;
      }
    }
  }

  aboutToDisappear(): void {
    // 未保存时只清理本次新导入的图片；原记录图片和待删除的旧图片都不能误删。
    if (!this.saved && this.imgPath !== '' && this.imgPath !== this.origImg) {
      dropImg(this.imgPath);
    }
  }

  private lockRoute(): boolean {
    return this.editEntryId === '' && this.initUrl !== '';
  }

  private lockDur(): boolean {
    return this.editEntryId === '' && this.fixedDur;
  }

  private fmtTime(ts: number): string {
    const d = new Date(ts);
    return (d.getMonth() + 1) + '.' + pad(d.getDate()) + ' ' + WD[d.getDay()] + ' · ' +
      pad(d.getHours()) + ':' + pad(d.getMinutes());
  }

  private openTimePick(): void {
    const cur = new Date(this.timeTs);
    const start = new Date(2020, 0, 1);
    const end = new Date();
    const ui = this.getUIContext();
    ui.showDatePickerDialog({
      start: start,
      end: end,
      selected: cur,
      onDateAccept: (value: Date) => {
        const y: number = value.getFullYear();
        const mo: number = value.getMonth();
        const da: number = value.getDate();
        const base = new Date(y, mo, da, cur.getHours(), cur.getMinutes(), 0, 0);
        setTimeout(() => {
          ui.showTimePickerDialog({
            selected: base,
            useMilitaryTime: true,
            onAccept: (tv: TimePickerResult) => {
              const h: number = tv.hour as number;
              const mi: number = tv.minute as number;
              const ts: number = new Date(y, mo, da, h, mi, 0, 0).getTime();
              if (ts > Date.now() + 60000) {
                toast('不能选未来的时间');
                return;
              }
              this.timeTs = ts;
              this.timeText = this.fmtTime(ts);
              vibrate(10);
            }
          });
        }, 80);
      }
    });
  }

  private quickList(): string[] {
    const r: number = this.rev;
    return r < 0 ? [] : quickSites().slice(0, 3);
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
        if (old === this.origImg) {
          this.pendingDrops.push(old);
        } else {
          dropImg(old);
        }
      }
      vibrate(10);
    } catch (err) {
      toast('选择图片失败');
    }
  }

  private pasteSite(): void {
    try {
      const data: pasteboard.PasteData = pasteboard.getSystemPasteboard().getDataSync();
      const value: string = (data.getPrimaryText() || '').trim();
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

  private async onSave(): Promise<void> {
    const now: number = Date.now();
    const note: string = this.note.trim().slice(0, 120);
    const cleanSite: string = normSite(this.site !== '' ? this.site : this.url);
    const cleanUrl: string = this.url.trim().slice(0, 240);
    const o: Entry | null = this.origin;
    if (o) {
      // 编辑已有记录：更新原对象，不新增记录、不重复发放星尘。
      const i: number = findEntryIndex(o.id);
      if (i < 0) {
        toast('记录不存在');
        this.onClose();
        return;
      }
      const e: Entry = db().entries[i];
      e.ts = this.timeTs > 0 ? this.timeTs : now;
      e.dur = this.dur || 0;
      e.mood = this.mood;
      e.tags = this.tags.slice();
      e.note = note;
      e.site = cleanSite;
      e.url = cleanUrl;
      if (!e.dest) {
        e.dest = destFor(cleanSite, pick(DEST));
      }
      e.img = this.imgPath;
      const ok: boolean = await saveAsync();
      if (!ok) {
        e.ts = o.ts;
        e.dur = o.dur;
        e.mood = o.mood;
        e.tags = o.tags.slice();
        e.note = o.note;
        e.site = o.site;
        e.url = o.url || '';
        e.dest = o.dest;
        e.img = o.img;
        toast('保存失败，请重试');
        return;
      }
      this.saved = true;
      for (let j = 0; j < this.pendingDrops.length; j++) {
        dropImg(this.pendingDrops[j]);
      }
      this.onSaved(i, false, 0);
      return;
    }
    const before: number = flightDays();
    const entry: Entry = {
      id: 'e' + now + Math.floor(Math.random() * 1000),
      ts: this.timeTs > 0 ? this.timeTs : now,
      dur: this.dur || 0,
      mood: this.mood,
      tags: this.tags.slice(),
      note: note,
      site: cleanSite,
      url: cleanUrl,
      dest: destFor(cleanSite !== '' ? cleanSite : this.site, pick(DEST)),
      gate: pick(GATES),
      seat: pick(SEATS),
      hideTime: false,
      img: this.imgPath
    };
    db().entries.push(entry);
    const after: number = flightDays();
    const lit: boolean = after > before;
    const dust: number = 10 + (note ? 5 : 0);
    db().stardust += dust;
    const ok: boolean = await saveAsync();
    if (!ok) {
      db().entries.pop();
      db().stardust -= dust;
      toast('保存失败，请重试');
      return;
    }
    this.saved = true;
    this.onSaved(db().entries.length - 1, lit, dust);
  }

  @Builder
  fieldLabel(label: string, small: string) {
    Row() {
      Text(label)
        .fontSize(12.5)
        .fontWeight(FontWeight.Medium)
        .fontColor(cOverlay(0.86, this.rev))
      Blank()
      if (small) {
        Text(small)
          .fontSize(11)
          .fontWeight(FontWeight.Regular)
          .fontColor(cTxt3(this.rev))
      }
    }
    .width('100%')
    .alignItems(VerticalAlign.Bottom)
    .margin({ bottom: 5 })
  }

  build() {
    Column() {
      Scroll() {
        Column() {
          SheetHead({ kicker: 'FLIGHT LOG · ' + this.noText, onClose: () => this.onClose() })
          Text(this.origin ? '修改这次记录' : '记录这次起飞')
            .fontSize(22)
            .fontWeight(FontWeight.Bolder)
            .fontColor(cTxt(this.rev))
            .width('100%')
            .margin({ top: 2 })
          Row() {
            SymbolGlyph($r('sys.symbol.clock'))
              .fontSize(13)
              .fontColor([cTxt2(this.rev)])
            Text(this.timeText)
              .fontSize(12)
              .fontColor(cTxt2(this.rev))
              .margin({ left: 5 })
            Text('修改')
              .fontSize(10.5)
              .fontWeight(FontWeight.Bold)
              .fontColor(accentInk(this.rev))
              .padding({ left: 7, right: 7, top: 2, bottom: 2 })
              .borderRadius(999)
              .backgroundColor(accentA(0.14, this.rev))
              .margin({ left: 6 })
          }
          .width('100%')
          .padding({ top: 5, bottom: 5 })
          .margin({ top: 1, bottom: 3 })
          .borderRadius(10)
          .onClick(() => {
            vibrate(8);
            this.openTimePick();
          })

          Column() {
            if (this.lockDur()) {
              // 网页快捷起飞 / 退出网页后记一笔：时长由停留时长决定，不可自行选择。
              this.fieldLabel('飞了多久', '按网页停留时长固定')
              Row() {
                SymbolGlyph($r('sys.symbol.clock'))
                  .fontSize(15)
                  .fontColor([accentInk(this.rev)])
                Text('停留 ' + this.durLabel(this.dur))
                  .fontSize(13.5)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(accentInk(this.rev))
                  .margin({ left: 7 })
                  .layoutWeight(1)
                Text('已固定')
                  .fontSize(11)
                  .fontColor(accentA(0.72, this.rev))
              }
              .width('100%')
              .padding({ left: 14, right: 14, top: 11, bottom: 11 })
              .borderRadius(14)
              .backgroundColor(accentA(0.10, this.rev))
              .border({ width: 1, color: accentA(0.32, this.rev) })
              .alignItems(VerticalAlign.Center)
            } else {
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
                      full: true,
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
          }
          .width('100%')
          .margin({ bottom: 9 })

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
                        ? { angle: 145, colors: [['#FF9CAD', 0], [accent(this.rev), 0.72]] }
                        : { angle: 145, colors: [[cOverlay(0.13, this.rev), 0], [cOverlay(0.13, this.rev), 1]] })
                      .border({ width: 1, color: this.mood === m ? cOverlay(0.0, this.rev) : cOverlay(0.07, this.rev) })
                      .shadow(this.mood === m
                        ? { radius: 9, color: accentA(0.6, this.rev), offsetY: 4 }
                        : { radius: 0, color: '#00000000' })
                      .animation({ duration: 180, curve: Curve.EaseOut })
                  }
                  .width(35)
                  .height(35)
                  .borderRadius(17.5)
                  .backgroundColor(this.mood === m ? accentA(0.16, this.rev) : '#00000000')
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
              .fontColor(accentInk(this.rev))
              .letterSpacing(1.8)
              .margin({ top: 5 })
          }
          .width('100%')
          .alignItems(HorizontalAlign.Center)
          .margin({ bottom: 9 })

          Column() {
            if (this.lockRoute()) {
              // 网页快捷起飞：记录当下看到的具体页面网址，而不是手动编辑的路线。
              this.fieldLabel('起飞的路线', '当前页面网址')
              Column() {
                Text(this.url)
                  .fontSize(12.5)
                  .fontColor(cTxt(this.rev))
                  .width('100%')
                  .maxLines(2)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                Text('当前页面 · ' + siteLabel(this.site))
                  .fontSize(11)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(accentInk(this.rev))
                  .width('100%')
                  .margin({ top: 4 })
              }
              .width('100%')
              .alignItems(HorizontalAlign.Start)
              .padding({ left: 14, right: 14, top: 11, bottom: 11 })
              .borderRadius(14)
              .backgroundColor(cInputBg(this.rev))
            } else {
              this.fieldLabel('起飞的路线', '')
              Row() {
                TextInput({ text: this.site, placeholder: '' })
                  .layoutWeight(1)
                  .height(42)
                  .fontSize(14.5)
                  .fontColor(cTxt(this.rev))
                  .placeholderColor(cTxt3(this.rev))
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
                    // 手动改了路线，旧的页面网址不再适用。
                    this.url = '';
                  })
                PasteButton({ icon: PasteIconStyle.LINES, text: PasteDescription.PASTE, buttonType: ButtonType.Capsule })
                  .fontSize(14)
                  .fontColor(cTxt(this.rev))
                  .height(40)
                  .padding({ left: 12, right: 12 })
                  .backgroundColor(cCard2(this.rev))
                  .onClick((event: ClickEvent, result: PasteButtonOnClickResult) => {
                    if (result === PasteButtonOnClickResult.SUCCESS) {
                      this.pasteSite();
                    } else {
                      toast('请长按输入框粘贴');
                    }
                  })
              }
              .width('100%')
              .height(42)
              .backgroundColor(cInputBg(this.rev))
              .borderRadius(14)
              .border({ width: 1, color: this.siteFocus ? accentA(0.65, this.rev) : cOverlay(0.0, this.rev) })
              .animation({ duration: 180, curve: Curve.EaseOut })
              .alignItems(VerticalAlign.Center)
              if (this.url !== '' && this.origin !== null) {
                Text('当前网址：' + this.url)
                  .fontSize(11)
                  .fontColor(cTxt2(this.rev))
                  .width('100%')
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                  .margin({ top: 5 })
              }
              Flex({ wrap: FlexWrap.Wrap }) {
                ForEach(this.quickList(), (s: string) => {
                  Chip({
                    label: siteLabel(s),
                    on: this.quickOn(s),
                    fontSize: 12,
                    padH: 12,
                    padV: 6,
                    onTap: () => {
                      this.site = this.quickOn(s) ? '' : s;
                      this.url = '';
                      vibrate(8);
                    }
                  })
                    .margin({ right: 7, top: 5 })
                }, (s: string) => 'q-' + s + '-' + siteLabel(s))
                Text('＋ 添加路线')
                  .fontSize(12)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(accentInk(this.rev))
                  .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                  .borderRadius(999)
                  .border({ width: 1, color: accentA(0.38, this.rev), style: BorderStyle.Dashed })
                  .backgroundColor(accentA(0.12, this.rev))
                  .margin({ right: 7, top: 5 })
                  .onClick(() => {
                    vibrate(8);
                    this.onAddSite();
                  })
              }
              .width('100%')
            }
          }
          .width('100%')
          .margin({ bottom: 9 })

          Column() {
            this.fieldLabel('图片', '')
            if (this.imgPath !== '') {
              Stack({ alignContent: Alignment.TopEnd }) {
                Image('file://' + this.imgPath)
                  .width(64)
                  .height(64)
                  .borderRadius(16)
                  .objectFit(ImageFit.Cover)
                  .backgroundColor(cInputBg(this.rev))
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
                  if (old === this.origImg) {
                    if (old !== '') {
                      this.pendingDrops.push(old);
                    }
                  } else if (old !== '') {
                    dropImg(old);
                  }
                  vibrate(8);
                })
              }
              .width(64)
              .height(64)
            } else {
              Stack({ alignContent: Alignment.Center }) {
                SymbolGlyph($r('sys.symbol.picture'))
                  .fontSize(28)
                  .fontColor([cTxt(this.rev)])
              }
              .width(64)
              .height(64)
              .borderRadius(16)
              .backgroundColor(cInputBg(this.rev))
              .border({ width: 1, color: cTxtA(0.25, this.rev), style: BorderStyle.Dashed })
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
              .height(54)
              .fontSize(14.5)
              .fontColor(cTxt(this.rev))
              .placeholderColor(cTxt3(this.rev))
              .backgroundColor(cInputBg(this.rev))
              .borderRadius(14)
              .border({ width: 1, color: this.noteFocus ? accentA(0.65, this.rev) : cOverlay(0.0, this.rev) })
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
          .margin({ bottom: 9 })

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
                      full: true,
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
          .margin({ bottom: 4 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding({ left: 18, right: 18, top: 12, bottom: 8 })
      }
      .layoutWeight(1)
      .width('100%')
      .align(Alignment.Top)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)

      Row() {
        AmberBtn({ label: this.origin ? '保存修改' : '保存这次记录', onTap: () => this.onSave() })
      }
      .width('100%')
      .padding({ left: 18, right: 18, top: 6, bottom: 12 })
    }
    .width('100%')
    .height('94%')
    .backgroundColor(cSheet(this.rev))
    .borderRadius({ topLeft: 32, topRight: 32 })
    .clip(true)
  }
}
