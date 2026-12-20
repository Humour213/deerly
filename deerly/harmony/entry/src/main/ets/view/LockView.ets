import { C_INPUT_BG, C_RED, C_TXT2, C_TXT3, beep, db, displayWidthVp, hash, palette, toast, vibrate } from '../common/Data';

@Component
export struct LockView {
  onUnlock: () => void = () => {};
  @State mode: string = 'calc';
  @State expr: string = '';
  @State pin: string = '';
  private justEq: boolean = false;
  private fails: number = 0;
  private rows: string[][] = [['C', '⌫', '%', '÷'], ['7', '8', '9', '×'], ['4', '5', '6', '−'], ['1', '2', '3', '+']];
  private padRows: string[][] = [['1', '2', '3'], ['4', '5', '6'], ['7', '8', '9'], ['', '0', '⌫']];
  private dots: number[] = [0, 1, 2, 3];

  aboutToAppear(): void {
    this.mode = db().profile.shell ? 'calc' : 'pin';
  }

  private ksize(): number {
    return (Math.min(displayWidthVp(), 480) - 64) / 4;
  }

  private isOp(k: string): boolean {
    return '÷×−+'.indexOf(k) >= 0;
  }

  private isFn(k: string): boolean {
    return k === 'C' || k === '⌫' || k === '%';
  }

  private keyColor(k: string): string {
    if (this.isFn(k)) {
      return '#A5A5AA';
    }
    if (this.isOp(k) || k === '=') {
      return '#FF9F0A';
    }
    return 'rgba(255,255,255,0.11)';
  }

  private keyTextColor(k: string): string {
    return this.isFn(k) ? '#0A0A0A' : '#FFFFFF';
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
        this.onUnlock();
        return;
      }
      this.fails++;
      if (this.fails >= 5) {
        this.fails = 0;
        toast('忘了口令？数据只在本机，卸载会清空全部航迹。');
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

  private pinKey(k: string): void {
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
        setTimeout(() => {
          this.pin = '';
          this.onUnlock();
        }, 120);
        beep('star');
      } else {
        vibrate(70);
        toast('口令不对，再试一次。');
        setTimeout(() => {
          this.pin = '';
        }, 380);
      }
    }
  }

  @Builder
  calcKey(k: string, pill: boolean) {
    Row() {
      Text(k)
        .fontSize(this.isFn(k) ? 22 : (k === '=' || this.isOp(k) ? 27 : 26))
        .fontWeight(this.isFn(k) ? FontWeight.Medium : FontWeight.Regular)
        .fontColor(this.keyTextColor(k))
    }
    .width(pill ? this.ksize() * 2 + 12 : this.ksize())
    .height(this.ksize())
    .borderRadius(this.ksize() / 2)
    .justifyContent(pill ? FlexAlign.Start : FlexAlign.Center)
    .padding({ left: pill ? 27 : 0 })
    .backgroundColor(this.isOp(k) || k === '=' ? '#00000000' : this.keyColor(k))
    .linearGradient(this.isOp(k) || k === '=' ?
      { angle: 160, colors: [['#FFB340', 0], ['#FF9500', 1]] } : { angle: 160, colors: [[this.keyColor(k), 0], [this.keyColor(k), 1]] })
    .border({ width: 1, color: 'rgba(255,255,255,0.07)' })
    .onClick(() => this.press(k))
  }

  @Builder
  pinKeyView(k: string) {
    Stack() {
      Text(k === '⌫' ? '⌫' : k)
        .fontSize(k === '⌫' ? 19 : 27)
        .fontColor(k === '⌫' ? C_TXT2 : '#FFFFFF')
    }
    .width(66)
    .height(66)
    .borderRadius(33)
    .backgroundColor(k === '⌫' ? 'rgba(255,255,255,0.04)' : 'rgba(255,255,255,0.10)')
    .border({ width: 1, color: 'rgba(255,255,255,0.08)' })
    .onClick(() => {
      if (k !== '') {
        this.pinKey(k);
      }
    })
  }

  @Builder
  pinPad() {
    Column({ space: 10 }) {
      ForEach(this.padRows, (row: string[], ri: number) => {
        Row() {
          ForEach(row, (k: string) => {
            this.pinKeyView(k)
          }, (k: string) => ri + '-' + k)
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
      }, (row: string[], ri: number) => 'prow-' + ri)
    }
    .width(230)
  }

  build() {
    Column() {
      if (this.mode === 'calc') {
        Column() {
          Text(this.expr || '0')
            .fontSize(60)
            .fontWeight(FontWeight.Lighter)
            .fontColor('#FFFFFF')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .width('100%')
            .textAlign(TextAlign.End)
          Text('DEC-4A · 计算器')
            .fontSize(9)
            .fontColor(C_TXT3)
            .letterSpacing(2)
            .margin({ top: 12 })
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.End)
        .alignItems(HorizontalAlign.End)
        .padding({ left: 16, right: 16, bottom: 14 })

        Column({ space: 12 }) {
          ForEach(this.rows, (row: string[]) => {
            Row({ space: 12 }) {
              ForEach(row, (k: string) => {
                this.calcKey(k, false)
              }, (k: string) => 'ck-' + k)
            }
            .width('100%')
          }, (row: string[], ri: number) => 'crow-' + ri)

          Row({ space: 12 }) {
            this.calcKey('0', true)
            this.calcKey('.', false)
            this.calcKey('=', false)
          }
          .width('100%')
        }
        .width('100%')

        Text('输入 4 位口令，按「=」解锁')
          .fontSize(10.5)
          .fontColor(C_TXT3)
          .letterSpacing(0.5)
          .margin({ top: 12 })
      } else {
        Column() {
          Stack() {
            Text('鹿').fontSize(32).fontWeight(FontWeight.Bolder).fontColor('#FFFFFF')
          }
          .width(62)
          .height(62)
          .borderRadius(18)
          .linearGradient({ angle: 150, colors: [[palette().l4, 0], [palette().l3, 0.34], [palette().l2, 0.68], [palette().l1, 1]] })
          .margin({ bottom: 16 })

          Text('欢迎回来，' + (db().profile.name || '机长')).fontSize(12.5).fontColor(C_TXT2)
          Text('今天，鹿了吗？').fontSize(30).fontWeight(FontWeight.Bolder).fontColor('#FFFFFF').margin({ top: 4, bottom: 22 })

          Row({ space: 16 }) {
            ForEach(this.dots, (i: number) => {
              Circle()
                .width(13)
                .height(13)
                .fill(i < this.pin.length ? C_RED : 'rgba(255,255,255,0.18)')
                .shadow(i < this.pin.length ? { radius: 8, color: 'rgba(250,45,72,0.7)' } : { radius: 0, color: '#00000000' })
            }, (i: number) => 'ld' + i)
          }
          .margin({ top: 8, bottom: 26 })

          this.pinPad()
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .padding({ left: 26, right: 26 })
      }
    }
    .width('100%')
    .height('100%')
    .padding({ left: 14, right: 14, top: 14, bottom: 12 })
  }
}
