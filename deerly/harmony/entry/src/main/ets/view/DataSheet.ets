import {C_DANGER, accentInk, cTxt, cTxt3, cCard, cSheet, cOverlay, pressScale, pressCurve} from '../common/Data';
import { DragBar, SheetHead } from './Bits';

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
  // 固定表头高度：由 onAreaChange 实测，作为滚动内容顶部占位。
  @State headH: number = 110;
  @State downTag: string = '';

  @Builder
  dragBar() {
    DragBar()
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
          .fontColor(danger ? C_DANGER : cTxt(this.rev))
          .layoutWeight(1)
        SymbolGlyph($r('sys.symbol.chevron_right'))
          .fontSize(15)
          .fontColor([cTxt3(this.rev)])
      }
      .width('100%')
      .padding({ top: 15, bottom: 15 })
      .alignItems(VerticalAlign.Center)

      if (!last) {
        Column()
          .width('100%')
          .height(1)
          .backgroundColor(cOverlay(0.09, this.rev))
      }
    }
    .width('100%')
    .scale(pressScale(this.downTag === label))
    .animation({ curve: pressCurve() })
    .onTouch((e: TouchEvent) => {
      if (e.type === TouchType.Down) {
        this.downTag = label;
      } else if (e.type === TouchType.Up || e.type === TouchType.Cancel) {
        this.downTag = '';
      }
    })
    .onClick(() => tap())
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      Scroll() {
        Column() {
          Column().height(this.headH)
          Text('记录只保存在本机。换机或误删前，可以先导出一份备份；恢复会覆盖当前全部数据。')
            .fontSize(12)
            .lineHeight(18)
            .fontColor(cTxt3(this.rev))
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
          .backgroundColor(cCard(this.rev))
          .border({ width: 1, color: cOverlay(0.05, this.rev) })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding({ left: 18, right: 18, bottom: 26 })
      }
      .width('100%')
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.None)

      Column() {
        this.dragBar()
        SheetHead({ kicker: 'DATA · 数据与备份', onClose: () => this.onClose() })
        Text('数据管理')
          .fontSize(22)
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
    .constraintSize({ maxHeight: '86%' })
    .backgroundColor(cSheet(this.rev))
    .borderRadius({ topLeft: 32, topRight: 32 })
    .clip(true)
  }
}
