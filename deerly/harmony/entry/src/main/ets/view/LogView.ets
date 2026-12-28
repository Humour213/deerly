import {C_DANGER, Entry, MOODS, WD, db, dayKey, fmtDur, fmtHM, fmtWhen, haptic, isDay, logArtOf, pad, siteLabel, todayKey, vibrate, weekInfo, accentInk, accentA, cTxt, cTxtA, cTxt2, cTxt3, cCard, cCard2, cCardDown, cInputBg, cOverlay, pressScale, pressCurve} from '../common/Data';
import { SiteIcon } from './Bits';

interface CalCell {
  key: string;
  day: number;
  blank: boolean;
  count: number;
  today: boolean;
  future: boolean;
}

function logMetaOf(e: Entry): string {
  const d = new Date(e.ts);
  return (d.getMonth() + 1) + '.' + pad(d.getDate()) + ' ' + WD[d.getDay()] + ' ' + fmtHM(e.ts) + ' · ' + MOODS[e.mood] +
    (e.dur ? ' · ' + fmtDur(e.dur) : '');
}

/** 可左滑删除、右滑编辑的记录行：第一次滑开露出按钮，再滑一次或点按钮才触发。 */
@Component
struct LogRow {
  @StorageLink('rev') rev: number = 0;
  @Prop entry: Entry = {
    id: '', ts: 0, dur: 0, mood: 4, tags: [], note: '', site: '', url: '', dest: '', gate: '', seat: '', hideTime: false, img: ''
  };
  @Prop @Watch('onOpenChange') openDel: string = '';
  @Prop @Watch('onOpenChange') openEdit: string = '';
  onOpenRow: (id: string) => void = (id: string) => {};
  onOpenEditRow: (id: string) => void = (id: string) => {};
  onCloseRow: () => void = () => {};
  onOpenPass: (id: string) => void = (id: string) => {};
  onDelete: (id: string) => void = (id: string) => {};
  onEdit: (id: string) => void = (id: string) => {};
  @State x: number = 0;
  @State downLog: string = '';
  @State dragging: boolean = false;
  // 二次滑动到位时给图标一点反馈：对应按钮放大 + 图标左右摆动。
  @State armedView: number = 0;
  @State editRot: number = 0;
  @State delRot: number = 0;
  private startBase: number = 0;
  private armed: number = 0;

  onOpenChange(): void {
    // 手势进行中不回弹，避免与拖动打架造成双次滑动。
    if (this.dragging) {
      return;
    }
    this.armedView = 0;
    this.x = this.openDel === this.entry.id ? -76 : (this.openEdit === this.entry.id ? 76 : 0);
  }

  // 图标摆动：来回 4 次后回正（dir > 0 摆动编辑，dir < 0 摆动删除）。
  private wiggle(dir: number, step: number): void {
    if (step <= 0) {
      this.getUIContext().animateTo({ duration: 80, curve: Curve.EaseOut }, () => {
        if (dir > 0) {
          this.editRot = 0;
        } else {
          this.delRot = 0;
        }
      });
      return;
    }
    const target: number = step % 2 === 0 ? -12 : 12;
    this.getUIContext().animateTo({ duration: 65, curve: Curve.EaseInOut, onFinish: () => this.wiggle(dir, step - 1) }, () => {
      if (dir > 0) {
        this.editRot = target;
      } else {
        this.delRot = target;
      }
    });
  }

  // 超过展开位置后越拉越沉，最多再拉出 18vp，避免「撞墙」的生硬阻尼。
  private rubber(raw: number): number {
    const open: number = 76;
    const over: number = 18;
    if (raw < -open) {
      return -open - Math.min(over, (-open - raw) * 0.28);
    }
    if (raw > open) {
      return open + Math.min(over, (raw - open) * 0.28);
    }
    return raw;
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Row() {
        Column({ space: 1 }) {
          SymbolGlyph($r('sys.symbol.square_and_pencil'))
            .fontSize(18)
            .fontColor([cTxt(this.rev)])
            .rotate({ angle: this.editRot })
            .animation({ duration: 60, curve: Curve.EaseInOut })
          Text('编辑')
            .fontSize(10)
            .fontWeight(FontWeight.Medium)
            .fontColor(cTxt(this.rev))
        }
        .width(52)
        .height(52)
        .justifyContent(FlexAlign.Center)
        .borderRadius(26)
        .backgroundColor('#FF9F0A')
        .scale({ x: this.armedView === 1 ? 1.14 : 1, y: this.armedView === 1 ? 1.14 : 1 })
        .animation({ duration: 180, curve: Curve.EaseOut })
        .onClick(() => {
          this.onCloseRow();
          this.onEdit(this.entry.id);
        })

        Blank()

        Column({ space: 1 }) {
          SymbolGlyph($r('sys.symbol.trash_fill'))
            .fontSize(18)
            .fontColor([cTxt(this.rev)])
            .rotate({ angle: this.delRot })
            .animation({ duration: 60, curve: Curve.EaseInOut })
          Text('删除')
            .fontSize(10)
            .fontWeight(FontWeight.Medium)
            .fontColor(cTxt(this.rev))
        }
        .width(52)
        .height(52)
        .justifyContent(FlexAlign.Center)
        .borderRadius(26)
        .backgroundColor(C_DANGER)
        .scale({ x: this.armedView === -1 ? 1.14 : 1, y: this.armedView === -1 ? 1.14 : 1 })
        .animation({ duration: 180, curve: Curve.EaseOut })
        .onClick(() => {
          this.onCloseRow();
          this.onDelete(this.entry.id);
        })
      }
      .width('100%')
      .padding({ left: 12, right: 12 })
      .alignItems(VerticalAlign.Center)

      Row() {
        if (this.entry.img) {
          Image('file://' + this.entry.img)
            .width(52)
            .height(52)
            .borderRadius(13)
            .objectFit(ImageFit.Cover)
            .backgroundColor(cCard2(this.rev))
        } else if (this.entry.site) {
          SiteIcon({ site: this.entry.site, label: siteLabel(this.entry.site), sz: 52 })
        } else {
          Stack() {
            Text((this.entry.dest || '鹿').slice(0, 1))
              .fontSize(23)
              .fontWeight(FontWeight.Bolder)
              .fontColor(cTxt(this.rev))
          }
          .width(52)
          .height(52)
          .borderRadius(13)
          .linearGradient({ angle: 150, colors: logArtOf(this.entry.dest, this.rev) })
        }

        Column() {
          Text(logMetaOf(this.entry))
            .fontSize(9.5)
            .fontColor(cTxt2(this.rev))
            .letterSpacing(0.3)
          if (this.entry.note) {
            Text(this.entry.note)
              .fontSize(14.5)
              .fontWeight(FontWeight.Medium)
              .fontColor(cTxt(this.rev))
              .lineHeight(22)
              .margin({ top: 4 })
          }

          Flex({ wrap: FlexWrap.Wrap }) {
            Text('→ ' + this.entry.dest)
              .fontSize(10.5)
              .fontColor(accentInk(this.rev))
              .backgroundColor(accentA(0.13, this.rev))
              .padding({ left: 9, right: 9, top: 2, bottom: 2 })
              .borderRadius(999)
              .margin({ right: 6, top: 6 })
            if (this.entry.site || this.entry.url) {
              Text(this.entry.url || this.entry.site)
                .fontSize(10.5)
                .fontColor(isDay(this.rev) ? '#007AFF' : '#64D2FF')
                .backgroundColor(isDay(this.rev) ? 'rgba(0,122,255,0.10)' : 'rgba(10,132,255,0.16)')
                .padding({ left: 9, right: 9, top: 2, bottom: 2 })
                .borderRadius(999)
                .margin({ right: 6, top: 6 })
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .constraintSize({ maxWidth: 220 })
            }
            ForEach(this.entry.tags || [], (t: string) => {
              Text('#' + t)
                .fontSize(10.5)
                .fontColor(cTxt2(this.rev))
                .backgroundColor(cOverlay(0.08, this.rev))
                .padding({ left: 9, right: 9, top: 2, bottom: 2 })
                .borderRadius(999)
                .margin({ right: 6, top: 6 })
            }, (t: string) => this.entry.id + '-' + t)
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
      .backgroundColor(this.downLog === this.entry.id ? cCardDown(this.rev) : cCard(this.rev))
      .border({ width: 1, color: cOverlay(0.05, this.rev) })
      .translate({ x: this.x })
      // 拖动时关闭动画跟手，松手回弹时才启用 180ms 缓动。
      .animation({ duration: this.dragging ? 0 : 180, curve: Curve.EaseOut })
      .onTouch((ev: TouchEvent) => {
        if (ev.type === TouchType.Down) {
          this.downLog = this.entry.id;
        } else if (ev.type === TouchType.Up || ev.type === TouchType.Cancel) {
          this.downLog = '';
        }
      })
      .onClick(() => {
        if (this.x !== 0) {
          this.onCloseRow();
          return;
        }
        this.onOpenPass(this.entry.id);
      })
    }
    .width('100%')
    .borderRadius(20)
    .clip(true)
    .priorityGesture(
      PanGesture({ direction: PanDirection.Horizontal, distance: 8 })
        .onActionStart(() => {
          this.dragging = true;
          this.startBase = this.openDel === this.entry.id ? -76 : (this.openEdit === this.entry.id ? 76 : 0);
          this.armed = 0;
          this.armedView = 0;
        })
        .onActionUpdate((e: GestureEvent) => {
          const armedNow: number = this.startBase < 0 && e.offsetX < -26 ? -1
            : (this.startBase > 0 && e.offsetX > 26 ? 1 : 0);
          if (armedNow !== this.armed) {
            if (armedNow !== 0) {
              haptic('armed');
              // 再次滑到位：按钮放大并摆一下图标。
              this.armedView = armedNow;
              this.wiggle(armedNow, 4);
            } else {
              this.armedView = 0;
            }
          }
          this.armed = armedNow;
          // 同一时刻只允许一个方向展开：已展开删除时只能继续往左，已展开编辑时只能继续往右，避免左右抢手势。
          let v: number = this.rubber(this.startBase + e.offsetX);
          if (this.startBase < 0) {
            v = Math.min(0, v);
          } else if (this.startBase > 0) {
            v = Math.max(0, v);
          }
          this.x = v;
        })
        .onActionEnd(() => {
          this.dragging = false;
          if (this.armed !== 0) {
            const dir: number = this.armed;
            this.armed = 0;
            this.armedView = 0;
            this.x = 0;
            this.onCloseRow();
            if (dir < 0) {
              this.onDelete(this.entry.id);
            } else {
              this.onEdit(this.entry.id);
            }
            return;
          }
          if (this.x <= -40) {
            this.x = -76;
            this.onOpenRow(this.entry.id);
          } else if (this.x >= 40) {
            this.x = 76;
            this.onOpenEditRow(this.entry.id);
          } else {
            this.x = 0;
            this.onCloseRow();
          }
        })
        .onActionCancel(() => {
          this.dragging = false;
          this.armed = 0;
          this.armedView = 0;
          this.x = this.openDel === this.entry.id ? -76 : (this.openEdit === this.entry.id ? 76 : 0);
        })
    )
  }
}

@Component
export struct LogView {
  onOpenPass: (id: string) => void = (id: string) => {};
  onOpenDay: (k: string) => void = (k: string) => {};
  onDelete: (id: string) => void = (id: string) => {};
  onEditEntry: (id: string) => void = (id: string) => {};
  onReport: () => void = () => {};
  @StorageLink('rev') rev: number = 0;
  @StorageLink('safeTop') safeTop: number = 0;
  @StorageLink('kbHeight') kbHeight: number = 0;
  @State calOffset: number = 0;
  @State kw: string = '';
  @State downCal: string = '';
  @State downNav: string = '';
  @State reportDown: boolean = false;
  @State openDelKey: string = '';
  @State openEditKey: string = '';
  @State searchFocus: boolean = false;
  private wk: string[] = ['一', '二', '三', '四', '五', '六', '日'];
  // 日历格、月度统计与搜索列表按「修订号 + 关键词 + 月份偏移」脏检查缓存，避免每次 build 全量重扫记录。
  private cellsKey: string = '';
  private cellsCache: CalCell[] = [];
  private rowsKey: string = '';
  private rowsCache: CalCell[][] = [];
  private infoKey: string = '';
  private infoCache: number[] = [0, 0];
  private listKey: string = '';
  private listCache: Entry[] = [];

  private viewKey(): string {
    return this.rev + '|' + this.calOffset + '|' + this.kw.trim().toLowerCase();
  }

  private allCells(): CalCell[] {
    const r: number = this.rev;
    const out: CalCell[] = [];
    if (r < 0) {
      return out;
    }
    const vk: string = this.viewKey();
    if (vk === this.cellsKey) {
      return this.cellsCache;
    }
    const now = new Date();
    const todayK = todayKey();
    const cur = new Date(now.getFullYear(), now.getMonth() + this.calOffset, 1);
    const y = cur.getFullYear();
    const m = cur.getMonth();
    const counts = new Map<string, number>();
    const entries = db().entries;
    for (let i = 0; i < entries.length; i++) {
      if (!this.matches(entries[i])) continue;
      const k = dayKey(entries[i].ts);
      counts.set(k, (counts.get(k) ?? 0) + 1);
    }
    const lead = (new Date(y, m, 1).getDay() + 6) % 7;
    const days = new Date(y, m + 1, 0).getDate();
    for (let i = 0; i < lead; i++) {
      out.push({ key: '', day: 0, blank: true, count: 0, today: false, future: false });
    }
    for (let d = 1; d <= days; d++) {
      const k = y + '-' + pad(m + 1) + '-' + pad(d);
      const c = counts.get(k) ?? 0;
      const isToday = k === todayK;
      const future = c === 0 && !isToday && new Date(y, m, d).getTime() > now.getTime();
      out.push({ key: k, day: d, blank: false, count: c, today: isToday, future: future });
    }
    const cells = Math.ceil((lead + days) / 7) * 7;
    for (let i = lead + days; i < cells; i++) {
      out.push({ key: '', day: 0, blank: true, count: 0, today: false, future: false });
    }
    this.cellsKey = vk;
    this.cellsCache = out;
    return out;
  }

  private calRows(): CalCell[][] {
    const vk: string = this.viewKey();
    if (vk === this.rowsKey) {
      return this.rowsCache;
    }
    const cells = this.allCells();
    const rows: CalCell[][] = [];
    for (let i = 0; i < cells.length; i += 7) {
      rows.push(cells.slice(i, i + 7));
    }
    this.rowsKey = vk;
    this.rowsCache = rows;
    return rows;
  }

  private rowKey(row: CalCell[]): string {
    let k = '';
    for (let i = 0; i < row.length; i++) {
      const c = row[i];
      k += c.key + ':' + c.count + (c.today ? 't' : '') + (c.future ? 'f' : '') + '|';
    }
    return k;
  }

  private calTitle(): string {
    const r: number = this.rev;
    if (r < 0) {
      return '';
    }
    const n = new Date();
    const cur = new Date(n.getFullYear(), n.getMonth() + this.calOffset, 1);
    return cur.getFullYear() + ' 年 ' + (cur.getMonth() + 1) + ' 月';
  }

  private calInfo(): number[] {
    const r: number = this.rev;
    if (r < 0) {
      return [0, 0];
    }
    const vk: string = this.viewKey();
    if (vk === this.infoKey) {
      return this.infoCache;
    }
    const n = new Date();
    const cur = new Date(n.getFullYear(), n.getMonth() + this.calOffset, 1);
    const y = cur.getFullYear();
    const m = cur.getMonth();
    let total = 0;
    const seen: Set<string> = new Set<string>();
    const entries = db().entries;
    for (let i = 0; i < entries.length; i++) {
      const e = entries[i];
      if (!this.matches(e)) continue;
      const d = new Date(e.ts);
      if (d.getFullYear() === y && d.getMonth() === m) {
        total++;
        seen.add(dayKey(e.ts));
      }
    }
    this.infoKey = vk;
    this.infoCache = [total, seen.size];
    return this.infoCache;
  }

  private matches(e: Entry): boolean {
    const kw = this.kw.trim().toLowerCase();
    if (!kw) return true;
    const hay = (e.note + ' ' + (e.tags || []).join(' ') + ' ' + e.dest + ' ' + (e.site || '') + ' ' + (e.url || '') + ' ' + MOODS[e.mood]).toLowerCase();
    return hay.indexOf(kw) >= 0;
  }

  private weekRange(): string {
    const r: number = this.rev;
    if (r < 0) return '';
    const w = weekInfo();
    return fmtWhen(w.days[0].ts) + ' – ' + fmtWhen(w.days[6].ts);
  }

  private weekTotal(): number {
    const r: number = this.rev;
    return r < 0 ? 0 : weekInfo().total;
  }

  private list(): Entry[] {
    const r: number = this.rev;
    if (r < 0) {
      return [];
    }
    const kw = this.kw.trim().toLowerCase();
    const lk: string = r + '|' + kw;
    if (lk === this.listKey) {
      return this.listCache;
    }
    const src = db().entries.slice().reverse();
    let out: Entry[];
    if (!kw) {
      out = src;
    } else {
      out = [];
      for (let i = 0; i < src.length; i++) {
        const e = src[i];
        const hay = (e.note + ' ' + (e.tags || []).join(' ') + ' ' + e.dest + ' ' + (e.site || '') + ' ' + (e.url || '') + ' ' + MOODS[e.mood]).toLowerCase();
        if (hay.indexOf(kw) >= 0) {
          out.push(e);
        }
      }
    }
    this.listKey = lk;
    this.listCache = out;
    return out;
  }

  private keyOf(e: Entry): string {
    return e.id + '|' + e.dest + '|' + e.site + '|' + e.note + '|' + (e.tags || []).join(',') + '|' + e.mood + '|' + e.dur + '|' + (e.img || '');
  }

  private cellBg(c: CalCell): string {
    const day: boolean = isDay(this.rev);
    if (c.count >= 3) {
      return day ? 'rgba(255,59,48,0.14)' : 'rgba(255,69,58,0.22)';
    }
    if (c.count === 2) {
      return day ? 'rgba(255,149,0,0.18)' : 'rgba(255,159,10,0.20)';
    }
    if (c.count === 1) {
      return day ? 'rgba(52,199,89,0.16)' : 'rgba(48,209,88,0.18)';
    }
    return '#00000000';
  }

  private cellFg(c: CalCell): string {
    const day: boolean = isDay(this.rev);
    if (c.count >= 3) {
      return day ? '#D70015' : '#FF6961';
    }
    if (c.count === 2) {
      return day ? '#B25000' : '#FFB340';
    }
    if (c.count === 1) {
      return day ? '#248A3D' : '#5BE38C';
    }
    if (c.future) {
      return cTxt3(this.rev);
    }
    return cTxt2(this.rev);
  }

  @Builder
  calCell(c: CalCell) {
    Column() {
      if (!c.blank) {
        Column() {
          Text(String(c.day))
            .fontSize(13)
            .fontWeight(c.future ? FontWeight.Regular : FontWeight.Medium)
            .fontColor(this.cellFg(c))
          if (c.count > 0) {
            Circle()
              .width(4.5)
              .height(4.5)
              .fill(this.cellFg(c))
              .margin({ top: 2 })
          }
        }
        .width('100%')
        .height(42)
        .justifyContent(FlexAlign.Center)
        .borderRadius(14)
        .backgroundColor(this.cellBg(c))
        .border({ width: 1, color: c.today ? cOverlay(0.45, this.rev) : '#00000000' })
        .scale(pressScale(this.downCal === c.key, true))
        .animation({ curve: pressCurve() })
        .onTouch((e: TouchEvent) => {
          if (e.type === TouchType.Down) {
            this.downCal = c.key;
          } else if (e.type === TouchType.Up || e.type === TouchType.Cancel) {
            this.downCal = '';
          }
        })
        .onClick(() => {
          this.onOpenDay(c.key);
        })
      }
    }
    .layoutWeight(1)
    .padding(2.5)
  }

  build() {
    Scroll() {
      Column() {
        Row() {
          Column() {
            Text('FLIGHT LOG')
              .fontSize(11)
              .fontWeight(FontWeight.Bold)
              .fontColor(accentInk(this.rev))
              .letterSpacing(1.1)
            Text('起飞记录')
              .fontSize(33)
              .fontWeight(FontWeight.Bolder)
              .fontColor(cTxt(this.rev))
              .margin({ top: 5 })
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
        }
        .width('100%')
        .alignItems(VerticalAlign.Bottom)
        .margin({ bottom: 16 })

        Stack({ alignContent: Alignment.Start }) {
          TextInput({ text: this.kw, placeholder: '' })
            .width('100%')
            .height(46)
            .fontSize(14.5)
            .fontColor(cTxt(this.rev))
            .placeholderColor(cTxt3(this.rev))
            .backgroundColor(cInputBg(this.rev))
            .borderRadius(14)
            .padding({ left: 38, right: 14 })
            .border({ width: 1, color: this.searchFocus ? accentA(0.65, this.rev) : cOverlay(0.0, this.rev) })
            // 首次切到日志页时 TextInput 随 TabContent 挂载会自动获焦，这里禁止非点击获焦时弹出键盘。
            .defaultFocus(false)
            .enableKeyboardOnFocus(false)
            .onFocus(() => {
              this.searchFocus = true;
            })
            .onBlur(() => {
              this.searchFocus = false;
            })
            .onChange((v: string) => {
              this.kw = v;
            })
          SymbolGlyph($r('sys.symbol.magnifyingglass'))
            .fontSize(16)
            .fontColor([cTxtA(0.55, this.rev)])
            .margin({ left: 13 })
            .hitTestBehavior(HitTestMode.None)
        }
        .width('100%')
        .margin({ bottom: 14 })

        Column() {
          Row() {
            Stack() {
              SymbolGlyph($r('sys.symbol.chevron_left'))
                .fontSize(18)
                .fontColor([cTxt(this.rev)])
            }
            .width(34)
            .height(34)
            .borderRadius(17)
            .backgroundColor(this.downNav === 'prev' ? cOverlay(0.14, this.rev) : cOverlay(0.08, this.rev))
            .border({ width: 1, color: cOverlay(0.07, this.rev) })
            .scale(pressScale(this.downNav === 'prev', true))
            .animation({ curve: pressCurve() })
            .onTouch((e: TouchEvent) => {
              if (e.type === TouchType.Down) {
                this.downNav = 'prev';
              } else if (e.type === TouchType.Up || e.type === TouchType.Cancel) {
                this.downNav = '';
              }
            })
            .onClick(() => {
              this.calOffset--;
            })
            Text(this.calTitle())
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(cTxt(this.rev))
            Stack() {
              SymbolGlyph($r('sys.symbol.chevron_right'))
                .fontSize(18)
                .fontColor([cTxt(this.rev)])
            }
            .width(34)
            .height(34)
            .borderRadius(17)
            .backgroundColor(this.downNav === 'next' ? cOverlay(0.14, this.rev) : cOverlay(0.08, this.rev))
            .border({ width: 1, color: cOverlay(0.07, this.rev) })
            .scale(pressScale(this.downNav === 'next', true))
            .animation({ curve: pressCurve() })
            .onTouch((e: TouchEvent) => {
              if (e.type === TouchType.Down) {
                this.downNav = 'next';
              } else if (e.type === TouchType.Up || e.type === TouchType.Cancel) {
                this.downNav = '';
              }
            })
            .onClick(() => {
              this.calOffset++;
            })
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
          .alignItems(VerticalAlign.Center)
          .padding({ left: 2, right: 2 })
          .margin({ bottom: 8 })

          Row() {
            ForEach(this.wk, (w: string) => {
              Text(w)
                .fontSize(10.5)
                .fontWeight(FontWeight.Medium)
                .fontColor(cTxt3(this.rev))
                .textAlign(TextAlign.Center)
                .layoutWeight(1)
            }, (w: string) => 'wk-' + w)
          }
          .width('100%')
          .margin({ bottom: 3 })

          Column() {
            ForEach(this.calRows(), (row: CalCell[], ri: number) => {
              Row() {
                ForEach(row, (c: CalCell, ci: number) => {
                  this.calCell(c)
                }, (c: CalCell, ci: number) => 'cal-' + ri + '-' + ci + '-' + c.key + '-' + c.count + (c.today ? 't' : '') + (c.future ? 'f' : ''))
              }
              .width('100%')
            }, (row: CalCell[], ri: number) => 'calrow-' + ri + '-' + this.rowKey(row))
          }
          .width('100%')

          if (this.calInfo()[0] > 0) {
            Row({ space: 18 }) {
              Row({ space: 5 }) {
                SymbolGlyph($r('sys.symbol.airplane'))
                  .fontSize(13)
                  .fontColor([cTxt2(this.rev)])
                Text(String(this.calInfo()[0]))
                  .fontSize(11.5)
                  .fontColor(cTxt2(this.rev))
              }
              Row({ space: 5 }) {
                SymbolGlyph($r('sys.symbol.calendar'))
                  .fontSize(13)
                  .fontColor([cTxt2(this.rev)])
                Text(String(this.calInfo()[1]))
                  .fontSize(11.5)
                  .fontColor(cTxt2(this.rev))
              }
            }
            .width('100%')
            .justifyContent(FlexAlign.Center)
            .margin({ top: 10 })
          }
        }
        .width('100%')
        .padding({ left: 12, right: 12, top: 14, bottom: 12 })
        .borderRadius(24)
        .linearGradient({ angle: 180, colors: [[cOverlay(0.05, this.rev), 0], [cOverlay(0.0, this.rev), 0.45], [cCard(this.rev), 0.45], [cCard(this.rev), 1]] })
        .backgroundColor(cCard(this.rev))
        .border({ width: 1, color: cOverlay(0.05, this.rev) })

        Row() {
          Column() {
            Text('本周航迹')
              .fontSize(15)
              .fontWeight(FontWeight.Medium)
              .fontColor(cTxt(this.rev))
            Text(this.weekRange())
              .fontSize(10.5)
              .fontColor(cTxt2(this.rev))
              .margin({ top: 2 })
          }
          .alignItems(HorizontalAlign.Start)

          Blank()

          Column() {
            Text(String(this.weekTotal()))
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor(cTxt(this.rev))
            Text('次起飞')
              .fontSize(10.5)
              .fontColor(cTxt2(this.rev))
          }
          .alignItems(HorizontalAlign.End)

          SymbolGlyph($r('sys.symbol.chevron_right'))
            .fontSize(13)
            .fontColor([cTxt2(this.rev)])
            .margin({ left: 10 })
        }
        .width('100%')
        .padding(16)
        .margin({ top: 14 })
        .borderRadius(22)
        .linearGradient({ angle: 135, colors: [[accentA(0.16, this.rev), 0], [accentA(0.03, this.rev), 1]] })
        .backgroundColor(cCard(this.rev))
        .border({ width: 1, color: cOverlay(0.07, this.rev) })
        .scale(pressScale(this.reportDown))
        .animation({ curve: pressCurve() })
        .onTouch((e: TouchEvent) => {
          if (e.type === TouchType.Down) {
            this.reportDown = true;
          } else if (e.type === TouchType.Up || e.type === TouchType.Cancel) {
            this.reportDown = false;
          }
        })
        .onClick(() => this.onReport())

        if (this.list().length === 0) {
          Text(this.kw.trim() ? '没有找到相关记录' : '还没有起飞记录')
            .fontSize(12.5)
            .fontColor(cTxt2(this.rev))
            .textAlign(TextAlign.Center)
            .width('100%')
            .margin({ top: 28, bottom: 12 })
        } else {
          Column({ space: 10 }) {
            ForEach(this.list(), (e: Entry) => {
              LogRow({
                entry: e,
                openDel: this.openDelKey,
                openEdit: this.openEditKey,
                onOpenRow: (id: string) => {
                  this.openEditKey = '';
                  this.openDelKey = id;
                },
                onOpenEditRow: (id: string) => {
                  this.openDelKey = '';
                  this.openEditKey = id;
                },
                onCloseRow: () => {
                  this.openDelKey = '';
                  this.openEditKey = '';
                },
                onOpenPass: (id: string) => this.onOpenPass(id),
                onDelete: (id: string) => this.onDelete(id),
                onEdit: (id: string) => this.onEditEntry(id)
              })
            }, (e: Entry) => this.keyOf(e))
          }
          .width('100%')
          .margin({ top: 14 })
        }
      }
      .width('100%')
      // Dock 不再随键盘上移，键盘直接盖住底部；搜索时给滚动内容留出键盘高度，列表仍可滚到键盘上方。
      .padding({ left: 18, right: 18, top: 18 + this.safeTop, bottom: Math.max(100, this.kbHeight + 16) })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('100%')
    .align(Alignment.Top)
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
  }
}
