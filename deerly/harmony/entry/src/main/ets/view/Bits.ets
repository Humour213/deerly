import { curves } from '@kit.ArkUI';
import { accent, accentInk, accentSoft, accentDeep, accentA, cShadow, cTxt, cTxt2, cTxtA, cOverlay } from '../common/Data';

@Component
export struct TabItem {
  @StorageLink('rev') rev: number = 0;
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
        .fontColor([this.on ? accent(this.rev) : cTxt2(this.rev)])
      Text(this.label)
        .fontSize(10)
        .fontWeight(this.on ? FontWeight.Bold : FontWeight.Medium)
        .fontColor(this.on ? accent(this.rev) : cTxt2(this.rev))
        .letterSpacing(0.2)
        .margin({ top: 3 })
    }
    .layoutWeight(1)
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .borderRadius(26)
    .backgroundColor(this.on ? cOverlay(0.09, this.rev) : '#00000000')
    .border({ width: 1, color: this.on ? cOverlay(0.10, this.rev) : cOverlay(0.0, this.rev) })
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
  @StorageLink('rev') rev: number = 0;
  @Prop @Watch('onErrChange') error: boolean = false;
  @Prop count: number = 0;
  @Prop total: number = 4;
  @State shakeX: number = 0;

  onErrChange(): void {
    if (!this.error) {
      return;
    }
    const ui = this.getUIContext();
    this.shakeX = 0;
    setTimeout(() => {
      ui.animateTo({ duration: 90, curve: Curve.EaseInOut }, () => {
        this.shakeX = -7;
      });
    }, 0);
    setTimeout(() => {
      ui.animateTo({ duration: 180, curve: Curve.EaseInOut }, () => {
        this.shakeX = 7;
      });
    }, 90);
    setTimeout(() => {
      ui.animateTo({ duration: 90, curve: Curve.EaseInOut }, () => {
        this.shakeX = 0;
      });
    }, 270);
  }

  build() {
    Row({ space: 16 }) {
      ForEach([0, 1, 2, 3], (i: number) => {
        Stack() {
          if (i < this.count) {
            Circle()
              .width(21)
              .height(21)
              .fill(accentA(0.14, this.rev))
              .animation({ duration: 180, curve: Curve.EaseOut })
            Circle()
              .width(17)
              .height(17)
              .fill(accentA(0.22, this.rev))
              .animation({ duration: 180, curve: Curve.EaseOut })
          }
          Circle()
            .width(13)
            .height(13)
            .fill(i < this.count ? accent(this.rev) : cOverlay(0.18, this.rev))
            .animation({ duration: 180, curve: Curve.EaseOut })
        }
        .width(13)
        .height(13)
      }, (i: number) => 'pd' + i)
    }
    .width(this.total === 4 ? 152 : (this.total * 13 + (this.total - 1) * 16))
    .height(13)
    .justifyContent(FlexAlign.Center)
    .translate({ x: this.shakeX })
    .margin({ top: 8, bottom: 26 })
  }
}

@Component
export struct PadKey {
  @StorageLink('rev') rev: number = 0;
  k: string = '';
  ghost: boolean = false;
  sz: number = 72;
  onTap: (k: string) => void = () => {};
  @State down: boolean = false;

  build() {
    Stack() {
      if (this.ghost) {
        SymbolGlyph($r('sys.symbol.delete_left'))
          .fontSize(18)
          .fontColor([cTxt2(this.rev)])
      } else {
        Text(this.k)
          .fontSize(27)
          .fontWeight(FontWeight.Medium)
          .fontColor(cTxt(this.rev))
      }
    }
    .width(this.sz)
    .height(this.sz)
    .borderRadius(this.sz / 2)
    .backgroundColor(this.ghost
      ? (this.down ? cOverlay(0.14, this.rev) : cOverlay(0.04, this.rev))
      : (this.down ? cOverlay(0.24, this.rev) : cOverlay(0.10, this.rev)))
    .border({
      width: { top: 1, right: 1, bottom: 1, left: 1 },
      color: {
        top: this.ghost ? cOverlay(0.0, this.rev) : cOverlay(0.22, this.rev),
        right: this.ghost ? cOverlay(0.0, this.rev) : cOverlay(0.09, this.rev),
        bottom: this.ghost ? cOverlay(0.0, this.rev) : cOverlay(0.07, this.rev),
        left: this.ghost ? cOverlay(0.0, this.rev) : cOverlay(0.09, this.rev)
      }
    })
    .shadow(this.ghost ? { radius: 0, color: '#00000000' } : { radius: 18, color: cShadow(0.42, this.rev), offsetY: 10 })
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
  @StorageLink('rev') rev: number = 0;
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
    .linearGradient({ angle: 135, colors: [[accentSoft(this.rev), 0], [accent(this.rev), 0.62], [accentDeep(this.rev), 1]] })
    .shadow({ radius: this.down ? 20 : 26, color: accentA(0.46, this.rev), offsetX: 0, offsetY: this.down ? 8 : 14 })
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
  @StorageLink('rev') rev: number = 0;
  label: string = '';
  onTap: () => void = () => {};
  @State down: boolean = false;

  build() {
    Stack() {
      Text(this.label)
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor(cTxt(this.rev))
    }
    .width('100%')
    .height(52)
    .borderRadius(16)
    .backgroundColor(this.down ? cOverlay(0.15, this.rev) : cOverlay(0.09, this.rev))
    .border({ width: 1, color: cOverlay(0.10, this.rev) })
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
  @StorageLink('rev') rev: number = 0;
  kicker: string = '';
  onClose: (() => void) | null = null;
  onHelp: (() => void) | null = null;
  @State down: boolean = false;
  @State helpDown: boolean = false;

  @Builder
  closeButton() {
    Stack() {
      SymbolGlyph($r('sys.symbol.xmark'))
        .fontSize(15)
        .fontColor([cTxt2(this.rev)])
    }
    .width(32)
    .height(32)
    .borderRadius(16)
    .backgroundColor(cOverlay(0.10, this.rev))
    .border({ width: 1, color: cOverlay(0.07, this.rev) })
    .scale({ x: this.down ? 0.88 : 1, y: this.down ? 0.88 : 1 })
    .animation({ duration: 120, curve: Curve.EaseOut })
    .onTouch((e: TouchEvent) => {
      if (e.type === TouchType.Down) {
        this.down = true;
      } else if (e.type === TouchType.Up || e.type === TouchType.Cancel) {
        this.down = false;
      }
    })
    .onClick(() => {
      const cb: (() => void) | null = this.onClose;
      if (cb !== null) {
        cb();
      }
    })
  }

  @Builder
  helpButton() {
    Stack() {
      SymbolGlyph($r('sys.symbol.info_circle'))
        .fontSize(16)
        .fontColor([cTxt2(this.rev)])
    }
    .width(32)
    .height(32)
    .borderRadius(16)
    .backgroundColor(cOverlay(0.10, this.rev))
    .border({ width: 1, color: cOverlay(0.07, this.rev) })
    .margin({ right: 8 })
    .scale({ x: this.helpDown ? 0.88 : 1, y: this.helpDown ? 0.88 : 1 })
    .animation({ duration: 120, curve: Curve.EaseOut })
    .onTouch((e: TouchEvent) => {
      if (e.type === TouchType.Down) {
        this.helpDown = true;
      } else if (e.type === TouchType.Up || e.type === TouchType.Cancel) {
        this.helpDown = false;
      }
    })
    .onClick(() => {
      const cb: (() => void) | null = this.onHelp;
      if (cb !== null) {
        cb();
      }
    })
  }

  build() {
    Row() {
      Text(this.kicker)
        .fontSize(11)
        .fontWeight(FontWeight.Bold)
        .fontColor(accentInk(this.rev))
        .letterSpacing(1.1)
      Blank()
      if (this.onHelp !== null) {
        this.helpButton()
      }
      if (this.onClose !== null) {
        this.closeButton()
      }
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
  }
}

@Component
export struct Chip {
  @StorageLink('rev') rev: number = 0;
  @Prop label: string = '';
  @Prop on: boolean = false;
  onTap: () => void = () => {};
  @Prop fontSize: number = 12.5;
  @Prop padH: number = 13;
  @Prop padV: number = 9;
  @Prop full: boolean = false;
  @State down: boolean = false;

  build() {
    Text(this.label)
      .fontSize(this.fontSize)
      .fontWeight(FontWeight.Medium)
      .fontColor(this.on ? accentInk(this.rev) : cTxtA(0.70, this.rev))
      .maxLines(1)
      .textOverflow({ overflow: TextOverflow.Ellipsis })
      .textAlign(TextAlign.Center)
      .constraintSize({ minWidth: this.full ? '100%' : 0 })
      .padding({ left: this.padH, right: this.padH, top: this.padV, bottom: this.padV })
      .borderRadius(999)
      .backgroundColor(this.on ? accentA(0.20, this.rev) : (this.down ? 'rgba(118,118,128,0.38)' : 'rgba(118,118,128,0.24)'))
      .border({ width: 1, color: this.on ? accentA(0.65, this.rev) : cOverlay(0.07, this.rev) })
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

@Component
export struct SiteIcon {
  @StorageLink('rev') rev: number = 0;
  @Prop site: string = '';
  @Prop label: string = '';
  @Prop sz: number = 34;
  @State failed: boolean = false;

  build() {
    Stack({ alignContent: Alignment.Center }) {
      if (!this.failed && this.site !== '') {
        Image('https://' + this.site + '/favicon.ico')
          .width(this.sz * 0.64)
          .height(this.sz * 0.64)
          .objectFit(ImageFit.Contain)
          .borderRadius(4)
          .onError(() => {
            this.failed = true;
          })
      } else {
        Text(String(this.label !== '' ? this.label : this.site).slice(0, 1).toUpperCase())
          .fontSize(this.sz * 0.4)
          .fontWeight(FontWeight.Bold)
          .fontColor(cTxt(this.rev))
      }
    }
    .width(this.sz)
    .height(this.sz)
    .borderRadius(this.sz * 0.3)
    .backgroundColor(cOverlay(0.09, this.rev))
    .border({ width: 1, color: cOverlay(0.07, this.rev) })
    .clip(true)
  }
}
