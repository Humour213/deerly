import { common } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { util } from '@kit.ArkTS';
import { fileIo as fs, fileUri } from '@kit.CoreFileKit';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import {
  C_SHEET, C_TXT2, C_TXT3, CARE, DEST, Entry, GATES, WD,
  beep, db, findEntryIndex, flightNum, fmtHM, fmtWhen, pick, save, starsLit, toast, vibrate
} from '../common/Data';
import { AmberBtn, Chip, GhostBtn, SheetHead } from './Bits';

@Component
export struct ResultSheet {
  entryId: string = '';
  mode: string = 'new';
  lit: boolean = false;
  dust: number = 0;
  onClose: () => void = () => {};
  @State hideTime: boolean = false;
  @State dest: string = '';
  @State titleText: string = '';
  @State starText: string = '';
  @State dustText: string = '';
  @State careText: string = '';
  @State saving: boolean = false;
  private idx: number = -1;
  private num: number = 1;
  private cctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(new RenderingContextSettings(true));
  private ctxReady: boolean = false;

  aboutToAppear(): void {
    const i: number = findEntryIndex(this.entryId);
    this.idx = i;
    if (i < 0) {
      return;
    }
    const e: Entry = db().entries[i];
    this.num = flightNum(i);
    this.hideTime = e.hideTime;
    this.dest = e.dest;
    this.careText = e.care ? e.care : pick(CARE);
    if (this.mode === 'review') {
      this.titleText = '电子登机牌';
      this.starText = '航班 DEER-' + this.num + ' · ' + fmtWhen(e.ts) + ' ' + WD[new Date(e.ts).getDay()];
      this.dustText = '';
    } else {
      this.titleText = '登机牌打印好了，收好';
      this.starText = this.lit ? ('已点亮第 ' + starsLit() + ' 颗星') : '今天已点亮过星 · 记录不限次';
      this.dustText = '+ ' + this.dust + ' 星尘';
      beep(this.lit ? 'star' : 'ding');
      vibrate(this.lit ? 24 : 18);
    }
  }

  private entry(): Entry | null {
    if (this.idx < 0 || this.idx >= db().entries.length) {
      return null;
    }
    return db().entries[this.idx];
  }

  private rr(x: number, y: number, w: number, h: number, r: number): void {
    const ctx = this.cctx;
    ctx.beginPath();
    ctx.moveTo(x + r, y);
    ctx.arcTo(x + w, y, x + w, y + h, r);
    ctx.arcTo(x + w, y + h, x, y + h, r);
    ctx.arcTo(x, y + h, x, y, r);
    ctx.arcTo(x, y, x + w, y, r);
    ctx.closePath();
  }

  private meta(x: number, y: number, label: string, value: string, mono: boolean): void {
    const ctx = this.cctx;
    ctx.textAlign = 'left';
    ctx.fillStyle = '#6C7B6A';
    ctx.font = 'normal 600 12px sans-serif';
    ctx.fillText(label, x, y);
    ctx.fillStyle = '#1A2A21';
    ctx.font = mono ? 'normal 800 25px monospace' : 'normal 800 25px sans-serif';
    ctx.fillText(value, x, y + 32);
  }

  private draw(): void {
    if (!this.ctxReady) {
      return;
    }
    const e = this.entry();
    if (!e) {
      return;
    }
    const ctx = this.cctx;
    const cw: number = ctx.width;
    const ch: number = ctx.height;
    if (cw <= 0 || ch <= 0) {
      return;
    }
    const s: number = cw / 720;
    const ink: string = '#1A2A21';
    const muted: string = '#6C7B6A';
    const accent: string = '#B5522A';
    const paper: string = '#F7F1E1';
    ctx.clearRect(0, 0, cw, ch);
    ctx.save();
    ctx.scale(s, s);

    this.rr(18, 16, 684, 408, 24);
    ctx.fillStyle = paper;
    ctx.fill();
    ctx.save();
    this.rr(18, 16, 684, 408, 24);
    ctx.clip();
    const pg = ctx.createLinearGradient(0, 16, 0, 424);
    pg.addColorStop(0, 'rgba(255,255,255,0.6)');
    pg.addColorStop(0.45, 'rgba(255,255,255,0)');
    ctx.fillStyle = pg;
    ctx.fillRect(18, 16, 684, 408);
    ctx.restore();
    this.rr(32, 30, 656, 380, 16);
    ctx.strokeStyle = 'rgba(26,42,33,0.16)';
    ctx.lineWidth = 1.5;
    ctx.stroke();

    ctx.save();
    ctx.globalCompositeOperation = 'destination-out';
    ctx.fillStyle = '#000000';
    ctx.beginPath();
    ctx.arc(18, 218, 15, 0, Math.PI * 2);
    ctx.fill();
    ctx.beginPath();
    ctx.arc(702, 218, 15, 0, Math.PI * 2);
    ctx.fill();
    ctx.restore();

    ctx.strokeStyle = 'rgba(26,42,33,0.4)';
    ctx.lineWidth = 2;
    ctx.setLineDash([8, 8]);
    ctx.beginPath();
    ctx.moveTo(50, 218);
    ctx.lineTo(670, 218);
    ctx.stroke();
    ctx.setLineDash([]);

    ctx.textBaseline = 'alphabetic';
    ctx.fillStyle = ink;
    ctx.font = 'normal 800 25px sans-serif';
    ctx.textAlign = 'left';
    ctx.fillText('DEERLY AIR', 52, 72);
    ctx.font = 'normal 600 15px sans-serif';
    const pill: string = 'ECONOMY · 经济舱';
    const pw: number = ctx.measureText(pill).width + 30;
    this.rr(668 - pw, 50, pw, 30, 15);
    ctx.strokeStyle = 'rgba(26,42,33,0.5)';
    ctx.lineWidth = 1.5;
    ctx.stroke();
    ctx.fillStyle = muted;
    ctx.textAlign = 'center';
    ctx.fillText(pill, 668 - pw / 2, 71);

    ctx.font = 'normal 600 13px sans-serif';
    ctx.fillStyle = muted;
    ctx.textAlign = 'left';
    ctx.fillText('FROM · 起点', 52, 126);
    ctx.textAlign = 'right';
    ctx.fillText('TO · 目的地', 668, 126);
    ctx.fillStyle = ink;
    ctx.font = 'normal 900 58px sans-serif';
    ctx.textAlign = 'left';
    ctx.fillText('此刻', 50, 190);
    ctx.fillStyle = accent;
    ctx.textAlign = 'right';
    ctx.fillText(e.dest, 668, 190);
    ctx.font = 'normal 700 40px sans-serif';
    ctx.textAlign = 'center';
    ctx.fillStyle = accent;
    ctx.fillText('→', 356, 178);

    this.meta(52, 252, '航班 FLIGHT', 'DEER-' + this.num, true);
    this.meta(392, 252, '登机 BOARDING', e.hideTime ? '--:--' : fmtHM(e.ts), true);
    this.meta(52, 306, '登机口 GATE', e.gate, false);
    this.meta(392, 306, '座位 SEAT', e.seat, true);

    let seed: number = 0;
    const str: string = e.id + e.dest + this.num;
    for (let i = 0; i < str.length; i++) {
      seed = (seed * 31 + str.charCodeAt(i)) >>> 0;
    }
    let bx: number = 52;
    ctx.fillStyle = ink;
    while (bx < 352) {
      seed = (seed * 1103515245 + 12345) >>> 0;
      const wbar: number = 2 + (seed % 4);
      if ((seed >>> 8) % 3 !== 0) {
        ctx.fillRect(bx, 352, wbar, 42);
      }
      bx += wbar + 2 + ((seed >>> 12) % 3);
    }
    ctx.textAlign = 'right';
    ctx.fillStyle = muted;
    ctx.font = 'normal 600 12px sans-serif';
    ctx.fillText('登机牌 NO.', 668, 368);
    ctx.fillStyle = ink;
    ctx.font = 'normal 800 28px monospace';
    ctx.fillText(String(this.num), 668, 396);

    ctx.textAlign = 'center';
    ctx.fillStyle = 'rgba(108,123,106,0.95)';
    ctx.font = 'normal 500 11px sans-serif';
    ctx.fillText('娱乐向记录 · 仅存本机 · 非医疗/健康凭证', 360, 416);
    ctx.restore();
  }

  private toggleTime(): void {
    const e = this.entry();
    if (!e) {
      return;
    }
    e.hideTime = !e.hideTime;
    this.hideTime = e.hideTime;
    save();
    this.draw();
    vibrate(12);
  }

  private reroll(): void {
    const e = this.entry();
    if (!e) {
      return;
    }
    const old: string = e.dest;
    do {
      e.dest = pick(DEST);
    } while (e.dest === old);
    e.gate = pick(GATES);
    this.dest = e.dest;
    save();
    this.draw();
    vibrate(12);
  }

  private async savePass(): Promise<void> {
    if (this.saving) {
      return;
    }
    this.saving = true;
    let tmpPath: string = '';
    try {
      const dataUrl: string = this.cctx.toDataURL('image/png');
      let b64: string = String(dataUrl || '');
      const cut: number = b64.indexOf('base64,');
      if (cut >= 0) {
        b64 = b64.slice(cut + 7);
      }
      if (!b64) {
        toast('保存失败：图片还是空的，再点一次试试');
        return;
      }
      const host = this.getUIContext().getHostContext();
      if (!host) {
        return;
      }
      const ctxAbility = host as common.UIAbilityContext;
      const helper = new util.Base64Helper();
      const bytes: Uint8Array = helper.decodeSync(b64);
      const stamp: number = Date.now();
      const dir: string = ctxAbility.cacheDir + '/pass';
      if (!fs.accessSync(dir)) {
        fs.mkdirSync(dir, true);
      }
      tmpPath = dir + '/deerly-' + stamp + '.png';
      const out: fs.File = fs.openSync(tmpPath, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE | fs.OpenMode.TRUNC);
      try {
        fs.writeSync(out.fd, bytes.buffer as ArrayBuffer);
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
        fs.writeSync(dest.fd, bytes.buffer as ArrayBuffer);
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

        SheetHead({ kicker: 'BOARDING PASS', onClose: () => this.onClose() })
        Text(this.titleText)
          .fontSize(23)
          .fontWeight(FontWeight.Bolder)
          .fontColor('#FFFFFF')
          .width('100%')
          .margin({ top: 4, bottom: 12 })

        Canvas(this.cctx)
          .width('100%')
          .aspectRatio(720 / 440)
          .borderRadius(18)
          .onReady(() => {
            this.ctxReady = true;
            this.draw();
          })

        Row() {
          Text(this.starText)
            .fontSize(12)
            .fontColor(C_TXT2)
          Blank()
          if (this.dustText) {
            Text(this.dustText)
              .fontSize(12.5)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFD27A')
          }
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)
        .margin({ top: 10 })

        Row({ space: 10 }) {
          Text('顺便说一句')
            .fontSize(9.5)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FF7B90')
            .letterSpacing(1)
            .padding({ left: 8, right: 8, top: 3, bottom: 3 })
            .borderRadius(999)
            .backgroundColor('rgba(250,45,72,0.16)')
          Text(this.careText)
            .fontSize(13)
            .fontColor('rgba(255,255,255,0.80)')
            .lineHeight(21)
            .layoutWeight(1)
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)
        .padding({ left: 14, right: 14, top: 11, bottom: 11 })
        .margin({ top: 10 })
        .borderRadius(20)
        .backgroundColor('rgba(255,255,255,0.06)')
        .border({ width: 1, color: 'rgba(255,255,255,0.07)' })

        Row({ space: 8 }) {
          Chip({
            label: this.hideTime ? '显示时间' : '隐藏时间',
            on: this.hideTime,
            fontSize: 12.5,
            padH: 14,
            padV: 7,
            onTap: () => this.toggleTime()
          })
          Chip({
            label: '换个目的地',
            on: false,
            fontSize: 12.5,
            padH: 14,
            padV: 7,
            onTap: () => this.reroll()
          })
        }
        .width('100%')
        .margin({ top: 12 })

        Row({ space: 10 }) {
          Column() {
            AmberBtn({ label: '保存登机牌', onTap: () => {
              vibrate(20);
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

        Text('分享图不含地点、姓名或任何可识别信息')
          .fontSize(11)
          .fontColor(C_TXT3)
          .textAlign(TextAlign.Center)
          .width('100%')
          .margin({ top: 12 })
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
