import { common } from '@kit.AbilityKit';
import { pasteboard } from '@kit.BasicServicesKit';
import { fileIo as fs } from '@kit.CoreFileKit';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { curves } from '@kit.ArkUI';
import { DEST, Entry, GATES, MOOD_LABELS, SEATS, TAGS, db, destFor, dropImg, findEntryIndex, flightNum, normSite, pick, quickSites, saveAsync, flightDays, siteLabel, toast, haptic, accentInk, accentA, cCard2, cRaised, cTxt, cTxtA, cTxt2, cTxt3, cSheet, cInputBg, cOverlay } from '../common/Data';
import { AmberBtn, Chip, PickSlider, SheetHead } from './Bits';

const WHEEL_SPACING: number = 40;

@Component
struct WheelColumn {
  @StorageLink('rev') rev: number = 0;
  @Link pos: number;
  total: number = 60;
  onBusy: (b: boolean) => void = (b: boolean) => {};
  private startPos: number = 0;
  private lastTick: number = 0;

  private wrap(n: number): number {
    const r: number = n % this.total;
    return r < 0 ? r + this.total : r;
  }

  private frac(): number {
    return this.pos - Math.round(this.pos);
  }

  private dist(k: number): number {
    return Math.abs(k - this.frac());
  }

  private slotAlpha(k: number): number {
    const w: number = Math.max(0, 1 - this.dist(k));
    return 0.40 + 0.60 * w;
  }

  private slotSize(k: number): number {
    const w: number = Math.max(0, 1 - this.dist(k));
    return 20 + 28 * w;
  }

  private tick(): void {
    const cur: number = Math.round(this.pos);
    if (cur !== this.lastTick) {
      this.lastTick = cur;
      haptic('select');
    }
  }

  private snap(): void {
    const target: number = Math.round(this.pos);
    this.getUIContext().animateTo({ duration: 260, curve: curves.cubicBezierCurve(0.22, 1, 0.36, 1) }, () => {
      this.pos = target;
    });
  }

  @Builder
  slot(k: number) {
    Text('' + this.wrap(Math.round(this.pos) + k))
      .fontSize(this.slotSize(k))
      .fontWeight(FontWeight.Medium)
      .fontColor(cTxtA(this.slotAlpha(k), this.rev))
      .translate({ y: (k - this.frac()) * WHEEL_SPACING + this.slotSize(k) * 0.06 })
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      this.slot(-2)
      this.slot(-1)
      this.slot(0)
      this.slot(1)
      this.slot(2)
    }
    .width('100%')
    .height('100%')
    .clip(true)
    .priorityGesture(
      PanGesture({ fingers: 1, direction: PanDirection.Vertical, distance: 1 })
        .onActionStart(() => {
          this.startPos = this.pos;
          this.lastTick = Math.round(this.pos);
          this.onBusy(true);
        })
        .onActionUpdate((e: GestureEvent) => {
          this.pos = this.startPos - e.offsetY / WHEEL_SPACING;
          this.tick();
        })
        .onActionEnd(() => {
          this.snap();
          this.onBusy(false);
        })
        .onActionCancel(() => {
          this.snap();
          this.onBusy(false);
        })
    )
  }
}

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
  // 固定表头高度：由 onAreaChange 实测，作为滚动内容顶部占位。
  @State headH: number = 96;
  @State hPos: number = 0;
  @State mPos: number = 30;
  @State mood: number = 4;
  @State note: string = '';
  @State tags: string[] = [];
  @State site: string = '';
  @State url: string = '';
  @State imgPath: string = '';
  @State noteFocus: boolean = false;
  @State siteFocus: boolean = false;
  @State wheelBusy: boolean = false;
  @State contentH: number = 0;
  @State viewH: number = 0;
  private fixedSec: number = 0;
  private fixedMin: number = 0;
  private noText: string = '';
  private origin: Entry | null = null;
  private origImg: string = '';
  private pendingDrops: string[] = [];
  private saved: boolean = false;

  aboutToAppear(): void {
    if (this.editEntryId !== '') {
      const i: number = findEntryIndex(this.editEntryId);
      if (i >= 0) {
        this.origin = db().entries[i];
      }
    }
    const o: Entry | null = this.origin;
    if (o) {
      this.noText = 'NO.' + flightNum(findEntryIndex(o.id) + 1);
      this.site = o.site;
      this.url = o.url || '';
      const mins: number = Math.max(0, o.dur);
      this.hPos = Math.floor(mins / 60);
      this.mPos = mins % 60;
      this.mood = o.mood >= 1 && o.mood <= 5 ? o.mood : 1;
      this.note = o.note;
      this.tags = o.tags ? o.tags.slice() : [];
      this.origImg = o.img || '';
      this.imgPath = this.origImg;
      return;
    }
    this.noText = 'NO.' + flightNum(db().entries.length + 1);
    this.site = this.initSite || '';
    this.url = this.initUrl || '';
    if (this.site === '' && this.url !== '') {
      this.site = normSite(this.url);
    }
    if (this.lockDur()) {
      this.fixedSec = Math.max(1, Math.round(this.initDur / 1000));
      this.fixedMin = Math.max(1, Math.round(this.initDur / 60000));
      return;
    }
    let mins: number = 30;
    if (this.initDur > 0) {
      mins = Math.max(0, Math.round(this.initDur / 60000));
    }
    mins = Math.min(mins, 23 * 60 + 59);
    this.hPos = Math.floor(mins / 60);
    this.mPos = mins % 60;
  }

  aboutToDisappear(): void {
    // 未保存时只清理本次新导入的图片；原记录图片和待删除的旧图片都不能误删。
    if (!this.saved && this.imgPath !== '' && this.imgPath !== this.origImg) {
      dropImg(this.imgPath);
    }
  }

  private lockDur(): boolean {
    return this.editEntryId === '' && this.fixedDur;
  }

  private lockRoute(): boolean {
    return this.editEntryId === '' && this.initUrl !== '';
  }

  private canScroll(): boolean {
    return this.contentH > this.viewH + 0.5;
  }

  private wrap(n: number, total: number): number {
    const r: number = n % total;
    return r < 0 ? r + total : r;
  }

  private durOf(): number {
    if (this.lockDur()) {
      return this.fixedMin;
    }
    return this.wrap(Math.round(this.hPos), 24) * 60 + this.wrap(Math.round(this.mPos), 60);
  }

  private fixedMm(): string {
    const mm: number = Math.floor(this.fixedSec / 60);
    return mm < 10 ? '0' + mm : '' + mm;
  }

  private fixedSs(): string {
    const ss: number = this.fixedSec % 60;
    return ss < 10 ? '0' + ss : '' + ss;
  }

  private quickList(): string[] {
    const r: number = this.rev;
    return r < 0 ? [] : quickSites().slice(0, 3);
  }

  private quickOn(s: string): boolean {
    return normSite(this.site) === s;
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
      this.url = '';
    } catch (err) {
      toast('请长按输入框粘贴');
    }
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
  }

  private tagRows(): string[][] {
    const rows: string[][] = [];
    for (let i = 0; i < TAGS.length; i += 3) {
      rows.push(TAGS.slice(i, i + 3));
    }
    return rows;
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
    } catch (err) {
      toast('选择图片失败');
    }
  }

  private async onSave(): Promise<void> {
    const now: number = Date.now();
    const note: string = this.note.trim().slice(0, 120);
    const cleanSite: string = normSite(this.site !== '' ? this.site : this.url);
    const cleanUrl: string = this.url.trim().slice(0, 240);
    const dur: number = this.durOf();
    const o: Entry | null = this.origin;
    if (o) {
      const i: number = findEntryIndex(o.id);
      if (i < 0) {
        toast('记录不存在');
        this.onClose();
        return;
      }
      const e: Entry = db().entries[i];
      const prevDur: number = e.dur;
      const prevMood: number = e.mood;
      const prevNote: string = e.note;
      const prevSite: string = e.site;
      const prevUrl: string = e.url || '';
      const prevDest: string = e.dest;
      const prevTags: string[] = e.tags ? e.tags.slice() : [];
      const prevImg: string = e.img || '';
      e.dur = dur;
      e.mood = this.mood;
      e.note = note;
      e.tags = this.tags.slice();
      e.site = cleanSite;
      e.url = cleanUrl;
      if (!e.dest) {
        e.dest = destFor(cleanSite, pick(DEST));
      }
      e.img = this.imgPath;
      const ok: boolean = await saveAsync();
      if (!ok) {
        e.dur = prevDur;
        e.mood = prevMood;
        e.note = prevNote;
        e.tags = prevTags;
        e.site = prevSite;
        e.url = prevUrl;
        e.dest = prevDest;
        e.img = prevImg;
        toast('保存失败，请重试');
        return;
      }
      this.saved = true;
      haptic('success');
      for (let j = 0; j < this.pendingDrops.length; j++) {
        dropImg(this.pendingDrops[j]);
      }
      this.onSaved(i, false, 0);
      return;
    }
    const before: number = flightDays();
    const entry: Entry = {
      id: 'e' + now + Math.floor(Math.random() * 1000),
      ts: now,
      dur: dur,
      mood: this.mood,
      tags: this.tags.slice(),
      note: note,
      site: cleanSite,
      url: cleanUrl,
      dest: destFor(cleanSite, pick(DEST)),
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
    haptic('success');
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
    .margin({ bottom: 6 })
  }

  @Builder
  wheelCard() {
    Column() {
      Stack({ alignContent: Alignment.Center }) {
        Row()
          .width('100%')
          .height(62)
          .borderRadius(16)
          .backgroundColor(cOverlay(0.07, this.rev))
        Row() {
          WheelColumn({ total: 24, pos: $hPos, onBusy: (b: boolean) => { this.wheelBusy = b; } })
            .layoutWeight(1)
            .height('100%')
          Text(':')
            .width(46)
            .textAlign(TextAlign.Center)
            .fontSize(40)
            .fontWeight(FontWeight.Medium)
            .fontColor(cTxtA(0.42, this.rev))
            .translate({ y: -2 })
          WheelColumn({ total: 60, pos: $mPos, onBusy: (b: boolean) => { this.wheelBusy = b; } })
            .layoutWeight(1)
            .height('100%')
        }
        .width('100%')
        .height('100%')
        .alignItems(VerticalAlign.Center)
      }
      .width('100%')
      .height(136)
      .clip(true)
    }
    .width('100%')
    .height(152)
    .justifyContent(FlexAlign.Center)
    .padding({ left: 26, right: 26 })
    .borderRadius(24)
    .backgroundColor(cRaised(this.rev))
    .border({ width: 1, color: cOverlay(0.055, this.rev) })
    .margin({ top: 12 })
    .clip(true)
  }

  @Builder
  fixedCard() {
    Row() {
      Text(this.fixedMm())
        .fontSize(70)
        .fontWeight(FontWeight.Medium)
        .fontColor(cTxt(this.rev))
        .translate({ y: 4 })
      Text(':')
        .fontSize(48)
        .fontWeight(FontWeight.Medium)
        .fontColor(cTxtA(0.42, this.rev))
        .margin({ left: 16, right: 16 })
        .translate({ y: -1 })
      Text(this.fixedSs())
        .fontSize(70)
        .fontWeight(FontWeight.Medium)
        .fontColor(cTxt(this.rev))
        .translate({ y: 4 })
    }
    .width('100%')
    .height(152)
    .justifyContent(FlexAlign.Center)
    .alignItems(VerticalAlign.Center)
    .borderRadius(24)
    .backgroundColor(cRaised(this.rev))
    .border({ width: 1, color: cOverlay(0.055, this.rev) })
    .margin({ top: 12 })
  }

  @Builder
  routeBlock() {
    Column() {
        this.fieldLabel('起飞路线', '')
        Row() {
          TextInput({ text: this.site, placeholder: '例如 example.com' })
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
              }
            })
              .margin({ right: 7, top: 6 })
          }, (s: string) => 'q-' + s + '-' + siteLabel(s))
          Text('＋ 添加路线')
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor(accentInk(this.rev))
            .padding({ left: 12, right: 12, top: 6, bottom: 6 })
            .borderRadius(999)
            .border({ width: 1, color: accentA(0.38, this.rev), style: BorderStyle.Dashed })
            .backgroundColor(accentA(0.12, this.rev))
            .margin({ right: 7, top: 6 })
            .onClick(() => {
              this.onAddSite();
            })
        }
        .width('100%')
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .margin({ top: 18 })
  }

  @Builder
  tagBlock() {
    Column() {
      this.fieldLabel('标签', '')
      ForEach(this.tagRows(), (row: string[]) => {
        Row({ space: 8 }) {
          ForEach(row, (t: string) => {
            Column() {
              Chip({
                label: '#' + t,
                on: this.hasTag(t),
                fontSize: 12.5,
                padH: 4,
                padV: 8,
                full: true,
                onTap: () => this.toggleTag(t)
              })
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Center)
          }, (t: string) => 'tag-' + t)
        }
        .width('100%')
        .margin({ bottom: 8 })
      }, (row: string[]) => 'tagrow-' + row.join('|'))
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .margin({ top: 10 })
  }

  @Builder
  imageBlock() {
    // 左说明、右缩略图 / 添加钮放在同一行，不再让小方块独占一行、右侧大面积留白。
    Row() {
      Column() {
        Text('图片')
          .fontSize(12.5)
          .fontWeight(FontWeight.Medium)
          .fontColor(cOverlay(0.86, this.rev))
        Text(this.imgPath !== '' ? '已添加 1 张，点右上角可移除' : '给这次起飞配张图（可选）')
          .fontSize(11)
          .fontColor(cTxt3(this.rev))
          .lineHeight(16)
          .margin({ top: 3 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .margin({ right: 12 })

      if (this.imgPath !== '') {
        Stack({ alignContent: Alignment.TopEnd }) {
          Image('file://' + this.imgPath)
            .width(60)
            .height(60)
            .borderRadius(16)
            .objectFit(ImageFit.Cover)
            .backgroundColor(cInputBg(this.rev))
          Stack() {
            SymbolGlyph($r('sys.symbol.xmark'))
              .fontSize(11)
              .fontColor(['#FFFFFF'])
          }
          .width(22)
          .height(22)
          .borderRadius(11)
          .backgroundColor('rgba(0,0,0,0.62)')
          .margin({ top: 5, right: 5 })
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
          })
        }
        .width(60)
        .height(60)
      } else {
        Stack({ alignContent: Alignment.Center }) {
          SymbolGlyph($r('sys.symbol.picture'))
            .fontSize(26)
            .fontColor([cTxt(this.rev)])
        }
        .width(60)
        .height(60)
        .borderRadius(16)
        .backgroundColor(cInputBg(this.rev))
        .border({ width: 1, color: cTxtA(0.25, this.rev), style: BorderStyle.Dashed })
        .onClick(() => {
          this.pickImage();
        })
      }
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
    .margin({ top: 12 })
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      Scroll() {
        Column() {
          Column().height(this.headH)
        if (this.lockDur()) {
          this.fixedCard()
        } else {
          this.wheelCard()
        }

        TextArea({ text: this.note, placeholder: '写点什么…' })
          .width('100%')
          .height(86)
          .fontSize(14.5)
          .fontColor(cTxt(this.rev))
          .placeholderColor(cTxt3(this.rev))
          .backgroundColor(cInputBg(this.rev))
          .borderRadius(16)
          .border({ width: 1, color: this.noteFocus ? accentA(0.65, this.rev) : cOverlay(0.0, this.rev) })
          .padding({ left: 13, right: 13, top: 11, bottom: 11 })
          .animation({ duration: 180, curve: Curve.EaseOut })
          .maxLength(120)
          .margin({ top: 20 })
          .onFocus(() => {
            this.noteFocus = true;
          })
          .onBlur(() => {
            this.noteFocus = false;
          })
          .onChange((v: string) => {
            this.note = v;
          })

        PickSlider({
          labels: MOOD_LABELS,
          value: this.mood - 1,
          hintLeft: '空虚',
          hintRight: '尽兴',
          onPick: (i: number) => {
            this.mood = i + 1;
          }
        })
          .margin({ top: 18 })

        // 快捷起飞（网页快捷记录 / 退出网页后记一笔）保持简洁：不显示路线输入、标签与图片。
        if (!this.lockRoute()) {
          this.routeBlock()
          this.tagBlock()
          this.imageBlock()
        }

        Row() {
          AmberBtn({ label: this.origin ? '保存修改' : '保存这次记录', onTap: () => { this.onSave(); } })
        }
        .width('100%')
        .margin({ top: 22 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding({ left: 18, right: 18, bottom: 26 })
        .onAreaChange((oldV: Area, newV: Area) => {
          const h: string = newV.height.toString();
          this.contentH = parseFloat(h);
        })
      }
      .width('100%')
      .scrollBar(BarState.Off)
      .edgeEffect(this.canScroll() ? EdgeEffect.Spring : EdgeEffect.None)
      .enableScrollInteraction(this.canScroll() && !this.wheelBusy)
      .onAreaChange((oldV: Area, newV: Area) => {
        const h: string = newV.height.toString();
        this.viewH = parseFloat(h);
      })

      Column() {
        SheetHead({ kicker: 'FLIGHT LOG · ' + this.noText, onClose: () => this.onClose() })
        Text('记录起飞')
          .fontSize(23)
          .fontWeight(FontWeight.Bolder)
          .fontColor(cTxt(this.rev))
          .width('100%')
          .margin({ top: 6 })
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
    .constraintSize({ maxHeight: '94%' })
    .backgroundColor(cSheet(this.rev))
    .borderRadius({ topLeft: 32, topRight: 32 })
    .clip(true)
  }
}
