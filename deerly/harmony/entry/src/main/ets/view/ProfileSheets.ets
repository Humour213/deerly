import { common } from '@kit.AbilityKit';
import { fileIo as fs } from '@kit.CoreFileKit';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { AVATAR_PRESET_COUNT, GENDER_OPTIONS, accent, accentA, accentInk, avatarPreset, avatarPresetId, cOverlay, cSheet, cTxt, cTxt2, db, dropImg, haptic, isLocalAvatar, pressCurve, pressScale, saveAsync, toast } from '../common/Data';
import { AmberBtn, DeerAvatar, DragBar, GhostBtn, SheetHead } from './Bits';

/**
 * 性别选择半窗（对应安卓 ui/sheets/ProfileSheets.kt 的 GenderSheet）：
 * 固定四选一（男 / 女 / 武装直升机 / 沃尔玛购物袋），点一项即保存并关闭。
 */
@Component
export struct GenderSheet {
  @StorageLink('rev') rev: number = 0;
  onClose: () => void = () => {};
  @State headH: number = 96;
  @State downTag: string = '';

  private gender(): string {
    const r: number = this.rev;
    return r < 0 ? '' : (db().profile.gender || '');
  }

  private async pick(g: string): Promise<void> {
    const prev: string = db().profile.gender;
    db().profile.gender = g;
    if (await saveAsync()) {
      haptic('success');
      toast('已更新性别');
      this.onClose();
    } else {
      db().profile.gender = prev;
      toast('保存失败，请重试');
    }
  }

  @Builder
  optionRow(g: string) {
    Row() {
      Text(g)
        .fontSize(16)
        .fontWeight(this.gender() === g ? FontWeight.Bold : FontWeight.Medium)
        .fontColor(cTxt(this.rev))
      Blank()
      Stack({ alignContent: Alignment.Center }) {
        if (this.gender() === g) {
          Text('✓')
            .fontSize(11)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
        }
      }
      .width(20)
      .height(20)
      .borderRadius(10)
      .backgroundColor(this.gender() === g ? accent(this.rev) : cOverlay(0.0, this.rev))
      .border({ width: 1, color: this.gender() === g ? accent(this.rev) : cOverlay(0.25, this.rev) })
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
    .padding({ left: 16, right: 16, top: 15, bottom: 15 })
    .borderRadius(16)
    .backgroundColor(this.gender() === g ? accentA(0.14, this.rev) : cOverlay(0.06, this.rev))
    .border({ width: 1, color: this.gender() === g ? accentA(0.5, this.rev) : cOverlay(0.06, this.rev) })
    .scale(pressScale(this.downTag === g, true))
    .animation({ curve: pressCurve() })
    .onTouch((e: TouchEvent) => {
      if (e.type === TouchType.Down) {
        this.downTag = g;
      } else if (e.type === TouchType.Up || e.type === TouchType.Cancel) {
        this.downTag = '';
      }
    })
    .onClick(() => {
      this.pick(g);
    })
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      Scroll() {
        Column() {
          Column().height(this.headH)
          Column({ space: 10 }) {
            ForEach(GENDER_OPTIONS, (g: string) => {
              this.optionRow(g)
            }, (g: string) => 'gender-' + g)
          }
          .width('100%')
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
        SheetHead({ kicker: 'GENDER', onClose: () => this.onClose() })
        Text('性别')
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
    .constraintSize({ maxHeight: '86%' })
    .backgroundColor(cSheet(this.rev))
    .borderRadius({ topLeft: 32, topRight: 32 })
    .clip(true)
  }
}

/**
 * 头像选择半窗（对应安卓 AvatarSheet）：内置鹿等级头像（lv01..lv11）+ 默认首字头像 + 从相册选图。
 */
@Component
export struct AvatarSheet {
  @StorageLink('rev') rev: number = 0;
  onClose: () => void = () => {};
  @State headH: number = 110;
  @State downId: string = '';

  private nameText(): string {
    const r: number = this.rev;
    return r < 0 ? '机长' : (db().profile.name || '机长');
  }

  private avatarPath(): string {
    const r: number = this.rev;
    return r < 0 ? '' : (db().profile.avatar || '');
  }

  private rows(): string[][] {
    const all: string[] = [''];
    for (let i = 1; i <= AVATAR_PRESET_COUNT; i++) {
      all.push(avatarPresetId(i));
    }
    const out: string[][] = [];
    for (let i = 0; i < all.length; i += 4) {
      out.push(all.slice(i, i + 4));
    }
    return out;
  }

  private async applyAvatar(next: string, fromImport: boolean): Promise<void> {
    const prev: string = db().profile.avatar || '';
    db().profile.avatar = next;
    if (await saveAsync()) {
      if (isLocalAvatar(prev) && prev !== next) {
        dropImg(prev);
      }
      haptic('success');
      toast('已更换头像');
      this.onClose();
    } else {
      db().profile.avatar = prev;
      if (fromImport) {
        dropImg(next);
      }
      toast('保存失败，请重试');
    }
  }

  private async pickPhoto(): Promise<void> {
    try {
      const opt = new photoAccessHelper.PhotoSelectOptions();
      opt.MIMEType = photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE;
      opt.maxSelectNumber = 1;
      const picker = new photoAccessHelper.PhotoViewPicker();
      const res = await picker.select(opt);
      if (!res || !res.photoUris || res.photoUris.length === 0) {
        return;
      }
      const host = this.getUIContext().getHostContext();
      if (!host) {
        return;
      }
      const ctx = host as common.UIAbilityContext;
      const dir: string = ctx.filesDir + '/imgs';
      if (!fs.accessSync(dir)) {
        fs.mkdirSync(dir, true);
      }
      const dest: string = dir + '/avatar_' + Date.now() + '.jpg';
      const src: fs.File = fs.openSync(res.photoUris[0], fs.OpenMode.READ_ONLY);
      try {
        fs.copyFileSync(src.fd, dest);
      } finally {
        fs.closeSync(src);
      }
      await this.applyAvatar(dest, true);
    } catch (err) {
      toast('选择图片失败');
    }
  }

  @Builder
  cell(id: string) {
    Column() {
      Stack({ alignContent: Alignment.Center }) {
        DeerAvatar({ name: this.nameText(), avatar: id, sz: 56, fs: 22 })
        if (this.avatarPath() === id) {
          Column()
            .width(56)
            .height(56)
            .borderRadius(28)
            .border({ width: 2, color: accentA(0.95, this.rev) })
        }
      }
      .width(56)
      .height(56)

      Text(id === '' ? '默认' : ('Lv.' + avatarPreset(id)))
        .fontSize(11)
        .fontWeight(this.avatarPath() === id ? FontWeight.Bold : FontWeight.Normal)
        .fontColor(this.avatarPath() === id ? accentInk(this.rev) : cTxt2(this.rev))
        .margin({ top: 6 })
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Center)
    .scale(pressScale(this.downId === id, true))
    .animation({ curve: pressCurve() })
    .onTouch((e: TouchEvent) => {
      if (e.type === TouchType.Down) {
        this.downId = id;
      } else if (e.type === TouchType.Up || e.type === TouchType.Cancel) {
        this.downId = '';
      }
    })
    .onClick(() => {
      this.applyAvatar(id, false);
    })
  }

  @Builder
  grid() {
    Column({ space: 14 }) {
      ForEach(this.rows(), (row: string[]) => {
        Row({ space: 10 }) {
          ForEach(row, (id: string) => {
            this.cell(id)
          }, (id: string) => 'av-' + id)
        }
        .width('100%')
        .alignItems(VerticalAlign.Top)
      }, (row: string[]) => 'avrow-' + row.join('|'))
    }
    .width('100%')
    .margin({ top: 12 })
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      Scroll() {
        Column() {
          Column().height(this.headH)
          Text('内置头像')
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor(cTxt2(this.rev))
            .width('100%')
          this.grid()
          Text('也可以从相册选一张自己的图片')
            .fontSize(12)
            .fontColor(cTxt2(this.rev))
            .width('100%')
            .margin({ top: 18 })
          AmberBtn({ label: '从相册选择图片', onTap: () => {
            this.pickPhoto();
          } })
            .margin({ top: 10 })
          if (this.avatarPath() !== '') {
            GhostBtn({ label: '恢复默认头像', onTap: () => {
              this.applyAvatar('', false);
            } })
              .margin({ top: 10 })
          }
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
        SheetHead({ kicker: 'AVATAR', onClose: () => this.onClose() })
        Text('头像')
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
    .constraintSize({ maxHeight: '86%' })
    .backgroundColor(cSheet(this.rev))
    .borderRadius({ topLeft: 32, topRight: 32 })
    .clip(true)
  }
}
