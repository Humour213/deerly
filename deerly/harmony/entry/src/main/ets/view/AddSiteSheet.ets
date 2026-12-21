import { pasteboard } from '@kit.BasicServicesKit';
import { curves } from '@kit.ArkUI';
import { C_INPUT_BG, C_SHEET, C_TXT3, addSite, editSite, normSite, save, siteName, toast, vibrate, accentA } from '../common/Data';
import { AmberBtn, SheetHead } from './Bits';

@Component
export struct AddSiteSheet {
  @StorageLink('rev') rev: number = 0;
  @Prop editSite: string = '';
  onClose: () => void = () => {};
  onAdded: (site: string, name: string) => void = (site: string, name: string) => {};
  @State draftSite: string = '';
  @State draftName: string = '';
  @State inAnim: boolean = false;
  @State editKey: string = '';
  @State siteFocus: boolean = false;
  @State nameFocus: boolean = false;

  aboutToAppear(): void {
    this.editKey = this.editSite !== '' ? normSite(this.editSite) : '';
    if (this.editKey !== '') {
      this.draftSite = this.editKey;
      this.draftName = siteName(this.editKey);
    }
    setTimeout(() => {
      this.getUIContext().animateTo({ duration: 260, curve: curves.cubicBezierCurve(0.22, 0.9, 0.28, 1) }, () => {
        this.inAnim = true;
      });
    }, 16);
  }

  private close(): void {
    this.getUIContext().animateTo({ duration: 180, curve: Curve.EaseIn, onFinish: () => {
      this.onClose();
    } }, () => {
      this.inAnim = false;
    });
  }

  private paste(): void {
    try {
      const data: pasteboard.PasteData = pasteboard.getSystemPasteboard().getDataSync();
      const value: string = (data.getPrimaryText() || '').trim();
      if (value === '') {
        toast('剪贴板是空的');
        return;
      }
      this.draftSite = value.slice(0, 60);
      vibrate(10);
    } catch (err) {
      toast('请长按输入框粘贴');
    }
  }

  private submit(): void {
    const v: string = normSite(this.draftSite);
    if (v === '') {
      toast('路线格式不对');
      return;
    }
    const nm: string = this.draftName.trim().slice(0, 16);
    if (this.editKey !== '') {
      if (!editSite(this.editKey, v, nm)) {
        toast('这条路线已经存在');
        return;
      }
      save();
      vibrate(12);
      toast('已保存');
      this.onAdded(v, nm);
      this.close();
      return;
    }
    addSite(v, nm);
    save();
    vibrate(12);
    toast(nm !== '' ? ('已添加「' + nm + '」') : '已添加');
    this.onAdded(v, nm);
    this.close();
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.55)')
        .opacity(this.inAnim ? 1 : 0)
        .onClick(() => this.close())

      Column() {
        SheetHead({ kicker: this.editKey !== '' ? 'EDIT ROUTE' : 'NEW DESTINATION', onClose: () => this.close() })
        Text(this.editKey !== '' ? '编辑起飞路线' : '添加起飞路线')
          .fontSize(22)
          .fontWeight(FontWeight.Bolder)
          .fontColor('#FFFFFF')
          .width('100%')
          .margin({ top: 4 })
        Text(this.editKey !== '' ? '修改名称或路线地址，历史记录会跟着更新。' : '保存后会自动读取网站图标，名称可以留空。')
          .fontSize(12)
          .fontColor(C_TXT3)
          .width('100%')
          .margin({ top: 4, bottom: 12 })

        TextInput({ text: this.draftName, placeholder: '名称（可选）' })
          .width('100%')
          .height(46)
          .fontSize(15)
          .fontColor('#FFFFFF')
          .placeholderColor(C_TXT3)
          .backgroundColor(C_INPUT_BG)
          .borderRadius(14)
          .padding({ left: 14, right: 14 })
          .maxLength(16)
          .border({ width: 1, color: this.nameFocus ? accentA(0.65, this.rev) : 'rgba(255,255,255,0.0)' })
          .onFocus(() => {
            this.nameFocus = true;
          })
          .onBlur(() => {
            this.nameFocus = false;
          })
          .onChange((v: string) => {
            this.draftName = v;
          })

        Row() {
          TextInput({ text: this.draftSite, placeholder: 'example.com' })
            .layoutWeight(1)
            .height(46)
            .fontSize(15)
            .fontColor('#FFFFFF')
            .placeholderColor(C_TXT3)
            .backgroundColor('#00000000')
            .padding({ left: 14, right: 6 })
            .maxLength(60)
            .border({ width: 0 })
            .onFocus(() => {
              this.siteFocus = true;
            })
            .onBlur(() => {
              this.siteFocus = false;
            })
            .onChange((v: string) => {
              this.draftSite = v;
            })
          PasteButton({ icon: PasteIconStyle.LINES, text: PasteDescription.PASTE, buttonType: ButtonType.Capsule })
            .fontSize(14)
            .fontColor('#FFFFFF')
            .height(40)
            .padding({ left: 12, right: 12 })
            .backgroundColor('#2C2C30')
            .onClick((event: ClickEvent, result: PasteButtonOnClickResult) => {
              if (result === PasteButtonOnClickResult.SUCCESS) {
                this.paste();
              } else {
                toast('请长按输入框粘贴');
              }
            })
        }
        .width('100%')
        .height(46)
        .margin({ top: 10 })
        .padding({ left: 4, right: 4 })
        .borderRadius(14)
        .backgroundColor(C_INPUT_BG)
        .border({ width: 1, color: this.siteFocus ? accentA(0.65, this.rev) : 'rgba(255,255,255,0.0)' })
        .alignItems(VerticalAlign.Center)

        AmberBtn({ label: this.editKey !== '' ? '保存' : '添加', onTap: () => this.submit() })
          .margin({ top: 16 })
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 22, bottom: 30 })
      .backgroundColor(C_SHEET)
      .borderRadius({ topLeft: 28, topRight: 28 })
      .translate({ y: this.inAnim ? 0 : 40 })
      .opacity(this.inAnim ? 1 : 0)
    }
    .width('100%')
    .height('100%')
  }
}
