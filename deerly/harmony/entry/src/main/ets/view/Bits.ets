import { curves } from '@kit.ArkUI';
import { C_RED, C_RED_INK, C_TXT2 } from '../common/Data';

@Component
export struct TabItem {
  label: string = '';
  icon: Resource = $r('sys.symbol.house');
  iconOn: Resource = $r('sys.symbol.house_fill');
  on: boolean = false;
  onTap: () => void = () => {};
  @State down: boolean = false;

  build() {
    Column() {
      SymbolGlyph(this.on ? this.iconOn : this.icon)
        .fontSize(21)
        .fontColor([this.on ? '#FF5B72' : 'rgba(235,235,245,0.62)'])
      Text(this.label)
        .fontSize(10)
        .fontWeight(this.on ? FontWeight.Bold : FontWeight.Medium)
        .fontColor(this.on ? '#FF5B72' : 'rgba(235,235,245,0.62)')
        .letterSpacing(0.2)
        .margin({ top: 3 })
    }
    .layoutWeight(1)
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .borderRadius(26)
    .backgroundColor(this.on ? 'rgba(255,255,255,0.09)' : '#00000000')
    .border({ width: 1, color: this.on ? 'rgba(255,255,255,0.10)' : 'rgba(255,255,255,0.00)' })
    .scale({ x: this.down ? 0.93 : 1, y: this.down ? 0.93 : 1 })
    .animation({ duration: 140, curve: Curve.EaseOut })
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
export struct PinDots {
  @Prop count: number = 0;
  @Prop total: number = 4;
  @Prop shakeX: number = 0;

  build() {
    Row({ space: 16 }) {
      ForEach([0, 1, 2, 3], (i: number) => {
        Stack() {
          Circle()
            .width(i < this.count ? 15 : 13)
            .height(i < this.count ? 15 : 13)
            .backgroundColor(i < this.count ? C_RED : 'rgba(255,255,255,0.18)')
            .shadow(i < this.count ? { radius: 20, color: 'rgba(250,45,72,0.85)' } : { radius: 0, color: '#00000000' })
        }
        .width(26)
        .height(26)
        .borderRadius(13)
        .backgroundColor(i < this.count ? 'rgba(250,45,72,0.22)' : '#00000000')
        .scale({ x: i < this.count ? 1.08 : 1, y: i < this.count ? 1.08 : 1 })
        .animation({ duration: 180, curve: curves.cubicBezierCurve(0.3, 1.4, 0.5, 1) })
      }, (i: number) => 'pd' + i)
    }
    .width(152)
    .height(26)
    .justifyContent(FlexAlign.Center)
    .margin({ top: 8, bottom: 26 })
    .translate({ x: this.shakeX })
    .animation({ duration: 120, curve: Curve.EaseInOut })
  }
}

@Component
export struct PadKey {
  k: string = '';
  ghost: boolean = false;
  sz: number = 72;
  onTap: (k: string) => void = () => {};
  @State down: boolean = false;

  build() {
    Stack() {
      if (this.ghost) {
        SymbolGlyph($r('sys.symbol.delete_left'))
          .fontSize(20)
          .fontColor([C_TXT2])
      } else {
        Text(this.k)
          .fontSize(this.sz > 70 ? 27 : 25)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
      }
    }
    .width(this.sz)
    .height(this.sz)
    .borderRadius(this.sz / 2)
    .backgroundColor(this.ghost
      ? (this.down ? 'rgba(255,255,255,0.14)' : 'rgba(255,255,255,0.04)')
      : (this.down ? 'rgba(255,255,255,0.24)' : 'rgba(255,255,255,0.10)'))
    .border({ width: 1, color: this.ghost ? 'rgba(255,255,255,0.00)' : 'rgba(255,255,255,0.09)' })
    .shadow(this.ghost ? { radius: 0, color: '#00000000' } : { radius: 14, color: 'rgba(0,0,0,0.55)', offsetY: 8 })
    .scale({ x: this.down ? 0.93 : 1, y: this.down ? 0.93 : 1 })
    .animation({ duration: 90, curve: Curve.EaseOut })
    .onTouch((e: TouchEvent) => {
      if (e.type === TouchType.Down) {
        this.down = true;
      } else if (e.type === TouchType.Up || e.type === TouchType.Cancel) {
        this.down = false;
      }
    })
    .onClick(() => this.onTap(this.k))
  }
}

@Component
export struct AmberBtn {
  label: string = '';
  onTap: () => void = () => {};
  @State down: boolean = false;

  build() {
    Stack() {
      Text(this.label)
        .fontSize(15.5)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF')
        .letterSpacing(0.15)
    }
    .width('100%')
    .height(54)
    .borderRadius(16)
    .linearGradient({ angle: 135, colors: [['#FF6B84', 0], ['#FA2D48', 0.62], ['#E11D3A', 1]] })
    .shadow({ radius: this.down ? 20 : 26, color: 'rgba(250,45,72,0.46)', offsetX: 0, offsetY: this.down ? 8 : 14 })
    .scale({ x: this.down ? 0.965 : 1, y: this.down ? 0.965 : 1 })
    .opacity(this.down ? 0.94 : 1)
    .animation({ duration: 160, curve: curves.cubicBezierCurve(0.3, 1.4, 0.5, 1) })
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
export struct GhostBtn {
  label: string = '';
  onTap: () => void = () => {};
  @State down: boolean = false;

  build() {
    Stack() {
      Text(this.label)
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor('#FFFFFF')
    }
    .width('100%')
    .height(52)
    .borderRadius(16)
    .backgroundColor(this.down ? 'rgba(255,255,255,0.15)' : 'rgba(255,255,255,0.09)')
    .border({ width: 1, color: 'rgba(255,255,255,0.10)' })
    .scale({ x: this.down ? 0.97 : 1, y: this.down ? 0.97 : 1 })
    .animation({ duration: 140, curve: Curve.EaseOut })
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
export struct SheetHead {
  kicker: string = '';
  onClose: () => void = () => {};
  @State down: boolean = false;

  build() {
    Row() {
      Text(this.kicker)
        .fontSize(11)
        .fontWeight(FontWeight.Bold)
        .fontColor(C_RED_INK)
        .letterSpacing(1.1)
      Blank()
      Stack() {
        SymbolGlyph($r('sys.symbol.xmark'))
          .fontSize(15)
          .fontColor(['rgba(235,235,245,0.62)'])
      }
      .width(32)
      .height(32)
      .borderRadius(16)
      .backgroundColor('rgba(255,255,255,0.10)')
      .border({ width: 1, color: 'rgba(255,255,255,0.07)' })
      .scale({ x: this.down ? 0.88 : 1, y: this.down ? 0.88 : 1 })
      .animation({ duration: 120, curve: Curve.EaseOut })
      .onTouch((e: TouchEvent) => {
        if (e.type === TouchType.Down) {
          this.down = true;
        } else if (e.type === TouchType.Up || e.type === TouchType.Cancel) {
          this.down = false;
        }
      })
      .onClick(() => this.onClose())
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
  }
}

@Component
export struct Chip {
  label: string = '';
  on: boolean = false;
  onTap: () => void = () => {};
  fontSize: number = 12.5;
  padH: number = 13;
  padV: number = 9;
  @State down: boolean = false;

  build() {
    Text(this.label)
      .fontSize(this.fontSize)
      .fontWeight(FontWeight.Medium)
      .fontColor(this.on ? '#FF93A4' : 'rgba(235,235,245,0.70)')
      .padding({ left: this.padH, right: this.padH, top: this.padV, bottom: this.padV })
      .borderRadius(999)
      .backgroundColor(this.on ? 'rgba(250,45,72,0.20)' : (this.down ? 'rgba(118,118,128,0.38)' : 'rgba(118,118,128,0.24)'))
      .border({ width: 1, color: this.on ? 'rgba(250,45,72,0.65)' : 'rgba(255,255,255,0.07)' })
      .scale({ x: this.down ? 0.94 : 1, y: this.down ? 0.94 : 1 })
      .animation({ duration: 110, curve: Curve.EaseOut })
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
