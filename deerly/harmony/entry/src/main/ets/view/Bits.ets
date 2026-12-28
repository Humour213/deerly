import { curves } from '@kit.ArkUI';
import { accent, accentInk, accentSoft, accentDeep, accentA, cShadow, cTxt, cTxt2, cTxt3, cTxtA, cOverlay, cInputBg, cOnArt, avatarPreset, haptic, isDay, levelArt, palette, pressCurve, pressScale, SHEET_IN_MS, SHEET_OUT_MS, slideCurve } from '../common/Data';

/**
 * 半窗衔接动画（可复用）：半窗内切换视图（如鹿角成长 → 等级大图），或已有半窗切换为另一个半窗时使用。
 * 旧内容淡出并微微上移，新内容自下淡入；切换状态时用 animateTo 包裹即可。
 */
export function sheetSwapTransition(): TransitionEffect {
  return TransitionEffect.asymmetric(
    TransitionEffect.opacity(0)
      .combine(TransitionEffect.translate({ y: 16 }))
      .animation({ duration: SHEET_IN_MS, curve: slideCurve() }),
    TransitionEffect.opacity(0)
      .combine(TransitionEffect.translate({ y: -10 }))
      .animation({ duration: SHEET_OUT_MS, curve: slideCurve() })
  );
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
    .scale(pressScale(this.down))
    .animation({ curve: pressCurve() })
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

/** 4×3 数字口令键盘（引导设口令与解锁页共用）。 */
@Component
export struct PinPad {
  padWidth: number = 252;
  keySize: number = 72;
  onTap: (k: string) => void = () => {};
  private rows: string[][] = [['1', '2', '3'], ['4', '5', '6'], ['7', '8', '9'], ['', '0', '⌫']];

  build() {
    Column({ space: 10 }) {
      ForEach(this.rows, (row: string[], ri: number) => {
        Row({ space: 10 }) {
          ForEach(row, (k: string) => {
            if (k === '') {
              Row()
                .width(this.keySize)
                .height(this.keySize)
            } else {
              PadKey({
                k: k,
                ghost: k === '⌫',
                sz: this.keySize,
                onTap: (kk: string) => {
                  this.onTap(kk);
                }
              })
            }
          }, (k: string) => ri + '-' + k)
        }
      }, (row: string[], ri: number) => 'prow-' + ri)
    }
    .width(this.padWidth)
  }
}

/** 底部弹层顶部抓手：全部弹层共用，保证拖动条样式一致。 */
@Component
export struct DragBar {
  @StorageLink('rev') rev: number = 0;

  build() {
    Row() {
      Column()
        .width(40)
        .height(5)
        .borderRadius(999)
        .backgroundColor(cOverlay(0.24, this.rev))
    }
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .margin({ bottom: 12 })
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
    .shadow({ radius: this.down ? 34 : 26, color: accentA(0.46, this.rev), offsetX: 0, offsetY: this.down ? 16 : 14 })
    .scale(pressScale(this.down))
    .animation({ curve: pressCurve() })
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
    .scale(pressScale(this.down))
    .animation({ curve: pressCurve() })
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
    .scale(pressScale(this.down, true))
    .animation({ curve: pressCurve() })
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
    .scale(pressScale(this.helpDown, true))
    .animation({ curve: pressCurve() })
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
      .scale(pressScale(this.down, true))
      .animation({ curve: pressCurve() })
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

const SL_INSET: number = 19;
const SL_KNOB_W: number = 38;
const SL_KNOB_H: number = 22;
const SL_TRACK_H: number = 8;
const SL_AREA_H: number = 44;

/**
 * 档位滑条：按住滑钮放大、拖动带阻尼、松手弹簧吸附到档位。
 * 记录半窗的心情档位与涂装页的显示模式共用同一套交互。
 */
@Component
export struct PickSlider {
  @StorageLink('rev') rev: number = 0;
  labels: string[] = [];
  @Prop @Watch('onValue') value: number = 0;
  @Prop pillW: number = 54;
  @Prop showStops: boolean = false;
  hintLeft: string = '';
  hintRight: string = '';
  onPick: (i: number) => void = (i: number) => {};
  @State posF: number = 0;
  @State cur: number = 0;
  @State knobDown: boolean = false;
  @State boxW: number = 0;
  private moving: boolean = false;

  aboutToAppear(): void {
    this.cur = this.clampIdx(this.value);
    this.posF = this.cur / this.span();
  }

  onValue(): void {
    if (this.moving) {
      return;
    }
    const v: number = this.clampIdx(this.value);
    if (v === this.cur) {
      return;
    }
    this.cur = v;
    this.getUIContext().animateTo({ curve: curves.springMotion(0.36, 0.46) }, () => {
      this.posF = v / this.span();
    });
  }

  private n(): number {
    return Math.max(2, this.labels.length);
  }

  private span(): number {
    return this.n() - 1;
  }

  private clampIdx(v: number): number {
    return Math.max(0, Math.min(this.n() - 1, Math.round(v)));
  }

  private stops(): number[] {
    const out: number[] = [];
    for (let i = 0; i < this.n(); i++) {
      out.push(i);
    }
    return out;
  }

  private trackW(): number {
    return Math.max(0, this.boxW - SL_INSET * 2);
  }

  private knobX(): number {
    return this.posF * this.trackW();
  }

  private pillX(): number {
    const x: number = this.knobX() + (SL_KNOB_W - this.pillW) / 2;
    return Math.max(0, Math.min(Math.max(0, this.boxW - this.pillW), x));
  }

  private tickX(i: number): number {
    const tw: number = this.trackW();
    if (i <= 0) {
      return 3;
    }
    if (i >= this.n() - 1) {
      return tw - 3;
    }
    return tw * i / this.span();
  }

  private stopX(i: number): number {
    return this.trackW() * i / this.span() + SL_INSET;
  }

  private setAt(x: number): void {
    const tw: number = this.trackW();
    if (tw <= 0) {
      return;
    }
    const target: number = Math.max(0, Math.min(1, (x - SL_INSET) / tw));
    this.posF = this.posF + (target - this.posF) * 0.38;
    const i: number = Math.round(target * this.span());
    if (i !== this.cur) {
      this.cur = i;
      haptic('select');
      this.onPick(i);
    }
  }

  private pressKnob(down: boolean): void {
    this.getUIContext().animateTo({ curve: curves.springMotion(0.26, 0.42) }, () => {
      this.knobDown = down;
    });
  }

  private release(): void {
    const target: number = this.cur / this.span();
    this.moving = false;
    this.getUIContext().animateTo({ curve: curves.springMotion(0.36, 0.46) }, () => {
      this.knobDown = false;
      this.posF = target;
    });
  }

  build() {
    Column() {
      Stack({ alignContent: Alignment.TopStart }) {
        Row() {
          Text(this.labels.length > this.cur ? this.labels[this.cur] : '')
            .fontSize(11)
            .fontWeight(FontWeight.Bold)
            .fontColor(accentInk(this.rev))
            .letterSpacing(0.8)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .padding({ left: 8, right: 8 })
        }
        .constraintSize({ minWidth: this.pillW })
        .height(SL_KNOB_H)
        .justifyContent(FlexAlign.Center)
        .borderRadius(999)
        .backgroundColor(accentA(0.16, this.rev))
        .border({ width: 1, color: accentA(0.30, this.rev) })
        .translate({ x: this.pillX() })
      }
      .width('100%')
      .height(SL_KNOB_H)

      Stack({ alignContent: Alignment.TopStart }) {
        Row()
          .position({ x: SL_INSET, y: 18 })
          .width(this.trackW())
          .height(SL_TRACK_H)
          .borderRadius(999)
          .backgroundColor(cOverlay(0.10, this.rev))
        Row()
          .position({ x: SL_INSET, y: 18 })
          .width(this.trackW() * this.posF)
          .height(SL_TRACK_H)
          .borderRadius(999)
          .linearGradient({ angle: 90, colors: [[accentA(0.28, this.rev), 0], [accent(this.rev), 1]] })
        ForEach(this.stops(), (i: number) => {
          Row()
            .width(4)
            .height(4)
            .borderRadius(2)
            .backgroundColor('#000000')
            .opacity(0.28)
            .position({ x: SL_INSET + this.tickX(i) - 2, y: 20 })
        }, (i: number) => 'sl-tick-' + i)
        Row()
          .position({ x: this.knobX(), y: 11 })
          .width(SL_KNOB_W)
          .height(SL_KNOB_H)
          .borderRadius(999)
          .backgroundColor('#FFFFFF')
          .shadow({ radius: this.knobDown ? 18 : 14, color: accentA(0.45, this.rev), offsetY: 3 })
          .scale({ x: this.knobDown ? 1.18 : 1, y: this.knobDown ? 1.18 : 1 })
      }
      .width('100%')
      .height(SL_AREA_H)
      .margin({ top: 16 })
      .onAreaChange((oldV: Area, newV: Area) => {
        const w: string = newV.width.toString();
        this.boxW = parseFloat(w);
      })
      .onTouch((e: TouchEvent) => {
        if (e.type === TouchType.Down) {
          this.moving = true;
          this.pressKnob(true);
          if (e.touches.length > 0) {
            this.setAt(e.touches[0].x);
          }
        } else if (e.type === TouchType.Move) {
          if (e.touches.length > 0) {
            this.setAt(e.touches[0].x);
          }
        } else if (e.type === TouchType.Up || e.type === TouchType.Cancel) {
          this.release();
        }
      })

      if (this.showStops) {
        Stack({ alignContent: Alignment.TopStart }) {
          ForEach(this.stops(), (i: number) => {
            Text(this.labels[i])
              .fontSize(12)
              .fontColor(i === this.cur ? accentInk(this.rev) : cTxt2(this.rev))
              .letterSpacing(0.4)
              .width(56)
              .textAlign(TextAlign.Center)
              .position({ x: Math.max(0, Math.min(Math.max(0, this.boxW - 56), this.stopX(i) - 28)), y: 0 })
          }, (i: number) => 'sl-lb-' + i)
        }
        .width('100%')
        .height(18)
        .margin({ top: 8 })
      } else if (this.hintLeft !== '' || this.hintRight !== '') {
        Row() {
          Text(this.hintLeft)
            .fontSize(12)
            .fontColor(cTxt2(this.rev))
            .letterSpacing(0.7)
          Blank()
          Text(this.hintRight)
            .fontSize(12)
            .fontColor(accentInk(this.rev))
            .letterSpacing(0.7)
        }
        .width('100%')
        .padding({ left: 2, right: 2 })
        .margin({ top: 8 })
      }
    }
    .width('100%')
  }
}

/**
 * 全应用统一的输入框（对应安卓 ui/components/Widgets.kt 的 DeerInput）：
 * - 基于 TextArea，高度随内容行数自适应增高，不写死单行高度；
 * - minH 是最小高度（一行时保持原设计高度），文字换行后自然长高；
 * - maxLen <= 0 表示不设上限（如「感想」）；
 * - 所有页面 / 半窗都用这一个组件，接口一致。
 */
@Component
export struct DeerInput {
  @StorageLink('rev') rev: number = 0;
  @Prop value: string = '';
  onChange: (v: string) => void = (v: string) => {};
  placeholder: string = '';
  /** 最大字符数：<= 0 表示不设上限。 */
  maxLen: number = 0;
  numeric: boolean = false;
  /** 最小高度（vp）。 */
  minH: number = 46;
  fs: number = 15;
  padH: number = 14;
  /** 大于 0 时单独指定左内边距（如带左侧图标的搜索框）。 */
  padL: number = 0;
  padV: number = 11;
  radius: number = 14;
  /** 空串用默认输入框底色；传 '#00000000' 可透明。 */
  bg: string = '';
  /** 空串用透明描边；传入颜色作为未聚焦时的描边色。 */
  idleBorder: string = '';
  showBorder: boolean = true;
  /** 首次进入页面是否允许自动弹键盘（搜索框等传 false）。 */
  autoKeyboard: boolean = true;
  /** 行高（vp）：<= 0 按字号自动计算。 */
  lineHeight: number = 0;
  marginTop: number = 0;
  inputId: string = '';
  onFocusChange: (f: boolean) => void = (f: boolean) => {};
  @State focused: boolean = false;

  build() {
    TextArea({ text: this.value, placeholder: this.placeholder })
      .id(this.inputId)
      .width('100%')
      .constraintSize({ minHeight: this.minH })
      .fontSize(this.fs)
      .fontColor(cTxt(this.rev))
      .placeholderColor(cTxt3(this.rev))
      .backgroundColor(this.bg !== '' ? this.bg : cInputBg(this.rev))
      .borderRadius(this.radius)
      .border({
        width: this.showBorder ? 1 : 0,
        color: this.focused ? accentA(0.65, this.rev) : (this.idleBorder !== '' ? this.idleBorder : cOverlay(0.0, this.rev))
      })
      .padding({
        left: this.padL > 0 ? this.padL : this.padH,
        right: this.padH,
        top: this.padV,
        bottom: this.padV
      })
      .maxLength(this.maxLen > 0 ? this.maxLen : 1000000)
      .type(this.numeric ? TextAreaType.NUMBER : TextAreaType.NORMAL)
      .lineHeight(this.lineHeight > 0 ? this.lineHeight : Math.round(this.fs * 1.45))
      .margin({ top: this.marginTop })
      .enableKeyboardOnFocus(this.autoKeyboard)
      .onFocus(() => {
        this.focused = true;
        this.onFocusChange(true);
      })
      .onBlur(() => {
        this.focused = false;
        this.onFocusChange(false);
      })
      .onChange((v: string) => {
        this.onChange(v);
      })
  }
}

/**
 * 头像（首页右上角 / 我的页资料卡 / 头像选择半窗共用，对应安卓 DeerAvatar）：
 * 空 = 昵称首字 + 主题渐变；lv01..lv11 = 内置鹿等级插画（随白天 / 黑夜切换）；其余 = 相册导入的本地图片。
 */
@Component
export struct DeerAvatar {
  @StorageLink('rev') rev: number = 0;
  @Prop name: string = '';
  @Prop avatar: string = '';
  @Prop sz: number = 38;
  @Prop fs: number = 15;

  build() {
    Stack({ alignContent: Alignment.Center }) {
      if (avatarPreset(this.avatar) > 0) {
        Image(levelArt(avatarPreset(this.avatar), isDay(this.rev)))
          .width(this.sz * 0.84)
          .height(this.sz * 0.84)
          .objectFit(ImageFit.Contain)
      } else if (this.avatar !== '') {
        Image('file://' + this.avatar)
          .width(this.sz)
          .height(this.sz)
          .objectFit(ImageFit.Cover)
      } else {
        Text((this.name || '机').slice(0, 1))
          .fontSize(this.fs)
          .fontWeight(FontWeight.Bold)
          .fontColor(cOnArt(this.rev))
      }
    }
    .width(this.sz)
    .height(this.sz)
    .borderRadius(this.sz / 2)
    .clip(true)
    .linearGradient({
      angle: 150,
      colors: [[palette(this.rev).l4, 0], [palette(this.rev).l3, 0.42], [palette(this.rev).l2, 1]]
    })
  }
}
