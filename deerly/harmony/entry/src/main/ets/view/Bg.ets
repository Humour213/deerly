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

  @Builder
  blob(color: string, size: number, x: number, y: number, op: number, dx: number, dy: number, sc: number, dur: number) {
    Column()
      .width(size)
      .height(size)
      .borderRadius(size / 2)
      .position({ x: x, y: y })
      .radialGradient({ center: ['50%', '50%'], radius: '50%', colors: [[color, 0], [fade(color), 0.66], [fade(color), 1]] })
      .opacity(op)
      .translate({ x: this.drift ? dx : 0, y: this.drift ? dy : 0 })
      .scale({ x: this.drift ? sc : 1, y: this.drift ? sc : 1 })
      .animation({ duration: dur, curve: Curve.EaseInOut, iterations: -1, playMode: PlayMode.Alternate })
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      this.blob(palette(this.rev).am2, 420, -130, -140, isDay() ? 0.34 : 0.52, 46, 54, 1.08, 26000)
      this.blob(palette(this.rev).am1, 380, this.w() - 240, this.h() * 0.14, isDay() ? 0.32 : 0.48, -50, 30, 0.94, 30000)
      this.blob(palette(this.rev).am3, 400, -150, this.h() * 0.86 - 400, isDay() ? 0.30 : 0.44, 40, -46, 1.06, 28000)
      this.blob(palette(this.rev).am4, 360, this.w() - 250, this.h() - 240, isDay() ? 0.32 : 0.46, -34, -40, 1.10, 32000)
    }
    .width('100%')
    .height('100%')
    .linearGradient({ angle: 165, colors: [[palette(this.rev).bg2, 0], [palette(this.rev).bg1, 0.46], [isDay() ? palette(this.rev).bg1 : palette(this.rev).l1, 1]] })
    .clip(true)
  }
}
