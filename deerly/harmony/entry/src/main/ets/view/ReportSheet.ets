import {WeekDay, WeekInfo, beatText, pad, weekInfo, accent, accentInk, accentA, cTxt, cTxt2, cCard, cCardDown, cSheet, cOverlay, pressScale, pressCurve} from '../common/Data';
import { AmberBtn, DragBar, SheetHead } from './Bits';

@Component
export struct ReportSheet {
  onClose: () => void = () => {};
  onSource: () => void = () => {};
  @StorageLink('rev') rev: number = 0;
  // 固定表头高度：由 onAreaChange 实测，作为滚动内容顶部占位。
  @State headH: number = 110;
  @State srcDown: boolean = false;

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
    return Math.max(10, Math.round(d.count / (max || 1) * 100));
  }

  private barPeak(d: WeekDay): boolean {
    return d.count > 0 && d.count === this.maxCount();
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
          ? { angle: 180, colors: [[accentInk(this.rev), 0], [accent(this.rev), 0.8]] }
          : { angle: 180, colors: [[cOverlay(0.50, this.rev), 0], [cOverlay(0.20, this.rev), 1]] })
      Text(d.label)
        .fontSize(10)
        .fontWeight(d.today ? FontWeight.Bold : FontWeight.Regular)
        .fontColor(d.today ? cTxt(this.rev) : cTxt2(this.rev))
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
          .fontColor(cTxt(this.rev))
        if (unit) {
          Text(unit)
            .fontSize(10)
            .fontColor(cTxt2(this.rev))
            .margin({ left: 3 })
        }
      }
      .alignItems(VerticalAlign.Bottom)

      Text(label)
        .fontSize(10.5)
        .fontColor(cTxt2(this.rev))
        .margin({ top: 2 })
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Start)
    .padding({ left: 12, right: 12, top: 11, bottom: 11 })
    .borderRadius(20)
    .backgroundColor(cCard(this.rev))
    .border({ width: 1, color: cOverlay(0.05, this.rev) })
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      Scroll() {
        Column() {
          Column().height(this.headH)
          Row({ space: 8 }) {
            ForEach(this.info().days, (d: WeekDay) => {
              this.bar(d)
            }, (d: WeekDay) => 'bar-' + d.key + '-' + d.count + (d.today ? 't' : ''))
          }
          .width('100%')
          .height(134)
          .alignItems(VerticalAlign.Bottom)
          .padding({ left: 14, right: 14, top: 12, bottom: 10 })
          .margin({ top: 10 })
          .borderRadius(24)
          .backgroundColor(cCardDown(this.rev))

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
                .fontColor(cTxt(this.rev))
            }
            .width(26)
            .height(26)
            .borderRadius(9)
            .backgroundColor(cOverlay(0.13, this.rev))

            Text(beatText())
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor(cTxt(this.rev))
              .layoutWeight(1)
          }
          .width('100%')
          .alignItems(VerticalAlign.Top)
          .padding({ left: 15, right: 15, top: 13, bottom: 13 })
          .margin({ top: 10 })
          .borderRadius(20)
          .linearGradient({ angle: 140, colors: [[accentA(0.16, this.rev), 0], [accentA(0.03, this.rev), 1]] })
          .border({ width: 1, color: cOverlay(0.07, this.rev) })

          Text('参考依据')
            .fontSize(11)
            .fontColor(cTxt2(this.rev))
            .decoration({ type: TextDecorationType.Underline, color: cTxt2(this.rev) })
            .margin({ top: 7 })
            .scale(pressScale(this.srcDown, true))
            .animation({ curve: pressCurve() })
            .onTouch((e: TouchEvent) => {
              if (e.type === TouchType.Down) {
                this.srcDown = true;
              } else if (e.type === TouchType.Up || e.type === TouchType.Cancel) {
                this.srcDown = false;
              }
            })
            .onClick(() => this.onSource())

          AmberBtn({ label: '知道了', onTap: () => this.onClose() })
            .margin({ top: 14 })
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

        SheetHead({ kicker: 'WEEKLY · ' + this.weekRange() })
        Text('本周航迹')
          .fontSize(23)
          .fontWeight(FontWeight.Bolder)
          .fontColor(cTxt(this.rev))
          .width('100%')
          .margin({ top: 4 })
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
    .constraintSize({ maxHeight: '92%' })
    .backgroundColor(cSheet(this.rev))
    .borderRadius({ topLeft: 32, topRight: 32 })
    .clip(true)
  }
}
