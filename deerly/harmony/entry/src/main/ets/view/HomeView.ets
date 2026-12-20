import { C_CARD, C_RED_INK, C_TXT2, C_TXT3, WD, currentSkin, db, greeting, pad, palette, siteStats, starsLit, weekInfo } from '../common/Data';

@Component
export struct HomeView {
  onRecord: () => void = () => {};
  onReport: () => void = () => {};
  onSites: () => void = () => {};
  onSkins: () => void = () => {};
  onPass: () => void = () => {};
  @StorageLink('rev') rev: number = 0;

  private kicker(): string {
    const r: number = this.rev;
    if (r < 0) {
      return '';
    }
    const n = new Date();
    return WD[n.getDay()] + ' · ' + (n.getMonth() + 1) + '.' + pad(n.getDate());
  }

  private greet(): string {
    const r: number = this.rev;
    if (r < 0) {
      return '';
    }
    return greeting() + '，' + (db().profile.name || '机长');
  }

  private avatar(): string {
    const r: number = this.rev;
    if (r < 0) {
      return '机';
    }
    return (db().profile.name || '机').slice(0, 1);
  }

  private lit(): number {
    const r: number = this.rev;
    return r < 0 ? 0 : starsLit();
  }

  private dust(): number {
    const r: number = this.rev;
    return r < 0 ? 0 : db().stardust;
  }

  private weekTotal(): number {
    const r: number = this.rev;
    return r < 0 ? 0 : weekInfo().total;
  }

  private skinName(): string {
    const r: number = this.rev;
    return r < 0 ? '' : currentSkin().name;
  }

  private reportSub(): string {
    const r: number = this.rev;
    if (r < 0) {
      return '';
    }
    const w = weekInfo();
    return w.total > 0 ? ('本周 ' + w.total + ' 次 · 最常 ' + w.topPeriod) : '这周还没起飞';
  }

  private siteSub(): string {
    const r: number = this.rev;
    if (r < 0) {
      return '';
    }
    const st = siteStats();
    return st.length > 0 ? ('记过 ' + st.length + ' 个网站') : '记录常去的网站';
  }

  @Builder
  statCol(v1: string, unit: string, label: string, amber: boolean) {
    Column() {
      Row() {
        Text(v1)
          .fontSize(19)
          .fontWeight(FontWeight.Bold)
          .fontColor(amber ? C_RED_INK : '#FFFFFF')
        Text(unit)
          .fontSize(11)
          .fontColor(C_TXT2)
          .margin({ left: 4, bottom: 1 })
      }
      .alignItems(VerticalAlign.Bottom)

      Text(label)
        .fontSize(10.5)
        .fontColor(C_TXT2)
        .margin({ top: 2 })
    }
    .layoutWeight(1)
  }

  @Builder
  tileArtReport() {
    Row({ space: 6 }) {
      Column().width(11).height(20).borderRadius(4).backgroundColor('rgba(255,255,255,0.92)')
      Column().width(11).height(35).borderRadius(4).backgroundColor('rgba(255,255,255,0.92)')
      Column().width(11).height(27).borderRadius(4).backgroundColor('rgba(255,255,255,0.92)')
      Column().width(11).height(58).borderRadius(4).backgroundColor('#FFFFFF')
    }
    .alignItems(VerticalAlign.Bottom)
    .justifyContent(FlexAlign.Center)
    .width(138)
    .height(138)
    .borderRadius(22)
    .linearGradient({ angle: 155, colors: [[palette().l3, 0], [palette().l2, 0.5], [palette().l1, 1]] })
    .shadow({ radius: 18, color: 'rgba(0,0,0,0.6)', offsetY: 12 })
  }

  @Builder
  tileArtSites() {
    Stack() {
      Text('WWW')
        .fontSize(30)
        .fontWeight(FontWeight.Bolder)
        .fontColor('#FFFFFF')
        .letterSpacing(1)
    }
    .width(138)
    .height(138)
    .borderRadius(22)
    .linearGradient({ angle: 155, colors: [['#2C6BFF', 0], ['#18205E', 0.62], ['#0B0E2E', 1]] })
    .shadow({ radius: 18, color: 'rgba(0,0,0,0.6)', offsetY: 12 })
  }

  @Builder
  tileArtSkin() {
    Stack() {
      Text('鹿')
        .fontSize(62)
        .fontWeight(FontWeight.Bolder)
        .fontColor('#FFFFFF')
    }
    .width(138)
    .height(138)
    .borderRadius(22)
    .linearGradient({ angle: 155, colors: palette().art })
    .shadow({ radius: 18, color: 'rgba(0,0,0,0.6)', offsetY: 12 })
  }

  @Builder
  tileArtPass() {
    Stack() {
      Text('登机牌')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor('#182A21')
        .letterSpacing(2)
    }
    .width(138)
    .height(138)
    .borderRadius(22)
    .linearGradient({ angle: 155, colors: [['#F8F2E3', 0], ['#E7DAC1', 1]] })
    .shadow({ radius: 18, color: 'rgba(0,0,0,0.6)', offsetY: 12 })
  }

  @Builder
  tile(title: string, sub: string, onTap: () => void) {
    Column() {
      Text(title)
        .fontSize(13.5)
        .fontWeight(FontWeight.Medium)
        .fontColor('#FFFFFF')
        .margin({ top: 8 })
        .maxLines(1)
      Text(sub)
        .fontSize(11.5)
        .fontColor(C_TXT2)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .margin({ top: 1 })
    }
    .width(138)
    .alignItems(HorizontalAlign.Start)
    .onClick(() => onTap())
  }

  build() {
    Scroll() {
      Column() {
        Row() {
          Column() {
            Text(this.kicker())
              .fontSize(11)
              .fontWeight(FontWeight.Bold)
              .fontColor(C_RED_INK)
              .letterSpacing(1.1)
            Text(this.greet())
              .fontSize(33)
              .fontWeight(FontWeight.Bolder)
              .fontColor('#FFFFFF')
              .margin({ top: 5 })
          }
          .alignItems(HorizontalAlign.Start)

          Blank()

          Stack() {
            Text(this.avatar())
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
          }
          .width(38)
          .height(38)
          .borderRadius(19)
          .linearGradient({ angle: 150, colors: [[palette().l4, 0], [palette().l3, 0.42], [palette().l2, 1]] })
          .margin({ bottom: 4 })
        }
        .width('100%')
        .alignItems(VerticalAlign.Bottom)
        .margin({ bottom: 16 })

        Stack({ alignContent: Alignment.TopStart }) {
          Text('鹿')
            .fontSize(168)
            .fontWeight(FontWeight.Bolder)
            .fontColor('rgba(255,255,255,0.90)')
            .position({ x: '53%', y: 18 })
            .hitTestBehavior(HitTestMode.None)

          Column() {
            Row() {
              Text('DEERLY AIR')
                .fontSize(10)
                .fontWeight(FontWeight.Medium)
                .fontColor('rgba(255,255,255,0.88)')
                .letterSpacing(2)
              Blank()
              Text(this.skinName())
                .fontSize(11.5)
                .fontWeight(FontWeight.Medium)
                .fontColor('#FFFFFF')
                .padding({ left: 11, right: 11, top: 4, bottom: 4 })
                .borderRadius(999)
                .backgroundColor('rgba(0,0,0,0.30)')
                .border({ width: 1, color: 'rgba(255,255,255,0.18)' })
            }
            .width('100%')

            Blank()

            Row() {
              Column() {
                Text('今天，鹿了吗？')
                  .fontSize(27)
                  .fontWeight(FontWeight.Bolder)
                  .fontColor('#FFFFFF')
                Text('点一下，记录这次起飞')
                  .fontSize(13)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('rgba(255,255,255,0.82)')
                  .margin({ top: 4 })
              }
              .alignItems(HorizontalAlign.Start)

              Blank()

              Stack() {
                Text('▶')
                  .fontSize(18)
                  .fontColor('#101012')
                  .margin({ left: 3 })
              }
              .width(54)
              .height(54)
              .borderRadius(27)
              .backgroundColor('rgba(255,255,255,0.94)')
            }
            .width('100%')
            .alignItems(VerticalAlign.Bottom)
          }
          .width('100%')
          .height('100%')
          .padding(18)
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
        .height(300)
        .borderRadius(28)
        .clip(true)
        .linearGradient({ angle: 160, colors: palette().hero })
        .shadow({ radius: 40, color: 'rgba(0,0,0,0.7)', offsetY: 24 })
        .onClick(() => this.onRecord())

        Row() {
          this.statCol(String(this.lit()), '/ 88', '已点亮星星', false)
          Divider().vertical(true).height(28).color('rgba(255,255,255,0.09)')
          this.statCol(String(this.dust()), '✦', '星尘', true)
          Divider().vertical(true).height(28).color('rgba(255,255,255,0.09)')
          this.statCol(String(this.weekTotal()), '', '本周起飞', false)
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)
        .padding({ top: 14, bottom: 12 })
        .margin({ top: 14 })
        .borderRadius(22)
        .backgroundColor(C_CARD)
        .border({ width: 1, color: 'rgba(255,255,255,0.05)' })

        Text('为你准备')
          .fontSize(22)
          .fontWeight(FontWeight.Bolder)
          .fontColor('#FFFFFF')
          .width('100%')
          .margin({ top: 22, bottom: 12 })

        Scroll() {
          Row({ space: 14 }) {
            Column() {
              this.tileArtReport()
              this.tile('本周航迹', this.reportSub(), () => this.onReport())
            }

            Column() {
              this.tileArtSites()
              this.tile('起飞网址', this.siteSub(), () => this.onSites())
            }

            Column() {
              this.tileArtSkin()
              this.tile('涂装', '当前：' + this.skinName(), () => this.onSkins())
            }

            Column() {
              this.tileArtPass()
              this.tile('电子登机牌', '翻出最近一张', () => this.onPass())
            }
          }
          .padding({ left: 18, right: 18, top: 2, bottom: 6 })
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        .width('100%')
        .margin({ left: -18, right: -18 })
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
