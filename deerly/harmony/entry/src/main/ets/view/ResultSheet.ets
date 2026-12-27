import { common } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { fileIo as fs, fileUri } from '@kit.CoreFileKit';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { image } from '@kit.ImageKit';
import {Entry, MOODS, WD, frequencyText, beep, db, findEntryIndex, flightNum, fmtDur, fmtHM, fmtWhen, haptic, toast, vibrate, cCard2, cGold, cShadow, cTxt, cTxt2, cTxt3, cSheet, cOverlay, pressScale, pressCurve} from '../common/Data';
import { AmberBtn, DragBar, GhostBtn, SheetHead } from './Bits';

@Component
export struct ResultSheet {
  @StorageLink('rev') rev: number = 0;
  // 固定表头高度：由 onAreaChange 实测，作为滚动内容顶部占位。
  @State headH: number = 110;
  @State downTag: string = '';
  entryId: string = '';
  mode: string = 'new';
  lit: boolean = false;
  dust: number = 0;
  onClose: () => void = () => {};
  onSource: () => void = () => {};
  @State dest: string = '';
  @State gate: string = '';
  @State seat: string = '';
  @State tsVal: number = 0;
  @State titleText: string = '';
  @State starText: string = '';
  @State dustText: string = '';
  @State beatLine: string = '';
  @State nameText: string = '';
  @State genderText: string = '';
  @State ageText: string = '';
  @State moodText: string = '';
  @State durText: string = '';
  @State noteText: string = '';
  @State siteText: string = '';
  @State urlText: string = '';
  @State tagText: string = '';
  @State imgPath: string = '';
  @State hasImg: boolean = false;
  @State bars: number[] = [];
  @State saving: boolean = false;
  private idx: number = -1;
  private num: number = 1;

  aboutToAppear(): void {
    const i: number = findEntryIndex(this.entryId);
    this.idx = i;
    if (i < 0) {
      return;
    }
    const e: Entry = db().entries[i];
    this.num = flightNum(i);
    this.dest = e.dest;
    this.gate = e.gate;
    this.seat = e.seat;
    this.tsVal = e.ts;
    this.imgPath = e.img || '';
    this.hasImg = this.imgPath !== '';
    this.bars = this.makeBars(e);
    this.beatLine = frequencyText();
    const p = db().profile;
    this.nameText = p.name || '机长';
    this.genderText = p.gender || '未填';
    this.ageText = p.age > 0 ? (p.age + ' 岁') : '未填';
    this.moodText = MOODS[e.mood] || '—';
    this.durText = fmtDur(e.dur) || '—';
    this.noteText = e.note || '';
    this.siteText = e.site || '—';
    this.urlText = e.url || '';
    this.tagText = e.tags.length > 0 ? e.tags.join(' · ') : '—';
    if (this.mode === 'review') {
      this.titleText = '登机牌';
      this.starText = 'DEER-' + this.num + ' · ' + fmtWhen(e.ts) + ' ' + WD[new Date(e.ts).getDay()];
      this.dustText = '';
    } else {
      this.titleText = '登机牌已生成';
      this.starText = this.lit ? '✓ 今日首飞' : '✓ 已记录';
      this.dustText = this.dust > 0 ? ('✦ +' + this.dust) : '';
      beep(this.lit ? 'star' : 'ding');
      haptic(this.lit ? 'success' : 'select');
    }
  }

  private makeBars(e: Entry): number[] {
    let seed: number = 0;
    const str: string = e.id + e.dest + this.num;
    for (let i = 0; i < str.length; i++) {
      seed = (seed * 31 + str.charCodeAt(i)) >>> 0;
    }
    const out: number[] = [];
    while (out.length < 28) {
      seed = (seed * 1103515245 + 12345) >>> 0;
      out.push(2 + (seed % 4));
    }
    return out;
  }

  private entry(): Entry | null {
    if (this.idx < 0 || this.idx >= db().entries.length) {
      return null;
    }
    return db().entries[this.idx];
  }

  private async savePass(): Promise<void> {
    if (this.saving) {
      return;
    }
    this.saving = true;
    let tmpPath: string = '';
    try {
      const pm: image.PixelMap = await this.getUIContext().getComponentSnapshot().get('passCard');
      const packer: image.ImagePacker = image.createImagePacker();
      const buf: ArrayBuffer = await packer.packing(pm, { format: 'image/png', quality: 100 });
      packer.release();
      const bytes: Uint8Array = new Uint8Array(buf);
      if (bytes.length === 0) {
        toast('保存失败');
        return;
      }
      const host = this.getUIContext().getHostContext();
      if (!host) {
        return;
      }
      const ctxAbility = host as common.UIAbilityContext;
      const stamp: number = Date.now();
      const dir: string = ctxAbility.cacheDir + '/pass';
      if (!fs.accessSync(dir)) {
        fs.mkdirSync(dir, true);
      }
      tmpPath = dir + '/deerly-' + stamp + '.png';
      const out: fs.File = fs.openSync(tmpPath, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE | fs.OpenMode.TRUNC);
      try {
        fs.writeSync(out.fd, buf);
      } finally {
        fs.closeSync(out);
      }
      const photo: photoAccessHelper.PhotoAccessHelper = photoAccessHelper.getPhotoAccessHelper(ctxAbility);
      const config: photoAccessHelper.PhotoCreationConfig = {
        title: 'deerly-' + stamp,
        fileNameExtension: 'png',
        photoType: photoAccessHelper.PhotoType.IMAGE
      };
      const uris: Array<string> = await photo.showAssetsCreationDialog([fileUri.getUriFromPath(tmpPath)], [config]);
      if (!uris || uris.length === 0) {
        toast('已取消保存');
        return;
      }
      const dest: fs.File = fs.openSync(uris[0], fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE);
      try {
        fs.writeSync(dest.fd, buf);
      } finally {
        fs.closeSync(dest);
      }
      toast('已保存到相册');
    } catch (err) {
      const e = err as BusinessError;
      toast('保存失败：' + (e && e.message ? e.message : '未知错误'));
    } finally {
      this.saving = false;
      if (tmpPath !== '') {
        try {
          fs.unlinkSync(tmpPath);
        } catch (err) {
        }
      }
    }
  }

  @Builder
  metaCol(label: string, value: string) {
    Column() {
      Text(label)
        .fontSize(6.5)
        .fontWeight(FontWeight.Medium)
        .fontColor('#6C7B6A')
        .letterSpacing(0.2)
      Text(value)
        .fontSize(12.5)
        .fontWeight(FontWeight.Bolder)
        .fontColor('#1A2A21')
        .margin({ top: 3 })
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  passCard() {
    Stack() {
      Column() {
        Row() {
          Text('DEERLY AIR')
            .fontSize(12)
            .fontWeight(FontWeight.Bolder)
            .fontColor('#1A2A21')
            .letterSpacing(0.5)
          Blank()
          Text('ECONOMY · 经济舱')
            .fontSize(7.5)
            .fontWeight(FontWeight.Medium)
            .fontColor('#6C7B6A')
            .padding({ left: 9, right: 9, top: 4, bottom: 4 })
            .borderRadius(999)
            .border({ width: 1, color: 'rgba(26,42,33,0.5)' })
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)

        Row() {
          Column() {
            Text('FROM · 起点')
              .fontSize(6.5)
              .fontWeight(FontWeight.Medium)
              .fontColor('#6C7B6A')
            Text('此刻')
              .fontSize(28)
              .fontWeight(FontWeight.Bolder)
              .fontColor('#1A2A21')
              .margin({ top: 2 })
          }
          .alignItems(HorizontalAlign.Start)

          Text('→')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#B5522A')
            .margin({ left: 8, right: 8, bottom: 4 })

          Column() {
            Text('TO · 目的地')
              .fontSize(6.5)
              .fontWeight(FontWeight.Medium)
              .fontColor('#6C7B6A')
            Text(this.dest)
              .fontSize(28)
              .fontWeight(FontWeight.Bolder)
              .fontColor('#B5522A')
              .margin({ top: 2 })
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.End)
        }
        .width('100%')
        .alignItems(VerticalAlign.Bottom)
        .margin({ top: 12 })

        Row()
          .width('100%')
          .height(1)
          .margin({ top: 12 })
          .border({ width: { top: 1.5 }, color: 'rgba(26,42,33,0.4)', style: { top: BorderStyle.Dashed } })

        Row({ space: 10 }) {
          this.metaCol('航班 FLIGHT', 'DEER-' + this.num)
          this.metaCol('登机 BOARDING', fmtHM(this.tsVal))
        }
        .width('100%')
        .alignItems(VerticalAlign.Top)
        .margin({ top: 10 })

        Row({ space: 10 }) {
          this.metaCol('登机口 GATE', this.gate)
          this.metaCol('座位 SEAT', this.seat)
        }
        .width('100%')
        .alignItems(VerticalAlign.Top)
        .margin({ top: 8 })

        if (this.hasImg) {
          Image('file://' + this.imgPath)
            .width('100%')
            .height(84)
            .borderRadius(10)
            .objectFit(ImageFit.Cover)
            .backgroundColor('#EDE4D0')
            .margin({ top: 10 })
        }

        Row() {
          Row({ space: 1.5 }) {
            ForEach(this.bars, (w: number, i: number) => {
              Column()
                .width(w)
                .height(22)
                .backgroundColor('#1A2A21')
            }, (w: number, i: number) => 'bar-' + i + '-' + w)
          }
          .width('46%')
          .height(22)
          .clip(true)
          .alignItems(VerticalAlign.Center)

          Blank()

          Column() {
            Text('登机牌 NO.')
              .fontSize(6.5)
              .fontWeight(FontWeight.Medium)
              .fontColor('#6C7B6A')
            Text(String(this.num))
              .fontSize(14)
              .fontWeight(FontWeight.Bolder)
              .fontColor('#1A2A21')
              .margin({ top: 1 })
          }
          .alignItems(HorizontalAlign.End)
        }
        .width('100%')
        .alignItems(VerticalAlign.Bottom)
        .margin({ top: 10 })

      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 14, bottom: 12 })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .borderRadius(18)
    .backgroundColor('#F7F1E1')
    .clip(true)
    .id('passCard')
  }

  @Builder
  detailCol(label: string, value: string) {
    Column() {
      Text(label)
        .fontSize(10)
        .fontColor(cTxt3(this.rev))
        .letterSpacing(0.4)
      Text(value)
        .fontSize(12)
        .fontWeight(FontWeight.Medium)
        .fontColor(cTxt(this.rev))
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  passDetail() {
    Row({ space: 12 }) {
      if (this.hasImg) {
        Image('file://' + this.imgPath)
          .width(74)
          .height(74)
          .borderRadius(14)
          .objectFit(ImageFit.Cover)
          .backgroundColor(cCard2(this.rev))
      }
      Column({ space: 6 }) {
        Row({ space: 10 }) {
          this.detailCol('机长', this.nameText)
          this.detailCol('性别', this.genderText)
          this.detailCol('年龄', this.ageText)
          this.detailCol('心情', this.moodText)
        }
        .width('100%')
        Row({ space: 10 }) {
          this.detailCol('目的地', this.dest)
          this.detailCol('时长', this.durText)
          this.detailCol('路线', this.siteText)
          this.detailCol('标签', this.tagText)
        }
        .width('100%')
        if (this.urlText) {
          Column() {
            Text('网址')
              .fontSize(10)
              .fontColor(cTxt3(this.rev))
              .letterSpacing(0.4)
            Text(this.urlText)
              .fontSize(11)
              .fontWeight(FontWeight.Medium)
              .fontColor(cTxt(this.rev))
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .margin({ top: 1 })
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding({ top: 6 })
        }
        if (this.noteText) {
          Column() {
            Text('心得')
              .fontSize(10)
              .fontColor(cTxt3(this.rev))
              .letterSpacing(0.4)
            Text(this.noteText)
              .fontSize(12)
              .fontWeight(FontWeight.Medium)
              .fontColor(cTxt(this.rev))
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
          .padding({ top: 6 })
          .border({ width: { top: 1 }, color: cOverlay(0.09, this.rev) })
        }
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .alignItems(VerticalAlign.Top)
    .padding(12)
    .margin({ top: 12 })
    .borderRadius(18)
    .backgroundColor(cOverlay(0.055, this.rev))
    .border({ width: 1, color: cOverlay(0.07, this.rev) })
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      Scroll() {
        Column() {
          Column().height(this.headH)
          Column() {
            this.passCard()
          }
          .width('100%')
          .shadow({ radius: 24, color: cShadow(0.55, this.rev), offsetY: 16 })

          this.passDetail()

          Row() {
            Text(this.starText)
              .fontSize(12)
              .fontColor(cTxt2(this.rev))
            Blank()
            if (this.dustText) {
              Text(this.dustText)
                .fontSize(12.5)
                .fontWeight(FontWeight.Bold)
                .fontColor(cGold(this.rev))
            }
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)
          .margin({ top: 12 })

          Row({ space: 6 }) {
            SymbolGlyph($r('sys.symbol.star_fill'))
              .fontSize(13)
              .fontColor([cGold(this.rev)])
            Text(this.beatLine)
              .fontSize(12.5)
              .fontWeight(FontWeight.Bold)
              .fontColor(cGold(this.rev))
          }
          .width('100%')
          .justifyContent(FlexAlign.Center)
          .alignItems(VerticalAlign.Center)
          .padding({ top: 10, bottom: 10 })
          .margin({ top: 10 })
          .borderRadius(16)
          .backgroundColor('rgba(255,210,122,0.10)')
          .border({ width: 1, color: 'rgba(255,210,122,0.22)' })
          .scale(pressScale(this.downTag === 'beat'))
          .animation({ curve: pressCurve() })
          .onTouch((e: TouchEvent) => {
            if (e.type === TouchType.Down) {
              this.downTag = 'beat';
            } else if (e.type === TouchType.Up || e.type === TouchType.Cancel) {
              this.downTag = '';
            }
          })
          .onClick(() => this.onSource())

          Text('参考依据')
            .fontSize(11)
            .fontColor(cTxt2(this.rev))
            .decoration({ type: TextDecorationType.Underline, color: cTxt2(this.rev) })
            .margin({ top: 7 })
            .scale(pressScale(this.downTag === 'link', true))
            .animation({ curve: pressCurve() })
            .onTouch((e: TouchEvent) => {
              if (e.type === TouchType.Down) {
                this.downTag = 'link';
              } else if (e.type === TouchType.Up || e.type === TouchType.Cancel) {
                this.downTag = '';
              }
            })
            .onClick(() => this.onSource())

          Row({ space: 10 }) {
            Column() {
              AmberBtn({ label: '保存登机牌', onTap: () => {
                haptic('success');
                this.savePass();
              } })
            }
            .layoutWeight(1)

            Column() {
              GhostBtn({ label: '完成', onTap: () => this.onClose() })
            }
            .layoutWeight(1)
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)
          .margin({ top: 16 })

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

        SheetHead({ kicker: 'BOARDING PASS' })
        Text(this.titleText)
          .fontSize(23)
          .fontWeight(FontWeight.Bolder)
          .fontColor(cTxt(this.rev))
          .width('100%')
          .margin({ top: 4, bottom: 12 })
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
