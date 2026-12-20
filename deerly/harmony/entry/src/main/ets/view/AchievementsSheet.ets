import { Achievement, C_CARD, C_RED_INK, C_SHEET, C_TXT2, C_TXT3, achievementSymbol, achievements } from '../common/Data';
import { SheetHead } from './Bits';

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
    Row({ space: 12 }) {
      Stack() {
        SymbolGlyph(achievementSymbol(a.icon))
          .fontSize(21)
          .fontColor([a.value >= a.target ? C_RED_INK : C_TXT3])
      }
      .width(44)
      .height(44)
      .borderRadius(14)
      .backgroundColor(a.value >= a.target ? 'rgba(250,45,72,0.14)' : 'rgba(255,255,255,0.06)')

      Column() {
        Row() {
          Text(a.name)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFFFFF')
            .layoutWeight(1)
          Text(a.value + ' / ' + a.target)
            .fontSize(11.5)
            .fontColor(a.value >= a.target ? C_RED_INK : C_TXT2)
        }
        .width('100%')

        Text(a.condition)
          .fontSize(11)
          .fontColor(C_TXT2)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .margin({ top: 4 })

        Stack() {
          Column()
            .width('100%')
            .height(4)
            .borderRadius(2)
            .backgroundColor('rgba(255,255,255,0.08)')
          Column()
            .width((a.value / a.target * 100).toFixed(1) + '%')
            .height(4)
            .borderRadius(2)
            .backgroundColor(a.value >= a.target ? C_RED_INK : 'rgba(250,45,72,0.52)')
        }
        .width('100%')
        .margin({ top: 8 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
    .padding(12)
    .borderRadius(18)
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

        SheetHead({ kicker: 'ACHIEVEMENTS · ' + this.done() + ' / ' + this.list().length, onClose: () => this.onClose() })
        Text('成就')
          .fontSize(23)
          .fontWeight(FontWeight.Bolder)
          .fontColor('#FFFFFF')
          .width('100%')
          .margin({ top: 4, bottom: 14 })

        Column({ space: 8 }) {
          ForEach(this.list(), (a: Achievement) => {
            this.item(a)
          }, (a: Achievement) => a.id + '-' + a.value)
        }
        .width('100%')

        Text('完成')
          .fontSize(15.5)
          .fontWeight(FontWeight.Bold)
          .fontColor('#0A1F16')
          .textAlign(TextAlign.Center)
          .width('100%')
          .height(54)
          .borderRadius(16)
          .backgroundColor('#3FC98C')
          .margin({ top: 16 })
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
