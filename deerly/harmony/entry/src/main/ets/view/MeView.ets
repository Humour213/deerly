import {APP_VERSION, C_DANGER, beep, currentSkin, db, palette, save, toast, isDay, accent, accentInk, accentSoft, accentA, cOnArt, cTxt, cTxtA, cTxt2, cCard, cSep, cOverlay} from '../common/Data';

/**
 * 普通信息行。独立成子组件而不是 @Builder：@Builder 按值传参不会随状态刷新，
 * 切涂装 / 改昵称后文字会停旧值。
 */
@Component
struct MeInfoRow {
  title: string = '';
  @Prop sub: string = '';
  last: boolean = false;
  onTap: () => void = () => {};
  @StorageLink('rev') rev: number = 0;

  build() {
    Row() {
      Column() {
        Text(this.title)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor(cTxt(this.rev))
        if (this.sub) {
          Text(this.sub)
            .fontSize(12)
            .fontColor(cTxt2(this.rev))
            .margin({ top: 2 })
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      SymbolGlyph($r('sys.symbol.chevron_right'))
        .fontSize(16)
        .fontColor([accentInk(this.rev)])
    }
    .width('100%')
    .padding({ top: 15, bottom: 15 })
    .border({ width: { bottom: this.last ? 0 : 1 }, color: cSep(this.rev) })
    .onClick(() => this.onTap())
  }
}

/**
 * 开关行。Toggle 必须放在独立子组件里用 @Prop 接收状态：
 * 之前写在 @Builder 里按值传 boolean，父组件因 rev 重绘时 Toggle 被旧值改回，
 * 表现就是「点不动」。
 */
@Component
struct MeSwitchRow {
  title: string = '';
  @Prop on: boolean = false;
  last: boolean = false;
  onChange: (v: boolean) => void = () => {};
  @StorageLink('rev') rev: number = 0;

  build() {
    Row() {
      Text(this.title)
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor(cTxt(this.rev))
        .layoutWeight(1)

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
    .border({ width: { bottom: this.last ? 0 : 1 }, color: cSep(this.rev) })
  }
}

@Component
export struct MeView {
  onEditName: () => void = () => {};
  onEditAge: () => void = () => {};
  onEditGender: () => void = () => {};
  onChangePass: () => void = () => {};
  onData: () => void = () => {};
  onDisclaimer: () => void = () => {};
  onSkins: () => void = () => {};
  @StorageLink('rev') rev: number = 0;
  @StorageLink('safeTop') safeTop: number = 0;

  private name(): string {
    const r: number = this.rev;
    return r < 0 ? '机长' : (db().profile.name || '机长');
  }

  private avatar(): string {
    return this.name().slice(0, 1) || '机';
  }

  private ageText(): string {
    const r: number = this.rev;
    if (r < 0) {
      return '未填';
    }
    const a: number = db().profile.age || 0;
    return a > 0 ? (a + ' 岁') : '未填';
  }

  private genderText(): string {
    const r: number = this.rev;
    return r < 0 ? '未填' : (db().profile.gender || '未填');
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
  meBtn(label: string, icon: Resource, danger: boolean, last: boolean, tap: () => void) {
    Row({ space: 8 }) {
      SymbolGlyph(icon)
        .fontSize(16)
        .fontColor([danger ? C_DANGER : cTxt(this.rev)])
        .opacity(0.8)
      Text(label)
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor(danger ? C_DANGER : cTxt(this.rev))
    }
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .padding({ top: 15, bottom: 15 })
    .border({ width: { bottom: last ? 0 : 1 }, color: cSep(this.rev) })
    .onClick(() => tap())
  }

  build() {
    Scroll() {
      Column() {
        Column() {
          Text('ME')
            .fontSize(11)
            .fontWeight(FontWeight.Bold)
            .fontColor(accentInk(this.rev))
            .letterSpacing(1.1)
          Text('我的')
            .fontSize(33)
            .fontWeight(FontWeight.Bolder)
            .fontColor(cTxt(this.rev))
            .margin({ top: 5 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .margin({ bottom: 16 })

        Row() {
          Stack() {
            Text(this.avatar())
              .fontSize(23)
              .fontWeight(FontWeight.Bold)
              .fontColor(cOnArt(this.rev))
          }
          .width(58)
          .height(58)
          .borderRadius(29)
          .linearGradient({ angle: 150, colors: [[palette(this.rev).l4, 0], [palette(this.rev).l3, 0.42], [palette(this.rev).l2, 1]] })

          Column() {
            Text(this.name())
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor(cTxt(this.rev))
            Text('DEERLY AIR')
              .fontSize(12)
              .fontColor(cTxt2(this.rev))
              .margin({ top: 2 })
          }
          .alignItems(HorizontalAlign.Start)
          .margin({ left: 14 })
          .layoutWeight(1)

          Text('18+')
            .fontSize(10.5)
            .fontWeight(FontWeight.Bold)
            .fontColor(accentInk(this.rev))
            .padding({ left: 8, right: 8, top: 3, bottom: 3 })
            .borderRadius(8)
            .border({ width: 1, color: accentA(0.45, this.rev) })
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 16, bottom: 16 })
        .borderRadius(24)
        .backgroundColor(cCard(this.rev))
        .border({ width: 1, color: cOverlay(0.05, this.rev) })
        .margin({ bottom: 14 })

        Column() {
          MeInfoRow({ title: '昵称', sub: this.name(), last: false, onTap: () => this.onEditName() })
          MeInfoRow({ title: '年龄', sub: this.ageText(), last: false, onTap: () => this.onEditAge() })
          MeInfoRow({ title: '性别', sub: this.genderText(), last: false, onTap: () => this.onEditGender() })
          MeInfoRow({ title: '解锁口令', sub: '', last: false, onTap: () => this.onChangePass() })
          MeInfoRow({ title: '涂装', sub: currentSkin(this.rev).name, last: false, onTap: () => this.onSkins() })
          MeSwitchRow({
            title: '启动计算器外壳',
            on: this.shellOn(),
            last: false,
            onChange: (v: boolean) => {
              db().profile.shell = v;
              save();
            }
          })
          MeSwitchRow({
            title: '提示音',
            on: this.soundOn(),
            last: true,
            onChange: (v: boolean) => {
              db().profile.sound = v;
              save();
              if (v) {
                beep('ding');
              }
            }
          })
        }
        .width('100%')
        .padding({ left: 16, right: 16 })
        .borderRadius(22)
        .backgroundColor(cCard(this.rev))
        .border({ width: 1, color: cOverlay(0.05, this.rev) })

        Column() {
          this.meBtn('数据管理', $r('sys.symbol.square_and_arrow_down'), false, false, () => this.onData())
          this.meBtn('免责声明', $r('sys.symbol.info_circle'), false, true, () => this.onDisclaimer())
        }
        .width('100%')
        .padding({ left: 16, right: 16 })
        .borderRadius(22)
        .backgroundColor(cCard(this.rev))
        .border({ width: 1, color: cOverlay(0.05, this.rev) })
        .margin({ top: 14 })

        Text('鹿了吗 v' + APP_VERSION)
          .fontSize(11)
          .fontColor(cTxtA(0.34, this.rev))
          .textAlign(TextAlign.Center)
          .width('100%')
          .margin({ top: 16 })
      }
      .width('100%')
      .padding({ left: 18, right: 18, top: 18 + this.safeTop, bottom: 100 })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('100%')
    .align(Alignment.Top)
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
  }
}
