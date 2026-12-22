import { APP_VERSION, C_CARD, C_DANGER, C_SEP, C_TXT2, beep, currentSkin, db, palette, save, toast, accent, accentInk, accentA } from '../common/Data';

@Component
export struct MeView {
  onEditName: () => void = () => {};
  onEditAge: () => void = () => {};
  onEditGender: () => void = () => {};
  onChangePass: () => void = () => {};
  onExport: () => void = () => {};
  onExportFile: () => void = () => {};
  onImportFile: () => void = () => {};
  onRestoreAuto: () => void = () => {};
  onDisclaimer: () => void = () => {};
  onWipe: () => void = () => {};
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
  infoRow(title: string, sub: string, last: boolean, tap: () => void) {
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
    .border({ width: { bottom: last ? 0 : 1 }, color: C_SEP })
    .onClick(() => tap())
  }

  @Builder
  switchRow(title: string, on: boolean, last: boolean, change: (v: boolean) => void) {
    Row() {
      Text(title)
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor('#FFFFFF')
        .layoutWeight(1)

      Toggle({ type: ToggleType.Switch, isOn: on })
        .width(50)
        .height(30)
        .selectedColor(accent(this.rev))
        .onChange((isOn: boolean) => {
          change(isOn);
        })
    }
    .width('100%')
    .padding({ top: 15, bottom: 15 })
    .border({ width: { bottom: last ? 0 : 1 }, color: C_SEP })
  }

  @Builder
  meBtn(label: string, icon: Resource, danger: boolean, last: boolean, tap: () => void) {
    Row({ space: 8 }) {
      SymbolGlyph(icon)
        .fontSize(16)
        .fontColor([danger ? C_DANGER : '#FFFFFF'])
        .opacity(0.8)
      Text(label)
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor(danger ? C_DANGER : '#FFFFFF')
    }
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .padding({ top: 15, bottom: 15 })
    .border({ width: { bottom: last ? 0 : 1 }, color: C_SEP })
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
          .linearGradient({ angle: 150, colors: [[palette(this.rev).l4, 0], [palette(this.rev).l3, 0.42], [palette(this.rev).l2, 1]] })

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
        .backgroundColor(C_CARD)
        .border({ width: 1, color: 'rgba(255,255,255,0.05)' })
        .margin({ bottom: 14 })

        Column() {
          this.infoRow('昵称', this.name(), false, () => this.onEditName())
          this.infoRow('年龄', this.ageText(), false, () => this.onEditAge())
          this.infoRow('性别', this.genderText(), false, () => this.onEditGender())
          this.infoRow('解锁口令', '', false, () => this.onChangePass())
          this.infoRow('涂装', currentSkin(this.rev).name, false, () => this.onSkins())
          this.switchRow('启动计算器外壳', this.shellOn(), false, (v: boolean) => {
            db().profile.shell = v;
            save();
          })
          this.switchRow('提示音', this.soundOn(), true, (v: boolean) => {
            db().profile.sound = v;
            save();
            if (v) {
              beep('ding');
            }
          })
        }
        .width('100%')
        .padding({ left: 16, right: 16 })
        .borderRadius(22)
        .backgroundColor(C_CARD)
        .border({ width: 1, color: 'rgba(255,255,255,0.05)' })

        Column() {
          this.meBtn('导出数据（JSON）', $r('sys.symbol.square_and_arrow_down'), false, false, () => this.onExport())
          this.meBtn('导出到文件', $r('sys.symbol.square_and_arrow_down'), false, false, () => this.onExportFile())
          this.meBtn('从文件恢复', $r('sys.symbol.arrow_counterclockwise'), false, false, () => this.onImportFile())
          this.meBtn('恢复自动备份', $r('sys.symbol.arrow_counterclockwise'), false, false, () => this.onRestoreAuto())
          this.meBtn('免责声明', $r('sys.symbol.info_circle'), false, false, () => this.onDisclaimer())
          this.meBtn('清空全部航迹', $r('sys.symbol.trash_fill'), true, true, () => this.onWipe())
        }
        .width('100%')
        .padding({ left: 16, right: 16 })
        .borderRadius(22)
        .backgroundColor(C_CARD)
        .border({ width: 1, color: 'rgba(255,255,255,0.05)' })
        .margin({ top: 14 })

        Text('鹿了吗 v' + APP_VERSION)
          .fontSize(11)
          .fontColor('rgba(235,235,245,0.34)')
          .textAlign(TextAlign.Center)
          .width('100%')
          .margin({ top: 16 })
      }
      .width('100%')
      .padding({ left: 18, right: 18, top: 18, bottom: 100 })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('100%')
    .align(Alignment.Top)
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
  }
}
