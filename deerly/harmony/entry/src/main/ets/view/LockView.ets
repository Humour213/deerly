import { curves } from '@kit.ArkUI';
import { C_INPUT_BG, C_RED, C_TXT2, C_TXT3, beep, db, displayWidthVp, hash, palette, toast, vibrate } from '../common/Data';
import { PadKey, PinDots } from './Bits';

@Component
struct CalcKey {
  k: string = '';
  pill: boolean = false;
  sz: number = 80;
  kind: string = 'num';
  onTap: () => void = () => {};
  @State down: boolean = false;

  private textSize(): number {
    if (this.kind === 'fn') {
      return 22;
    }
    if (this.kind === 'op' || this.kind === 'eq') {
      return 28;
    }
    return 26;
  }

  private textColor(): string {
    return this.kind === 'fn' ? '#0A0A0A' : '#FFFFFF';
  }

  private colors(): Array<[string, number]> {
    if (this.kind === 'fn') {
      return [['#A5A5AA', 0], ['#A5A5AA', 1]];
    }
    if (this.kind === 'eq') {
      return [['#FFC04A', 0], ['#FF9500', 1]];
    }
    if (this.kind === 'op') {
      return [['#FFB340', 0], ['#FF9F0A', 1]];
    }
    return [['rgba(255,255,255,0.11)', 0], ['rgba(255,255,255,0.11)', 1]];
  }

  private shadowColor(): string {
    if (this.kind === 'op') {
      return 'rgba(255,159,10,0.55)';
    }
    if (this.kind === 'eq') {
      return 'rgba(255,159,10,0.70)';
    }
    return 'rgba(0,0,0,0.55)';
  }

  build() {
    Row() {
      if (this.k === '⌫') {
        SymbolGlyph($r('sys.symbol.delete_left'))
          .fontSize(27)
          .fontColor(['#0A0A0A'])
          .fontWeight(FontWeight.Medium)
      } else if (this.kind === 'op' && this.k === '+') {
        SymbolGlyph($r('sys.symbol.plus'))
          .fontSize(29)
          .fontColor(['#FFFFFF'])
          .fontWeight(FontWeight.Medium)
      } else if (this.kind === 'op' && this.k === '−') {
        SymbolGlyph($r('sys.symbol.minus'))
          .fontSize(29)
          .fontColor(['#FFFFFF'])
          .fontWeight(FontWeight.Medium)
      } else if (this.kind === 'op' && this.k === '×') {
        SymbolGlyph($r('sys.symbol.multiply'))
          .fontSize(29)
          .fontColor(['#FFFFFF'])
          .fontWeight(FontWeight.Medium)
      } else if (this.kind === 'eq') {
        SymbolGlyph($r('sys.symbol.equals'))
          .fontSize(30)
          .fontColor(['#FFFFFF'])
          .fontWeight(FontWeight.Medium)
      } else {
        Text(this.k)
          .fontSize(this.textSize())
          .fontWeight(this.kind === 'op' || this.kind === 'eq' ? FontWeight.Medium : FontWeight.Regular)
          .fontColor(this.textColor())
      }
    }
    .width(this.pill ? this.sz * 2 + 12 : this.sz)
    .height(this.sz)
    .borderRadius(this.pill ? 999 : this.sz / 2)
    .justifyContent(this.pill ? FlexAlign.Start : FlexAlign.Center)
    .padding({ left: this.pill ? 28 : 0 })
    .linearGradient({ angle: 160, colors: this.colors() })
    .border({ width: 1, color: this.kind === 'fn' || this.kind === 'op' || this.kind === 'eq' ? 'rgba(255,255,255,0.00)' : 'rgba(255,255,255,0.07)' })
    .shadow({ radius: 12, color: this.shadowColor(), offsetY: 8 })
    .scale({ x: this.down ? 0.92 : 1, y: this.down ? 0.92 : 1 })
    .brightness(this.down ? 1.35 : 1)
    .animation({ duration: 90, curve: Curve.EaseOut })
    .onTouch((e: TouchEvent) => {
      if (e.type === TouchType.Down) {
        this.down = true;
      } else if (e.type === TouchType.Up || e.type === TouchType.Cancel) {
        this.down = false;
      }
    })
    .onClick(() => this.onTap())
  }
}

@Component
export struct LockView {
  onUnlock: () => void = () => {};
  @State mode: string = 'calc';
  @State expr: string = '';
  @State pin: string = '';
  @State pinError: boolean = false;
  @State shakeX: number = 0;
  @State unlocking: boolean = false;
  private justEq: boolean = false;
  private fails: number = 0;
  private rows: string[][] = [['C', '⌫', '%', '÷'], ['7', '8', '9', '×'], ['4', '5', '6', '−'], ['1', '2', '3', '+']];
  private padRows: string[][] = [['1', '2', '3'], ['4', '5', '6'], ['7', '8', '9'], ['', '0', '⌫']];

  aboutToAppear(): void {
    this.mode = db().profile.shell ? 'calc' : 'pin';
  }

  private finishUnlock(): void {
    if (this.unlocking) {
      return;
    }
    this.unlocking = true;
    this.getUIContext().animateTo({
      duration: 300,
      curve: curves.cubicBezierCurve(0.22, 0.9, 0.28, 1),
      onFinish: () => this.onUnlock()
    }, () => {
      this.pin = '';
    });
  }

  private ksize(): number {
    return (Math.min(displayWidthVp(), 480) - 64) / 4;
  }

  private pinPadW(): number {
    const w: number = Math.min(displayWidthVp(), 480);
    return Math.min(252, Math.max(200, w - 52));
  }

  private pinKeySize(): number {
    return Math.floor((this.pinPadW() - 20) / 3 * 100) / 100;
  }

  private kind(k: string): string {
    if (this.isFn(k)) {
      return 'fn';
    }
    if (k === '=') {
      return 'eq';
    }
    if (this.isOp(k)) {
      return 'op';
    }
    return 'num';
  }

  private isOp(k: string): boolean {
    return '÷×−+'.indexOf(k) >= 0;
  }

  private isFn(k: string): boolean {
    return k === 'C' || k === '⌫' || k === '%';
  }

  private compute(src: string): number {
    const s: string = src;
    let i: number = 0;
    const num = (): number => {
      const st = i;
      let dot = false;
      while (i < s.length) {
        const c = s.charAt(i);
        if (c >= '0' && c <= '9') {
          i++;
        } else if (c === '.' && !dot) {
          dot = true;
          i++;
        } else {
          break;
        }
      }
      return i > st ? parseFloat(s.slice(st, i)) : NaN;
    };
    const factor = (): number => {
      let sign = 1;
      while (i < s.length && (s.charAt(i) === '+' || s.charAt(i) === '−')) {
        if (s.charAt(i) === '−') {
          sign = -sign;
        }
        i++;
      }
      let v = num();
      if (isNaN(v)) {
        return NaN;
      }
      if (s.charAt(i) === '%') {
        i++;
        v = v / 100;
      }
      return sign * v;
    };
    const term = (): number => {
      let v = factor();
      while (i < s.length && (s.charAt(i) === '×' || s.charAt(i) === '÷')) {
        const o = s.charAt(i);
        i++;
        const r = factor();
        v = o === '×' ? v * r : v / r;
      }
      return v;
    };
    const expr = (): number => {
      let v = term();
      while (i < s.length && (s.charAt(i) === '+' || s.charAt(i) === '−')) {
        const o = s.charAt(i);
        i++;
        const r = term();
        v = o === '+' ? v + r : v - r;
      }
      return v;
    };
    const out = expr();
    return i === s.length ? out : NaN;
  }

  private error(): void {
    this.expr = '错误';
    this.justEq = false;
  }

  private submit(): void {
    let e = this.expr.trim();
    if (!e || e === '错误') {
      return;
    }
    e = e.replace(/[÷×−+.]+$/, '');
    if (!e || e === '−') {
      this.expr = '';
      this.justEq = false;
      return;
    }
    if (/^\d{4}$/.test(e) && db().profile.pass) {
      if (hash(e) === db().profile.pass) {
        this.expr = '';
        this.justEq = false;
        this.fails = 0;
        beep('star');
        this.finishUnlock();
        return;
      }
      this.fails++;
      if (this.fails >= 5) {
        this.fails = 0;
        toast('口令不对');
      }
    }
    if (!/^[0-9+−×÷.%\s]+$/.test(e)) {
      this.error();
      return;
    }
    let v = this.compute(e);
    if (!isFinite(v)) {
      this.error();
      return;
    }
    v = Math.round(v * 1e8) / 1e8;
    this.expr = String(v === 0 ? 0 : v);
    this.justEq = true;
  }

  private press(k: string): void {
    const ops = '÷×−+';
    if (k === 'C') {
      this.expr = '';
      this.justEq = false;
      vibrate(12);
      return;
    }
    if (k === '⌫') {
      this.expr = this.expr === '错误' ? '' : this.expr.slice(0, -1);
      this.justEq = false;
      vibrate(12);
      return;
    }
    if (k === '=') {
      vibrate(18);
      this.submit();
      return;
    }
    if (this.expr === '错误') {
      this.expr = '';
      this.justEq = false;
    }
    if (this.justEq) {
      this.justEq = false;
      if (ops.indexOf(k) < 0) {
        this.expr = '';
      }
    }
    const last = this.expr.slice(-1);
    if (ops.indexOf(k) >= 0) {
      if (!this.expr) {
        if (k === '−') {
          this.expr = '−';
          vibrate(10);
        } else {
          vibrate(6);
        }
        return;
      }
      if (ops.indexOf(last) >= 0) {
        this.expr = this.expr.slice(0, -1) + k;
        vibrate(10);
        return;
      }
      if (last === '.') {
        this.expr = this.expr.slice(0, -1);
      }
      this.expr += k;
      vibrate(10);
      return;
    }
    if (k === '%') {
      if (!this.expr || ops.indexOf(last) >= 0 || last === '%' || last === '.') {
        vibrate(6);
        return;
      }
      this.expr += '%';
      vibrate(10);
      return;
    }
    const parts = this.expr.split(/[÷×−+]/);
    const tail = parts[parts.length - 1];
    if (k === '.') {
      if (last === '%' || tail.indexOf('.') >= 0) {
        vibrate(6);
        return;
      }
      this.expr += (tail === '' ? '0.' : '.');
      vibrate(10);
      return;
    }
    if (last === '%') {
      vibrate(6);
      return;
    }
    if (tail === '0') {
      this.expr = this.expr.slice(0, -1) + k;
    } else if (this.expr.length < 24) {
      this.expr += k;
    }
    vibrate(10);
  }

  private shakeDots(): void {
    this.shakeX = -7;
    setTimeout(() => {
      this.shakeX = 7;
    }, 90);
    setTimeout(() => {
      this.shakeX = 0;
    }, 270);
  }

  private pinKey(k: string): void {
    if (this.pinError) {
      this.pinError = false;
      this.pin = '';
      this.shakeX = 0;
    }
    if (k === '⌫') {
      this.pin = this.pin.slice(0, -1);
      return;
    }
    if (this.pin.length >= 4) {
      return;
    }
    this.pin += k;
    vibrate(12);
    if (this.pin.length === 4) {
      const v = this.pin;
      if (hash(v) === db().profile.pass) {
        setTimeout(() => this.finishUnlock(), 120);
        beep('star');
      } else {
        vibrate(70);
        toast('口令不对');
        this.pinError = true;
        this.shakeDots();
        setTimeout(() => {
          if (this.pinError) {
            this.pinError = false;
            this.pin = '';
          }
        }, 380);
      }
    }
  }

  @Builder
  pinPad() {
    Column({ space: 10 }) {
      ForEach(this.padRows, (row: string[], ri: number) => {
        Row({ space: 10 }) {
          ForEach(row, (k: string) => {
            if (k === '') {
              Row()
                .width(this.pinKeySize())
                .height(this.pinKeySize())
            } else {
              PadKey({
                k: k,
                ghost: k === '⌫',
                sz: this.pinKeySize(),
                onTap: (kk: string) => {
                  this.pinKey(kk);
                }
              })
            }
          }, (k: string) => ri + '-' + k)
        }
      }, (row: string[], ri: number) => 'prow-' + ri)
    }
    .width(this.pinPadW())
  }

  build() {
    Column() {
      if (this.mode === 'calc') {
        Column() {
          Text(this.expr || '0')
            .fontSize(62)
            .fontWeight(FontWeight.Lighter)
            .fontColor('#FFFFFF')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .width('100%')
            .textAlign(TextAlign.End)
            .letterSpacing(-1)
          Text('DEC-4A · 计算器')
            .fontSize(9)
            .fontColor(C_TXT3)
            .letterSpacing(1.8)
            .margin({ top: 14 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.End)
        .alignItems(HorizontalAlign.End)
        .padding({ left: 14, right: 14, bottom: 16 })

        Column({ space: 12 }) {
          ForEach(this.rows, (row: string[]) => {
            Row({ space: 12 }) {
              ForEach(row, (k: string) => {
                CalcKey({
                  k: k,
                  sz: this.ksize(),
                  kind: this.kind(k),
                  onTap: () => this.press(k)
                })
              }, (k: string) => 'ck-' + k)
            }
            .width('100%')
          }, (row: string[], ri: number) => 'crow-' + ri)

          Row({ space: 12 }) {
            CalcKey({ k: '0', pill: true, sz: this.ksize(), kind: 'num', onTap: () => this.press('0') })
            CalcKey({ k: '.', sz: this.ksize(), kind: 'num', onTap: () => this.press('.') })
            CalcKey({ k: '=', sz: this.ksize(), kind: 'eq', onTap: () => this.press('=') })
          }
          .width('100%')
        }
        .width('100%')

      } else {
        Column() {
          Stack() {
            Text('鹿').fontSize(32).fontWeight(FontWeight.Bolder).fontColor('#FFFFFF')
          }
          .width(62)
          .height(62)
          .borderRadius(18)
          .linearGradient({ angle: 150, colors: [[palette().l4, 0], [palette().l3, 0.34], [palette().l2, 0.68], [palette().l1, 1]] })
          .border({ width: 1, color: 'rgba(255,255,255,0.16)' })
          .shadow({ radius: 20, color: 'rgba(0,0,0,0.6)', offsetY: 10 })
          .margin({ bottom: 16 })

          Text('欢迎回来，' + (db().profile.name || '机长'))
            .fontSize(12.5)
            .fontColor(C_TXT2)
            .letterSpacing(0.3)
          Text('今天，鹿了吗？')
            .fontSize(30)
            .fontWeight(FontWeight.Bolder)
            .fontColor('#FFFFFF')
            .letterSpacing(-1)
            .margin({ top: 4, bottom: 22 })

          PinDots({ count: this.pin.length, shakeX: this.shakeX })
          this.pinPad()
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .padding({ left: 26, right: 26, top: 20, bottom: 20 })
      }
    }
    .width('100%')
    .height('100%')
    .padding({ left: 14, right: 14, top: 14, bottom: 12 })
    .opacity(this.unlocking ? 0 : 1)
    .scale({ x: this.unlocking ? 0.96 : 1, y: this.unlocking ? 0.96 : 1 })
    .animation({ duration: 300, curve: curves.cubicBezierCurve(0.22, 0.9, 0.28, 1) })
  }
}
