import { C_INPUT_BG, C_SHEET, C_TXT2, C_TXT3, db, restoreSite, save, siteLabel, siteName, toast, vibrate } from '../common/Data';
import { AmberBtn, GhostBtn, SheetHead, SiteIcon } from './Bits';

@Component
export struct TrashSheet {
  onClose: () => void = () => {};
  @StorageLink('rev') rev: number = 0;
  @State sage: boolean = false;
  @State sageInput: string = '';
  @State sageFocus: boolean = false;

  private trashList(): string[] {
    const r: number = this.rev;
    if (r < 0) {
      return [];
    }
    const t: string[] = db().trash ? db().trash : [];
    return t.slice();
  }

  private restoreOne(site: string): void {
    restoreSite(site);
    save();
    vibrate(12);
    toast('已恢复 ' + siteLabel(site));
  }

  private openSage(): void {
    if (this.trashList().length === 0) {
      toast('回收站是空的');
      return;
    }
    this.sageInput = '';
    this.sage = true;
    vibrate(10);
  }

  private normalized(v: string): string {
    return v.replace(/\s+/g, '').replace(/[,，]/g, '，');
  }

  private confess(): void {
    const phrase: string = '我错了，我不该删掉网址';
    if (this.normalized(this.sageInput) !== phrase) {
      toast('还没忏悔到位，请手打：' + phrase);
      vibrate(8);
      return;
    }
    const back: string[] = this.trashList();
    for (let i = 0; i < back.length; i++) {
      restoreSite(back[i]);
    }
    save();
    vibrate(22);
    toast('已忏悔 · 网址都回来了');
    this.sage = false;
    this.sageInput = '';
    this.onClose();
  }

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
  trashView() {
    Column() {
      Text('回收站')
        .fontSize(23)
        .fontWeight(FontWeight.Bolder)
        .fontColor('#FFFFFF')
        .width('100%')
        .margin({ top: 4 })
      Text('左滑删掉的网址会先躺在这里，随时可以恢复。')
        .fontSize(12)
        .fontColor(C_TXT2)
        .width('100%')
        .margin({ top: 4, bottom: 12 })

      if (this.trashList().length === 0) {
        Column() {
          SymbolGlyph($r('sys.symbol.compass'))
            .fontSize(38)
            .fontColor([C_TXT3])
          Text('回收站是空的')
            .fontSize(15)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFFFFF')
            .margin({ top: 12 })
          Text('左滑网址可以把它暂时丢进来')
            .fontSize(12)
            .fontColor(C_TXT2)
            .margin({ top: 3 })
        }
        .width('100%')
        .padding({ top: 48, bottom: 48 })
      } else {
        Column({ space: 8 }) {
          ForEach(this.trashList(), (site: string) => {
            Row({ space: 10 }) {
              SiteIcon({ site: site, label: siteLabel(site) })
              Column() {
                Text(siteLabel(site))
                  .fontSize(14)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#FFFFFF')
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                Text(siteName(site) !== '' ? site : '已删网址')
                  .fontSize(11.5)
                  .fontColor(C_TXT2)
                  .margin({ top: 2 })
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              Text('恢复')
                .fontSize(12)
                .fontWeight(600)
                .fontColor('#FF93A4')
                .padding({ left: 13, right: 13, top: 7, bottom: 7 })
                .borderRadius(999)
                .backgroundColor('rgba(250,45,72,0.16)')
                .border({ width: 1, color: 'rgba(250,45,72,0.45)' })
                .onClick(() => this.restoreOne(site))
            }
            .width('100%')
            .padding({ left: 11, right: 11, top: 9, bottom: 9 })
            .borderRadius(16)
            .backgroundColor('rgba(255,255,255,0.06)')
            .border({ width: 1, color: 'rgba(255,255,255,0.06)' })
            .alignItems(VerticalAlign.Center)
          }, (site: string) => 'trash-' + site + '-' + this.rev)
        }
        .width('100%')
      }

      AmberBtn({ label: '清空回收站', onTap: () => this.openSage() })
        .margin({ top: 16 })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  sageView() {
    Column() {
      Text('真心忏悔，网址就还给你')
        .fontSize(22)
        .fontWeight(FontWeight.Bolder)
        .fontColor('#FFFFFF')
        .width('100%')
        .margin({ top: 4 })
      Text('你正准备清空回收站。\n它们也曾陪你度过一些时刻。请手打下面这句话，悔过之后，删掉的网址会全部回来。')
        .fontSize(13)
        .fontColor('rgba(255,255,255,0.78)')
        .lineHeight(23)
        .width('100%')
        .margin({ top: 8 })
      Text('我错了，我不该删掉网址')
        .width('100%')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF')
        .textAlign(TextAlign.Center)
        .padding({ top: 12, bottom: 12, left: 14, right: 14 })
        .borderRadius(16)
        .linearGradient({ angle: 140, colors: [['rgba(250,45,72,0.18)', 0], ['rgba(96,70,220,0.18)', 1]] })
        .border({ width: 1, color: 'rgba(255,255,255,0.10)' })
        .margin({ top: 12, bottom: 10 })
      TextInput({ text: this.sageInput, placeholder: '请手打上面的忏悔语' })
        .width('100%')
        .height(48)
        .fontSize(15)
        .fontColor('#FFFFFF')
        .placeholderColor(C_TXT3)
        .backgroundColor(C_INPUT_BG)
        .borderRadius(14)
        .padding({ left: 14, right: 14 })
        .maxLength(40)
        .border({ width: 1, color: this.sageFocus ? 'rgba(250,45,72,0.65)' : 'rgba(255,255,255,0.0)' })
        .onFocus(() => {
          this.sageFocus = true;
        })
        .onBlur(() => {
          this.sageFocus = false;
        })
        .onChange((v: string) => {
          this.sageInput = v;
        })
      AmberBtn({ label: '诚心忏悔 · 把网址还回来', onTap: () => this.confess() })
        .margin({ top: 14 })
      GhostBtn({ label: '再想想', onTap: () => {
        this.sage = false;
        this.sageInput = '';
      } })
        .margin({ top: 10 })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  build() {
    Scroll() {
      Column() {
        this.dragBar()
        SheetHead({
          kicker: this.sage ? 'ANTI-SAGE MODE · 反贤者模式' : 'TRASH · 回收站',
          onClose: () => this.onClose()
        })
        if (this.sage) {
          this.sageView()
        } else {
          this.trashView()
        }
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
