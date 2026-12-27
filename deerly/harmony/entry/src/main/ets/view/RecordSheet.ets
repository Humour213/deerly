import { curves } from '@kit.ArkUI';
import { DEST, Entry, GATES, MOOD_LABELS, SEATS, db, destFor, findEntryIndex, flightNum, normSite, pick, saveAsync, flightDays, toast, haptic, accentInk, accentA, cRaised, cTxt, cTxtA, cTxt2, cTxt3, cSheet, cInputBg, cOverlay } from '../common/Data';
import { AmberBtn, PickSlider, SheetHead } from './Bits';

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
  initSite: string = '';
  initDur: number = 0;
  initUrl: string = '';
  fixedDur: boolean = false;
  editEntryId: string = '';
  @StorageLink('rev') rev: number = 0;
  @State hPos: number = 0;
  @State mPos: number = 30;
  @State mood: number = 4;
  @State note: string = '';
  @State noteFocus: boolean = false;
  @State wheelBusy: boolean = false;
  @State contentH: number = 0;
  @State viewH: number = 0;
  private fixedSec: number = 0;
  private fixedMin: number = 0;
  private noText: string = '';
  private site: string = '';
  private url: string = '';
  private origin: Entry | null = null;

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

  private lockDur(): boolean {
    return this.editEntryId === '' && this.fixedDur;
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
      e.dur = dur;
      e.mood = this.mood;
      e.note = note;
      e.site = cleanSite;
      e.url = cleanUrl;
      if (!e.dest) {
        e.dest = destFor(cleanSite, pick(DEST));
      }
      const ok: boolean = await saveAsync();
      if (!ok) {
        e.dur = prevDur;
        e.mood = prevMood;
        e.note = prevNote;
        e.site = prevSite;
        e.url = prevUrl;
        e.dest = prevDest;
        toast('保存失败，请重试');
        return;
      }
      haptic('success');
      this.onSaved(i, false, 0);
      return;
    }
    const before: number = flightDays();
    const entry: Entry = {
      id: 'e' + now + Math.floor(Math.random() * 1000),
      ts: now,
      dur: dur,
      mood: this.mood,
      tags: [],
      note: note,
      site: cleanSite,
      url: cleanUrl,
      dest: destFor(cleanSite, pick(DEST)),
      gate: pick(GATES),
      seat: pick(SEATS),
      hideTime: false,
      img: ''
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
    haptic('success');
    this.onSaved(db().entries.length - 1, lit, dust);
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

  build() {
    Scroll() {
      Column() {
        SheetHead({ kicker: 'FLIGHT LOG · ' + this.noText, onClose: () => this.onClose() })
        Text('记录起飞')
          .fontSize(23)
          .fontWeight(FontWeight.Bolder)
          .fontColor(cTxt(this.rev))
          .width('100%')
          .margin({ top: 6 })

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

        Row() {
          AmberBtn({ label: this.origin ? '保存修改' : '保存这次记录', onTap: () => { this.onSave(); } })
        }
        .width('100%')
        .margin({ top: 20 })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding({ left: 18, right: 18, top: 12, bottom: 26 })
      .onAreaChange((oldV: Area, newV: Area) => {
        const h: string = newV.height.toString();
        this.contentH = parseFloat(h);
      })
    }
    .width('100%')
    .constraintSize({ maxHeight: '94%' })
    .backgroundColor(cSheet(this.rev))
    .borderRadius({ topLeft: 32, topRight: 32 })
    .clip(true)
    .scrollBar(BarState.Off)
    .edgeEffect(this.canScroll() ? EdgeEffect.Spring : EdgeEffect.None)
    .enableScrollInteraction(this.canScroll() && !this.wheelBusy)
    .onAreaChange((oldV: Area, newV: Area) => {
      const h: string = newV.height.toString();
      this.viewH = parseFloat(h);
    })
  }
}
