import { pasteboard } from '@kit.BasicServicesKit';
import { curves } from '@kit.ArkUI';
import {addSite, displayHeightVp, editSite, normSite, saveAsync, setSiteApp, siteAppId, siteAppName, siteName, toast, vibrate, accentA, accentInk, cCard2, cTxt, cTxt3, cSheet, cInputBg, cOverlay} from '../common/Data';
import { AmberBtn, SheetHead } from './Bits';

@Component
export struct AddSiteSheet {
  @StorageLink('rev') rev: number = 0;
  @Prop editSite: string = '';
  onClose: () => void = () => {};
  onAdded: (site: string, name: string) => void = (site: string, name: string) => {};
  @State draftSite: string = '';
  @State draftName: string = '';
  @State draftApp: string = '';
  @State draftAppName: string = '';
  @State inAnim: boolean = false;
  @State editKey: string = '';
  @State siteFocus: boolean = false;
  @State nameFocus: boolean = false;
  @State appFocus: boolean = false;

  aboutToAppear(): void {
    this.editKey = this.editSite !== '' ? normSite(this.editSite) : '';
    if (this.editKey !== '') {
      this.draftSite = this.editKey;
      this.draftName = siteName(this.editKey);
      this.draftApp = siteAppId(this.editKey);
      this.draftAppName = siteAppName(this.editKey);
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

  private async submit(): Promise<void> {
    const v: string = normSite(this.draftSite);
    if (v === '') {
      toast('路线格式不对');
      return;
    }
    const nm: string = this.draftName.trim().slice(0, 16);
    const editing: boolean = this.editKey !== '';
    if (editing) {
      if (!editSite(this.editKey, v, nm)) {
        toast('这条路线已经存在');
        return;
      }
    } else {
      addSite(v, nm);
    }
    setSiteApp(v, this.draftApp, this.draftAppName);
    const ok: boolean = await saveAsync();
    if (!ok) {
      toast('保存失败，请重试');
      return;
    }
    vibrate(12);
    toast(editing ? '已保存' : (nm !== '' ? ('已添加「' + nm + '」') : '已添加'));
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
        Column() {
          SheetHead({ kicker: this.editKey !== '' ? 'EDIT ROUTE' : 'NEW DESTINATION', onClose: () => this.close() })
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 22 })

        Scroll() {
          Column() {
            Text(this.editKey !== '' ? '编辑起飞路线' : '添加起飞路线')
              .fontSize(22)
              .fontWeight(FontWeight.Bolder)
              .fontColor(cTxt(this.rev))
              .width('100%')
              .margin({ top: 4 })
            Text(this.editKey !== '' ? '修改名称或路线地址，历史记录会跟着更新。' : '保存后会自动读取网站图标，名称可以留空。')
              .fontSize(12)
              .fontColor(cTxt3(this.rev))
              .width('100%')
              .margin({ top: 4, bottom: 12 })

            TextInput({ text: this.draftName, placeholder: '名称（可选）' })
              .width('100%')
              .height(46)
              .fontSize(15)
              .fontColor(cTxt(this.rev))
              .placeholderColor(cTxt3(this.rev))
              .backgroundColor(cInputBg(this.rev))
              .borderRadius(14)
              .padding({ left: 14, right: 14 })
              .maxLength(16)
              .border({ width: 1, color: this.nameFocus ? accentA(0.65, this.rev) : cOverlay(0.0, this.rev) })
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
                .fontColor(cTxt(this.rev))
                .placeholderColor(cTxt3(this.rev))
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
                .fontColor(cTxt(this.rev))
                .height(40)
                .padding({ left: 12, right: 12 })
                .backgroundColor(cCard2(this.rev))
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
            .backgroundColor(cInputBg(this.rev))
            .border({ width: 1, color: this.siteFocus ? accentA(0.65, this.rev) : cOverlay(0.0, this.rev) })
            .alignItems(VerticalAlign.Center)

            Column() {
              Row() {
                Column() {
                  Text('跳转软件（可选）')
                    .fontSize(12)
                    .fontColor(cTxt3(this.rev))
                  Text(this.draftApp !== '' ? (this.draftAppName !== '' ? this.draftAppName : this.draftApp) : '未设置')
                    .fontSize(14)
                    .fontColor(this.draftApp !== '' ? cTxt(this.rev) : cTxt3(this.rev))
                    .margin({ top: 3 })
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                if (this.draftApp !== '') {
                  Text('清除')
                    .fontSize(12)
                    .fontColor(cTxt3(this.rev))
                    .padding({ left: 8, right: 2, top: 4, bottom: 4 })
                    .onClick(() => {
                      this.draftApp = '';
                      this.draftAppName = '';
                      vibrate(8);
                    })
                }
              }
              .width('100%')
              .margin({ bottom: 8 })
              .alignItems(VerticalAlign.Center)

              TextInput({ text: this.draftApp, placeholder: '应用包名 / 标识，如 com.example.vpn' })
                .width('100%')
                .height(44)
                .fontSize(14)
                .fontColor(cTxt(this.rev))
                .placeholderColor(cTxt3(this.rev))
                .backgroundColor('#00000000')
                .padding({ left: 12, right: 12 })
                .maxLength(120)
                .border({ width: 1, color: this.appFocus ? accentA(0.65, this.rev) : cOverlay(0.08, this.rev) })
                .borderRadius(12)
                .onFocus(() => {
                  this.appFocus = true;
                })
                .onBlur(() => {
                  this.appFocus = false;
                })
                .onChange((v: string) => {
                  this.draftApp = v;
                })

              TextInput({ text: this.draftAppName, placeholder: '显示名称（可选）' })
                .width('100%')
                .height(44)
                .fontSize(14)
                .fontColor(cTxt(this.rev))
                .placeholderColor(cTxt3(this.rev))
                .backgroundColor('#00000000')
                .padding({ left: 12, right: 12 })
                .maxLength(16)
                .border({ width: 1, color: cOverlay(0.08, this.rev) })
                .borderRadius(12)
                .margin({ top: 8 })
                .onChange((v: string) => {
                  this.draftAppName = v;
                })

              Row() {
                Text('系统选择（可选中卓易通里的 VPN）')
                  .fontSize(12)
                  .fontColor(accentInk(this.rev))
                  .padding({ left: 10, right: 10, top: 7, bottom: 7 })
                  .borderRadius(999)
                  .backgroundColor(accentA(0.14, this.rev))
                  .onClick(() => {
                    this.draftApp = 'system://picker';
                    this.draftAppName = '系统选择';
                    vibrate(8);
                  })
              }
              .margin({ top: 8 })

              Text('打开路线时会先跳转到这里设置的软件，返回后再打开网站；卓易通里的 VPN 请用「系统选择」或填写它的 scheme 链接（如 clash://）。')
                .fontSize(11)
                .fontColor(cTxt3(this.rev))
                .lineHeight(16)
                .margin({ top: 8 })
            }
            .width('100%')
            .margin({ top: 12 })
            .padding({ left: 12, right: 12, top: 10, bottom: 12 })
            .borderRadius(14)
            .backgroundColor(cInputBg(this.rev))
            .alignItems(HorizontalAlign.Start)

            AmberBtn({ label: this.editKey !== '' ? '保存' : '添加', onTap: () => this.submit() })
              .margin({ top: 16 })
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 0, bottom: 26 })
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring)
        .constraintSize({ maxHeight: Math.max(220, displayHeightVp() - 300) })
      }
      .width('100%')
      .backgroundColor(cSheet(this.rev))
      .borderRadius({ topLeft: 28, topRight: 28 })
      .translate({ y: this.inAnim ? 0 : 40 })
      .opacity(this.inAnim ? 1 : 0)
    }
    .width('100%')
    .height('100%')
  }
}
