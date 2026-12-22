import { C_CARD, C_DANGER, C_SHEET, C_TXT3, accentInk } from '../common/Data';
import { SheetHead } from './Bits';

/** 数据与备份二级菜单（对应安卓 DataSheet.kt）：导出 / 恢复 / 清空收进独立半窗。 */
@Component
export struct DataSheet {
  onClose: () => void = () => {};
  onExport: () => void = () => {};
  onExportFile: () => void = () => {};
  onImportFile: () => void = () => {};
  onRestoreAuto: () => void = () => {};
  onWipe: () => void = () => {};
  @StorageLink('rev') rev: number = 0;

  @Builder
  dragBar() {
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
  }

  @Builder
  dataRow(label: string, icon: Resource, danger: boolean, last: boolean, tap: () => void) {
    Column() {
      Row({ space: 10 }) {
        SymbolGlyph(icon)
          .fontSize(16)
          .fontColor([danger ? C_DANGER : accentInk(this.rev)])
        Text(label)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor(danger ? C_DANGER : '#FFFFFF')
          .layoutWeight(1)
        SymbolGlyph($r('sys.symbol.chevron_right'))
          .fontSize(15)
          .fontColor([C_TXT3])
      }
      .width('100%')
      .padding({ top: 15, bottom: 15 })
      .alignItems(VerticalAlign.Center)

      if (!last) {
        Column()
          .width('100%')
          .height(1)
          .backgroundColor('rgba(255,255,255,0.09)')
      }
    }
    .width('100%')
    .onClick(() => tap())
  }

  build() {
    Scroll() {
      Column() {
        this.dragBar()
        SheetHead({ kicker: 'DATA · 数据与备份', onClose: () => this.onClose() })
        Text('数据管理')
          .fontSize(22)
          .fontWeight(FontWeight.Bolder)
          .fontColor('#FFFFFF')
          .width('100%')
          .margin({ top: 4 })
        Text('记录只保存在本机。换机或误删前，可以先导出一份备份；恢复会覆盖当前全部数据。')
          .fontSize(12)
          .lineHeight(18)
          .fontColor(C_TXT3)
          .width('100%')
          .margin({ top: 4, bottom: 14 })

        Column() {
          this.dataRow('导出数据（复制 JSON）', $r('sys.symbol.square_and_arrow_down'), false, false, () => this.onExport())
          this.dataRow('导出到文件', $r('sys.symbol.square_and_arrow_down'), false, false, () => this.onExportFile())
          this.dataRow('从文件恢复', $r('sys.symbol.arrow_counterclockwise'), false, false, () => this.onImportFile())
          this.dataRow('恢复自动备份', $r('sys.symbol.arrow_counterclockwise'), false, false, () => this.onRestoreAuto())
          this.dataRow('清空全部航迹', $r('sys.symbol.trash_fill'), true, true, () => this.onWipe())
        }
        .width('100%')
        .padding({ left: 16, right: 16 })
        .borderRadius(20)
        .backgroundColor(C_CARD)
        .border({ width: 1, color: 'rgba(255,255,255,0.05)' })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .constraintSize({ maxHeight: '86%' })
    .padding({ left: 18, right: 18, top: 12, bottom: 26 })
    .backgroundColor(C_SHEET)
    .borderRadius({ topLeft: 32, topRight: 32 })
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.None)
  }
}
