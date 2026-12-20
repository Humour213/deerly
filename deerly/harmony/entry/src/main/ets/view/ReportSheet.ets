import { C_CARD, C_SHEET, C_TXT2, C_TXT3, TOWER, WeekDay, WeekInfo, pad, weekInfo } from '../common/Data';
import { SheetHead } from './Bits';

@Component
export struct ReportSheet {
  onClose: () => void = () => {};
  @StorageLink('rev') rev: number = 0;
  @State okDown: boolean = false;

  private info(): WeekInfo {
    return weekInfo();
  }

  private weekRange(): string {
    const w: WeekInfo = this.info();
    const first = new Date(w.days[0].ts);
    const last = new Date(w.days[6].ts);
    return (first.getMonth() + 1) + '.' + pad(first.getDate()) + ' – ' + (last.getMonth() + 1) + '.' + pad(last.getDate());
  }

  private maxCount(): number {
    const w: WeekInfo = this.info();
    let max: number = 0;
    for (let i = 0; i < w.days.length; i++) {
      if (w.days[i].count > max) {
        max = w.days[i].count;
      }
    }
    return max;
  }

  private barH(d: WeekDay): number {
    const max: number = this.maxCount();
    if (d.count <= 0) {
      return 4;
    }
    return Math.max(10, Math.round(d.count / (max || 1) * 96));
  }

  private barPeak(d: WeekDay): boolean {
    return d.count > 0 && d.count === this.maxCount();
  }

  private note(): string {
    const w: WeekInfo = this.info();
    if (w.total > 0) {
      return '本周小结：飞了 ' + w.total + ' 次，最常在' + w.topPeriod + '，心情偏「' + w.topMood + '」。星尘 +' + w.dust + '。下周继续，没人查岗。';
    }
    return '本周小结：这周零起飞，跑道挺干净的。想记了随时来，不收费。';
  }

  private towerLine(): string {
    const dn = new Date();
    const doy: number = Math.floor((dn.getTime() - new Date(dn.getFullYear(), 0, 0).getTime()) / 86400000);
    return TOWER[doy % TOWER.length];
  }

  private topPeriodText(): string {
    const w: WeekInfo = this.info();
    return w.topPeriod || '—';
  }

  private topMoodText(): string {
    const w: WeekInfo = this.info();
    return w.topMood || '—';
  }

  @Builder
  bar(d: WeekDay) {
    Column() {
      Column()
        .width(18)
        .height(this.barH(d))
        .borderRadius({ topLeft: 7, topRight: 7, bottomLeft: 3, bottomRight: 3 })
        .linearGradient(this.barPeak(d)
          ? { angle: 180, colors: [['#FF7B90', 0], ['#FA2D48', 0.8]] }
          : { angle: 180, colors: [['rgba(255,255,255,0.50)', 0], ['rgba(255,255,255,0.20)', 1]] })
      Text(d.label)
        .fontSize(10)
        .fontWeight(d.today ? FontWeight.Bold : FontWeight.Regular)
        .fontColor(d.today ? '#FFFFFF' : C_TXT2)
        .margin({ top: 6 })
    }
    .layoutWeight(1)
    .justifyContent(FlexAlign.End)
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  statBox(value: string, unit: string, label: string) {
    Column() {
      Row() {
        Text(value)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
        if (unit) {
          Text(unit)
            .fontSize(10)
            .fontColor(C_TXT2)
            .margin({ left: 3 })
        }
      }
      .alignItems(VerticalAlign.Bottom)

      Text(label)
        .fontSize(10.5)
        .fontColor(C_TXT2)
        .margin({ top: 2 })
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Start)
    .padding({ left: 12, right: 12, top: 11, bottom: 11 })
    .borderRadius(20)
    .backgroundColor(C_CARD)
    .border({ width: 1, color: 'rgba(255,255,255,0.05)' })
  }

  build() {
    Scroll() {
      Column() {
        Row() {
          Column()
            .width(40)
            .height(5)
            .borderRadius(999)
            .backgroundColor('rgba(255,255,255,0.24)')
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .margin({ bottom: 12 })

        SheetHead({ kicker: 'WEEKLY · ' + this.weekRange(), onClose: () => this.onClose() })
        Text('本周航迹')
          .fontSize(23)
          .fontWeight(FontWeight.Bolder)
          .fontColor('#FFFFFF')
          .width('100%')
          .margin({ top: 4 })

        Row({ space: 8 }) {
          ForEach(this.info().days, (d: WeekDay) => {
            this.bar(d)
          }, (d: WeekDay) => 'bar-' + d.key + '-' + d.count + (d.today ? 't' : ''))
        }
        .width('100%')
        .height(134)
        .alignItems(VerticalAlign.Bottom)
        .padding({ left: 14, right: 14, top: 18, bottom: 10 })
        .margin({ top: 10 })
        .borderRadius(24)
        .backgroundColor('#242426')

        Row({ space: 9 }) {
          this.statBox(String(this.info().total), '次', '本周起飞')
          this.statBox(this.topPeriodText(), '', '最常时段')
          this.statBox(this.topMoodText(), '', '最常心情')
        }
        .width('100%')
        .alignItems(VerticalAlign.Top)
        .margin({ top: 10 })

        Row({ space: 10 }) {
          Stack() {
            Text('✦')
              .fontSize(12)
              .fontColor('#FFFFFF')
          }
          .width(26)
          .height(26)
          .borderRadius(9)
          .backgroundColor('rgba(255,255,255,0.13)')

          Text(this.note())
            .fontSize(12.5)
            .fontColor('rgba(255,255,255,0.82)')
            .lineHeight(21)
            .layoutWeight(1)
        }
        .width('100%')
        .alignItems(VerticalAlign.Top)
        .padding({ left: 15, right: 15, top: 13, bottom: 13 })
        .margin({ top: 10 })
        .borderRadius(20)
        .linearGradient({ angle: 140, colors: [['rgba(250,45,72,0.16)', 0], ['rgba(96,70,220,0.18)', 1]] })
        .border({ width: 1, color: 'rgba(255,255,255,0.07)' })

        Row({ space: 10 }) {
          Text('本周一句')
            .fontSize(9.5)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FF7B90')
            .letterSpacing(1)
            .padding({ left: 8, right: 8, top: 3, bottom: 3 })
            .borderRadius(999)
            .backgroundColor('rgba(250,45,72,0.16)')
          Text(this.towerLine())
            .fontSize(13)
            .fontColor('rgba(255,255,255,0.80)')
            .lineHeight(21)
            .layoutWeight(1)
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)
        .padding({ left: 14, right: 14, top: 11, bottom: 11 })
        .margin({ top: 10 })
        .borderRadius(20)
        .backgroundColor('rgba(255,255,255,0.06)')
        .border({ width: 1, color: 'rgba(255,255,255,0.07)' })

        Text('仅为娱乐向记录总结 · 非健康评估 · 不构成任何建议')
          .fontSize(11)
          .fontColor(C_TXT3)
          .textAlign(TextAlign.Center)
          .width('100%')
          .margin({ top: 14 })

        Text('知道了')
          .fontSize(15.5)
          .fontWeight(FontWeight.Bold)
          .fontColor('#0A1F16')
          .textAlign(TextAlign.Center)
          .width('100%')
          .height(54)
          .borderRadius(16)
          .backgroundColor('#3FC98C')
          .shadow({ radius: 18, color: 'rgba(63,201,140,0.35)', offsetY: 10 })
          .margin({ top: 12 })
          .scale({ x: this.okDown ? 0.965 : 1, y: this.okDown ? 0.965 : 1 })
          .brightness(this.okDown ? 1.08 : 1)
          .animation({ duration: 160, curve: Curve.EaseOut })
          .onTouch((e: TouchEvent) => {
            if (e.type === TouchType.Down) {
              this.okDown = true;
            } else if (e.type === TouchType.Up || e.type === TouchType.Cancel) {
              this.okDown = false;
            }
          })
          .onClick(() => this.onClose())
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .constraintSize({ maxHeight: '92%' })
    .padding({ left: 18, right: 18, top: 12, bottom: 26 })
    .backgroundColor(C_SHEET)
    .borderRadius({ topLeft: 32, topRight: 32 })
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.None)
  }
}
