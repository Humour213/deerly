import {accent, accentInk, accentSoft, beep, cCard, cOverlay, cSep, cSheet, cTxt, cTxt2, cTxt3, db, haptic, isDay, save, pressScale, pressCurve} from '../common/Data';
import { DragBar, SheetHead } from './Bits';

/** 开关行。Toggle 放在独立子组件里用 @Prop 接收状态，避免父组件重绘时被旧值改回。 */
@Component
struct PrivacySwitchRow {
  title: string = '';
  @Prop on: boolean = false;
  last: boolean = false;
  onChange: (v: boolean) => void = () => {};
  @StorageLink('rev') rev: number = 0;

  build() {
    Column() {
      Row() {
        Text(this.title)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor(cTxt(this.rev))
          .layoutWeight(1)
          .padding({ right: 12 })

        Toggle({ type: ToggleType.Switch, isOn: this.on })
          .width(50)
          .height(30)
          .selectedColor(isDay(this.rev) ? accentSoft(this.rev) : accent(this.rev))
          .switchStyle({
            pointColor: '#FFFFFF',
            unselectedColor: cOverlay(0.28, this.rev)
          })
          .onChange((isOn: boolean) => {
            this.onChange(isOn);
          })
      }
      .width('100%')
      .padding({ top: 15, bottom: 15 })
      .alignItems(VerticalAlign.Center)

      if (!this.last) {
        Column()
          .width('100%')
          .height(1)
          .backgroundColor(cSep(this.rev))
      }
    }
    .width('100%')
  }
}

/** 隐私二级菜单（对应安卓 PrivacySheet.kt）：口令开关 / 修改口令 / 计算器外壳 / 提示音与震动。 */
@Component
export struct PrivacySheet {
  onClose: () => void = () => {};
  onChangePass: () => void = () => {};
  onEnablePass: () => void = () => {};
  @StorageLink('rev') rev: number = 0;
  // 固定表头高度：由 onAreaChange 实测，作为滚动内容顶部占位。
  @State headH: number = 110;
  @State downTag: string = '';

  private hasPass(): boolean {
    const r: number = this.rev;
    return r < 0 ? false : db().profile.pass !== '';
  }

  private passOn(): boolean {
    const r: number = this.rev;
    return r < 0 ? false : (db().profile.passOn && db().profile.pass !== '');
  }

  private shellOn(): boolean {
    const r: number = this.rev;
    return r < 0 ? true : db().profile.shell;
  }

  private soundOn(): boolean {
    const r: number = this.rev;
    return r < 0 ? true : db().profile.sound;
  }

  @Builder
  linkRow(title: string) {
    Column() {
      Row() {
        Text(title)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor(cTxt(this.rev))
          .layoutWeight(1)

        SymbolGlyph($r('sys.symbol.chevron_right'))
          .fontSize(16)
          .fontColor([accentInk(this.rev)])
      }
      .width('100%')
      .padding({ top: 15, bottom: 15 })
      .alignItems(VerticalAlign.Center)

      Column()
        .width('100%')
        .height(1)
        .backgroundColor(cSep(this.rev))
    }
    .width('100%')
    .scale(pressScale(this.downTag === title))
    .animation({ curve: pressCurve() })
    .onTouch((e: TouchEvent) => {
      if (e.type === TouchType.Down) {
        this.downTag = title;
      } else if (e.type === TouchType.Up || e.type === TouchType.Cancel) {
        this.downTag = '';
      }
    })
    .onClick(() => {
      haptic('tap');
      this.onChangePass();
    })
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      Scroll() {
        Column() {
          Column().height(this.headH)
          Column() {
            PrivacySwitchRow({
              title: '解锁口令',
              on: this.passOn(),
              last: false,
              onChange: (v: boolean) => {
                if (v && !this.hasPass()) {
                  // 还没设过口令：先走设置口令流程，设置成功后由外层顺带打开。
                  this.onEnablePass();
                } else {
                  db().profile.passOn = v;
                  save();
                  haptic('select');
                }
              }
            })
            this.linkRow(this.hasPass() ? '修改口令' : '设置口令')
            PrivacySwitchRow({
              title: '启动计算器外壳',
              on: this.shellOn(),
              last: false,
              onChange: (v: boolean) => {
                db().profile.shell = v;
                save();
                haptic('select');
              }
            })
            PrivacySwitchRow({
              title: '提示音与震动',
              on: this.soundOn(),
              last: true,
              onChange: (v: boolean) => {
                db().profile.sound = v;
                save();
                if (v) {
                  beep('ding');
                  haptic('success');
                }
              }
            })
          }
          .width('100%')
          .padding({ left: 16, right: 16 })
          .borderRadius(20)
          .backgroundColor(cCard(this.rev))
          .border({ width: 1, color: cOverlay(0.05, this.rev) })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding({ left: 18, right: 18, bottom: 26 })
      }
      .width('100%')
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.None)

      Column() {
        DragBar()
        SheetHead({ kicker: 'PRIVACY · 隐私', onClose: () => this.onClose() })
        Text('隐私')
          .fontSize(22)
          .fontWeight(FontWeight.Bolder)
          .fontColor(cTxt(this.rev))
          .width('100%')
          .margin({ top: 4, bottom: 14 })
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
    .constraintSize({ maxHeight: '86%' })
    .backgroundColor(cSheet(this.rev))
    .borderRadius({ topLeft: 32, topRight: 32 })
    .clip(true)
  }
}
