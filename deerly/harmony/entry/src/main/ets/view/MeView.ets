import { C_CARD, C_DANGER, C_RED, C_RED_INK, C_SEP, C_TXT2, achievements, beep, currentSkin, db, palette, save } from '../common/Data';

@Component
export struct MeView {
  onEditName: () => void = () => {};
  onEditAge: () => void = () => {};
  onChangePass: () => void = () => {};
  onExport: () => void = () => {};
  onDisclaimer: () => void = () => {};
  onWipe: () => void = () => {};
  onAchievements: () => void = () => {};
  onSkins: () => void = () => {};
  @StorageLink('rev') rev: number = 0;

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

  private shellOn(): boolean {
    const r: number = this.rev;
    return r < 0 ? true : db().profile.shell;
  }

  private soundOn(): boolean {
    const r: number = this.rev;
    return r < 0 ? true : db().profile.sound;
  }

  private achCount(): string {
    const r: number = this.rev;
    if (r < 0) return '0 / 0';
    const list = achievements();
    let n = 0;
    for (let i = 0; i < list.length; i++) {
      if (list[i].value >= list[i].target) n++;
    }
    return n + ' / ' + list.length;
  }

  @Builder
  infoRow(title: string, sub: string, right: string, tap: () => void) {
    Row() {
      Column() {
        Text(title)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
        if (sub) {
          Text(sub)
            .fontSize(12)
            .fontColor(C_TXT2)
            .margin({ top: 2 })
        }
      }
      .alignItems(HorizontalAlign.Start)

      Blank()

      SymbolGlyph($r('sys.symbol.chevron_right'))
        .fontSize(13)
        .fontColor([C_TXT2])
    }
    .width('100%')
    .padding({ top: 15, bottom: 15 })
    .border({ width: { bottom: 1 }, color: C_SEP })
    .onClick(() => tap())
  }

  @Builder
  switchRow(title: string, sub: string, on: boolean, change: (v: boolean) => void) {
    Row() {
      Column() {
        Text(title)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FFFFFF')
        if (sub) {
          Text(sub)
            .fontSize(12)
            .fontColor(C_TXT2)
            .margin({ top: 2 })
        }
      }
      .alignItems(HorizontalAlign.Start)

      Blank()

      Toggle({ type: ToggleType.Switch, isOn: on })
        .selectedColor(C_RED)
        .onChange((isOn: boolean) => {
          change(isOn);
        })
    }
    .width('100%')
    .padding({ top: 13, bottom: 13 })
    .border({ width: { bottom: 1 }, color: C_SEP })
  }

  @Builder
  meBtn(label: string, icon: Resource, danger: boolean, tap: () => void) {
    Row({ space: 10 }) {
      SymbolGlyph(icon)
        .fontSize(15)
        .fontColor([danger ? C_DANGER : '#FFFFFF'])
      Text(label)
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor(danger ? C_DANGER : '#FFFFFF')
    }
    .width('100%')
    .padding({ top: 15, bottom: 15 })
    .border({ width: { bottom: 1 }, color: C_SEP })
    .onClick(() => tap())
  }

  build() {
    Scroll() {
      Column() {
        Column() {
          Text('ME')
            .fontSize(11)
            .fontWeight(FontWeight.Bold)
            .fontColor(C_RED_INK)
            .letterSpacing(1.1)
          Text('我的')
            .fontSize(33)
            .fontWeight(FontWeight.Bolder)
            .fontColor('#FFFFFF')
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
              .fontColor('#FFFFFF')
          }
          .width(58)
          .height(58)
          .borderRadius(29)
          .linearGradient({ angle: 150, colors: [[palette().l4, 0], [palette().l3, 0.42], [palette().l2, 1]] })

          Column() {
            Text(this.name())
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
            Text('DEERLY AIR')
              .fontSize(12)
              .fontColor(C_TXT2)
              .margin({ top: 2 })
          }
          .alignItems(HorizontalAlign.Start)
          .margin({ left: 13 })
          .layoutWeight(1)

          Text('18+')
            .fontSize(10.5)
            .fontWeight(FontWeight.Bold)
            .fontColor(C_RED_INK)
            .padding({ left: 8, right: 8, top: 3, bottom: 3 })
            .borderRadius(8)
            .border({ width: 1, color: 'rgba(250,45,72,0.45)' })
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 16, bottom: 16 })
        .borderRadius(24)
        .backgroundColor(C_CARD)
        .border({ width: 1, color: 'rgba(255,255,255,0.05)' })
        .margin({ bottom: 14 })

        Row() {
          SymbolGlyph($r('sys.symbol.star_fill'))
            .fontSize(17)
            .fontColor([C_RED_INK])
          Text('成就')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFFFFF')
            .layoutWeight(1)
            .margin({ left: 10 })
          Text(this.achCount())
            .fontSize(12)
            .fontColor(C_TXT2)
        }
        .width('100%')
        .padding({ top: 15, bottom: 15 })
        .border({ width: { bottom: 1 }, color: C_SEP })
        .onClick(() => this.onAchievements())

        Column() {
          this.infoRow('昵称', this.name(), '', () => this.onEditName())
          this.infoRow('年龄', this.ageText(), '', () => this.onEditAge())
          this.infoRow('解锁口令', '', '', () => this.onChangePass())
          this.infoRow('涂装', currentSkin().name, '', () => this.onSkins())
          this.switchRow('启动计算器外壳', '', this.shellOn(), (v: boolean) => {
            db().profile.shell = v;
            save();
          })
          this.switchRow('提示音', '', this.soundOn(), (v: boolean) => {
            db().profile.sound = v;
            save();
            if (v) {
              beep('ding');
            }
          })
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 2, bottom: 2 })
        .borderRadius(24)
        .backgroundColor(C_CARD)
        .border({ width: 1, color: 'rgba(255,255,255,0.05)' })

        Column() {
          this.meBtn('导出数据（JSON）', $r('sys.symbol.square_and_arrow_down'), false, () => this.onExport())
          this.meBtn('免责声明', $r('sys.symbol.info_circle'), false, () => this.onDisclaimer())
          this.meBtn('清空全部航迹', $r('sys.symbol.trash_fill'), true, () => this.onWipe())
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 2, bottom: 2 })
        .borderRadius(24)
        .backgroundColor(C_CARD)
        .border({ width: 1, color: 'rgba(255,255,255,0.05)' })
        .margin({ top: 14 })

        Text('鹿了吗 v1.0.14')
          .fontSize(11)
          .fontColor('rgba(235,235,245,0.34)')
          .textAlign(TextAlign.Center)
          .width('100%')
          .margin({ top: 18 })
      }
      .width('100%')
      .padding({ left: 18, right: 18, top: 18, bottom: 30 })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('100%')
    .align(Alignment.Top)
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
  }
}
