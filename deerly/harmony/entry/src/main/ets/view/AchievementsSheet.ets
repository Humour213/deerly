import { Achievement, C_CARD, C_RED_INK, C_SHEET, C_TXT2, C_TXT3, achievementSymbol, achievements } from '../common/Data';
import { AmberBtn, SheetHead } from './Bits';

@Component
export struct AchievementsSheet {
  onClose: () => void = () => {};
  @StorageLink('rev') rev: number = 0;

  private list(): Achievement[] {
    const r: number = this.rev;
    return r < 0 ? [] : achievements();
  }

  private done(): number {
    let n = 0;
    const list = this.list();
    for (let i = 0; i < list.length; i++) {
      if (list[i].value >= list[i].target) n++;
    }
    return n;
  }

  @Builder
  item(a: Achievement) {
    Column() {
      Stack() {
        SymbolGlyph(achievementSymbol(a.icon))
          .fontSize(20)
          .fontColor([a.value >= a.target ? C_RED_INK : C_TXT3])
      }
      .width(38)
      .height(38)
      .borderRadius(12)
      .backgroundColor(a.value >= a.target ? 'rgba(250,45,72,0.14)' : 'rgba(255,255,255,0.06)')
      .margin({ bottom: 8 })

      Text(a.name)
        .fontSize(13)
        .fontWeight(FontWeight.Medium)
        .fontColor('#FFFFFF')
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')

      Text(a.condition)
        .fontSize(10.5)
        .fontColor(C_TXT2)
        .lineHeight(15.5)
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .margin({ top: 5 })
        .constraintSize({ minHeight: 32 })
        .width('100%')

      Text(a.value + ' / ' + a.target)
        .fontSize(10.5)
        .fontColor(C_TXT2)
        .margin({ top: 5 })
        .width('100%')

      Stack({ alignContent: Alignment.Start }) {
        Column()
          .width('100%')
          .height(3)
          .borderRadius(2)
          .backgroundColor('rgba(255,255,255,0.08)')
        Column()
          .width((a.value / a.target * 100).toFixed(1) + '%')
          .height(3)
          .borderRadius(2)
          .backgroundColor(a.value >= a.target ? C_RED_INK : 'rgba(250,45,72,0.55)')
      }
      .width('100%')
      .height(3)
      .margin({ top: 8 })
    }
    .width('48.5%')
    .alignItems(HorizontalAlign.Start)
    .padding(12)
    .borderRadius(18)
    .backgroundColor(a.value >= a.target ? 'rgba(250,45,72,0.10)' : C_CARD)
    .border({ width: 1, color: a.value >= a.target ? 'rgba(250,45,72,0.22)' : 'rgba(255,255,255,0.05)' })
    .margin({ bottom: 9 })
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

        SheetHead({ kicker: 'ACHIEVEMENTS · ' + this.done() + ' / ' + this.list().length, onClose: () => this.onClose() })
        Text('成就')
          .fontSize(23)
          .fontWeight(FontWeight.Bolder)
          .fontColor('#FFFFFF')
          .width('100%')
          .margin({ top: 4 })

        Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
          ForEach(this.list(), (a: Achievement) => {
            this.item(a)
          }, (a: Achievement) => a.id + '-' + a.value)
        }
        .width('100%')
        .margin({ top: 12 })

        AmberBtn({ label: '完成', onTap: () => this.onClose() })
          .margin({ top: 5 })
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
