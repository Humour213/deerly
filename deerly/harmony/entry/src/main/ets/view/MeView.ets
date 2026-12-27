import {APP_VERSION, C_DANGER, REPO_URL, currentSkin, db, palette, accentInk, accentA, cOnArt, cTxt, cTxtA, cTxt2, cCard, cSep, cOverlay, pressScale, pressCurve, launchExternalApp, toast} from '../common/Data';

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
  @State down: boolean = false;

  build() {
    Column() {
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
      .padding({ left: 10, right: 10, top: 15, bottom: 15 })
      .borderRadius(14)
      // 信息行只做背景变色反馈（同日志行），不做放大缩放，避免整行文字跟着抖动。
      .backgroundColor(this.down ? cOverlay(0.08, this.rev) : cOverlay(0.0, this.rev))
      .animation({ duration: 140, curve: Curve.EaseOut })
      .onTouch((e: TouchEvent) => {
        if (e.type === TouchType.Down) {
          this.down = true;
        } else if (e.type === TouchType.Up || e.type === TouchType.Cancel) {
          this.down = false;
        }
      })
      .onClick(() => this.onTap())

      if (!this.last) {
        Row() {
          Row()
            .width('100%')
            .height(1)
            .backgroundColor(cSep(this.rev))
        }
        .width('100%')
        .padding({ left: 10, right: 10 })
      }
    }
    .width('100%')
  }
}

@Component
export struct MeView {
  onEditName: () => void = () => {};
  onEditAge: () => void = () => {};
  onEditGender: () => void = () => {};
  onPrivacy: () => void = () => {};
  onData: () => void = () => {};
  onDisclaimer: () => void = () => {};
  onSkins: () => void = () => {};
  @StorageLink('rev') rev: number = 0;
  @StorageLink('safeTop') safeTop: number = 0;
  @State downBtn: string = '';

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
    .scale(pressScale(this.downBtn === label))
    .animation({ curve: pressCurve() })
    .onTouch((e: TouchEvent) => {
      if (e.type === TouchType.Down) {
        this.downBtn = label;
      } else if (e.type === TouchType.Up || e.type === TouchType.Cancel) {
        this.downBtn = '';
      }
    })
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
          MeInfoRow({ title: '涂装', sub: currentSkin(this.rev).name, last: false, onTap: () => this.onSkins() })
          MeInfoRow({ title: '隐私', sub: '', last: true, onTap: () => this.onPrivacy() })
        }
        .width('100%')
        .padding({ left: 6, right: 6 })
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

        // 开源仓库：超链接样式，点击由系统浏览器打开（不走应用内网页层）。
        Text(REPO_URL.replace('https://', ''))
          .fontSize(12)
          .fontColor(accentInk(this.rev))
          .decoration({ type: TextDecorationType.Underline, color: accentInk(this.rev) })
          .textAlign(TextAlign.Center)
          .width('100%')
          .margin({ top: 10 })
          .onClick(() => {
            launchExternalApp(REPO_URL).then((ok: boolean) => {
              if (!ok) {
                toast('无法打开浏览器');
              }
            });
          })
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
