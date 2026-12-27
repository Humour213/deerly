import {Achievement, achievementSymbol, achievements, accentInk, accentA, cTxt, cTxt2, cTxt3, cCard, cSheet, cOverlay} from '../common/Data';
import { DragBar, SheetHead } from './Bits';

@Component
export struct AchievementsSheet {
  onClose: () => void = () => {};
  @StorageLink('rev') @Watch('onRev') rev: number = 0;
  // 固定表头高度：由 onAreaChange 实测，作为滚动内容顶部占位。
  @State headH: number = 110;
  // 成就列表只在数据修订号变化时重算一次，避免 build 中多次调用 achievements() 反复扫描记录。
  @State items: Achievement[] = [];

  aboutToAppear(): void {
    this.items = this.rev < 0 ? [] : achievements();
  }

  onRev(): void {
    this.items = this.rev < 0 ? [] : achievements();
  }

  private list(): Achievement[] {
    return this.items;
  }

  private done(): number {
    let n = 0;
    const list = this.list();
    for (let i = 0; i < list.length; i++) {
      if (list[i].value >= list[i].target) n++;
    }
    return n;
  }

  private masked(a: Achievement): boolean {
    return a.hidden && a.value < a.target;
  }

  @Builder
  item(a: Achievement) {
    Column() {
      Stack() {
        SymbolGlyph(this.masked(a) ? $r('sys.symbol.lock_fill') : achievementSymbol(a.icon))
          .fontSize(20)
          .fontColor([a.value >= a.target ? accentInk(this.rev) : cTxt3(this.rev)])
      }
      .width(38)
      .height(38)
      .borderRadius(12)
      .backgroundColor(a.value >= a.target ? accentA(0.14, this.rev) : cOverlay(0.06, this.rev))
      .margin({ bottom: 8 })

      Text(this.masked(a) ? '？？？' : a.name)
        .fontSize(13)
        .fontWeight(FontWeight.Medium)
        .fontColor(cTxt(this.rev))
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')

      Text(this.masked(a) ? '隐藏成就 · 达成后揭晓' : a.condition)
        .fontSize(10.5)
        .fontColor(cTxt2(this.rev))
        .lineHeight(15.5)
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .margin({ top: 5 })
        .constraintSize({ minHeight: 32 })
        .width('100%')

      Text(this.masked(a) ? '???' : (a.value + ' / ' + a.target))
        .fontSize(10.5)
        .fontColor(cTxt2(this.rev))
        .margin({ top: 5 })
        .width('100%')

      Stack({ alignContent: Alignment.Start }) {
        Column()
          .width('100%')
          .height(3)
          .borderRadius(2)
          .backgroundColor(cOverlay(0.08, this.rev))
        Column()
          .width(this.masked(a) ? '0%' : ((a.value / a.target * 100).toFixed(1) + '%'))
          .height(3)
          .borderRadius(2)
          .backgroundColor(a.value >= a.target ? accentInk(this.rev) : accentA(0.55, this.rev))
      }
      .width('100%')
      .height(3)
      .margin({ top: 8 })
    }
    .width('48.5%')
    .alignItems(HorizontalAlign.Start)
    .padding(12)
    .borderRadius(18)
    .backgroundColor(a.value >= a.target ? accentA(0.10, this.rev) : cCard(this.rev))
    .border({ width: 1, color: a.value >= a.target ? accentA(0.22, this.rev) : cOverlay(0.05, this.rev) })
    .margin({ bottom: 9 })
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      Scroll() {
        Column() {
          Column().height(this.headH)
          Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
            ForEach(this.list(), (a: Achievement) => {
              this.item(a)
            }, (a: Achievement) => a.id + '-' + a.value)
          }
          .width('100%')
          .margin({ top: 12 })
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

        SheetHead({
          kicker: 'ACHIEVEMENTS · ' + this.done() + ' / ' + this.list().length,
          onClose: () => this.onClose()
        })
        Text('成就')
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
