import { displayHeightVp, displayWidthVp, isDay, palette } from '../common/Data';

function fade(hex: string): string {
  const r = parseInt(hex.slice(1, 3), 16);
  const g = parseInt(hex.slice(3, 5), 16);
  const b = parseInt(hex.slice(5, 7), 16);
  return 'rgba(' + r + ',' + g + ',' + b + ',0)';
}

@Component
export struct BgLayer {
  @StorageLink('rev') rev: number = 0;
  @State drift: boolean = false;

  aboutToAppear(): void {
    setTimeout(() => {
      this.drift = true;
    }, 60);
  }

  private w(): number {
    const r: number = this.rev;
    return r < 0 ? 390 : Math.min(displayWidthVp(), 480);
  }

  private h(): number {
    const r: number = this.rev;
    return r < 0 ? 820 : displayHeightVp();
  }

  /**
   * 色块颜色必须在这里按 this.rev 现取：@Builder 按值传参时，
   * 调用处算好的颜色不会随 rev 变化刷新，切日夜后色块会停在旧主题。
   */
  private blobColor(idx: number): string {
    const p = palette(this.rev);
    if (idx === 0) {
      return p.am2;
    }
    if (idx === 1) {
      return p.am1;
    }
    if (idx === 2) {
      return p.am3;
    }
    return p.am4;
  }

  private blobOp(idx: number): number {
    const day: boolean = isDay(this.rev);
    if (idx === 0) {
      return day ? 0.34 : 0.52;
    }
    if (idx === 1) {
      return day ? 0.32 : 0.48;
    }
    if (idx === 2) {
      return day ? 0.30 : 0.44;
    }
    return day ? 0.32 : 0.46;
  }

  @Builder
  blob(idx: number, size: number, x: number, y: number, dx: number, dy: number, sc: number, dur: number) {
    Column()
      .width(size)
      .height(size)
      .borderRadius(size / 2)
      .position({ x: x, y: y })
      .radialGradient({ center: ['50%', '50%'], radius: '50%', colors: [[this.blobColor(idx), 0], [fade(this.blobColor(idx)), 0.66], [fade(this.blobColor(idx)), 1]] })
      .opacity(this.blobOp(idx))
      .translate({ x: this.drift ? dx : 0, y: this.drift ? dy : 0 })
      .scale({ x: this.drift ? sc : 1, y: this.drift ? sc : 1 })
      .animation({ duration: dur, curve: Curve.EaseInOut, iterations: -1, playMode: PlayMode.Alternate })
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      this.blob(0, 420, -130, -140, 46, 54, 1.08, 26000)
      this.blob(1, 380, this.w() - 240, this.h() * 0.14, -50, 30, 0.94, 30000)
      this.blob(2, 400, -150, this.h() * 0.86 - 400, 40, -46, 1.06, 28000)
      this.blob(3, 360, this.w() - 250, this.h() - 240, -34, -40, 1.10, 32000)
    }
    .width('100%')
    .height('100%')
    .linearGradient({ angle: 165, colors: [[palette(this.rev).bg2, 0], [palette(this.rev).bg1, 0.46], [isDay(this.rev) ? palette(this.rev).bg1 : palette(this.rev).l1, 1]] })
    .clip(true)
  }
}
