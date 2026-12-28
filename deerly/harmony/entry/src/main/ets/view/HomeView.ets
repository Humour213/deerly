import { curves } from '@kit.ArkUI';
import {WD, achievements, currentSkin, db, displayWidthVp, dustText, fadeOf, greeting, growthInfo, isDay, levelArt, pad, palette, tileStops, tintFilter, destinationStats, entriesWithPhotos, flightDays, weeklyChallenges, weekInfo, accent, accentInk, accentSoft, accentA, cOnArt, cOnArt2, cShadow, cTxt, cTxt2, cTxtA, cCard2, cOverlay, cGold, pressScale, pressCurve} from '../common/Data';
import { DeerAvatar } from './Bits';

const TP_BARS: number[] = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16];
const TILE_W: number = 138;
const TILE_GAP: number = 14;
// 滚动内容左右各留 18（静止时对齐 18 页边距）；未触碰时外层 Column 裁剪到 18，按压时取消裁剪允许溢出。
const TILE_ROW_W: number = TILE_W * 4 + TILE_GAP * 3 + 36;

@Component
export struct HomeView {
  onRecord: () => void = () => {};
  onGrowth: () => void = () => {};
  onGallery: () => void = () => {};
  onDestinations: () => void = () => {};
  onChallenges: () => void = () => {};
  onAch: () => void = () => {};
  @StorageLink('rev') @Watch('onRev') rev: number = 0;
  @StorageLink('safeTop') safeTop: number = 0;
  @State heroDown: boolean = false;
  @State achDown: boolean = false;
  @State downKey: string = '';
  // 裁剪容器左右内缩量（默认 18）。按住贴边瓷砖时只缩小「被按住这块所贴的那一侧」到刚好容纳其放大外溢，
  // 另一侧保持 18，避免把相邻只露出一半的瓷砖一起放出来。
  @State gutLv: number = 18;
  @State gutRv: number = 18;
  private tileScroller: Scroller = new Scroller();
  private antlerSettings: RenderingContextSettings = new RenderingContextSettings(true);
  private antlerCtx: CanvasRenderingContext2D = new CanvasRenderingContext2D(this.antlerSettings);
  private antlerReady: boolean = false;

  onRev(): void {
    this.drawAntler();
  }

  /** 绘制鹿角徽章：圆底 + 两侧鹿角主梁 + 随等级长出的角枝（Lv.2/4/7 各一对，Lv.10 顶部星芒）。 */
  private drawAntler(): void {
    if (!this.antlerReady) {
      return;
    }
    const ctx = this.antlerCtx;
    const day: boolean = isDay(this.rev);
    const lv: number = growthInfo().level;
    const ink: string = day ? '#14532D' : '#FFFFFF';
    ctx.clearRect(0, 0, 138, 138);
    ctx.fillStyle = day ? 'rgba(20,83,45,0.12)' : 'rgba(255,255,255,0.12)';
    ctx.beginPath();
    ctx.arc(69, 74, 48, 0, Math.PI * 2);
    ctx.fill();
    ctx.strokeStyle = ink;
    ctx.lineCap = 'round';
    ctx.lineJoin = 'round';
    ctx.lineWidth = 6.5;
    ctx.beginPath();
    ctx.moveTo(60, 86);
    ctx.bezierCurveTo(56, 72, 44, 64, 45, 38);
    ctx.stroke();
    ctx.beginPath();
    ctx.moveTo(78, 86);
    ctx.bezierCurveTo(82, 72, 94, 64, 93, 38);
    ctx.stroke();
    ctx.lineWidth = 5.5;
    if (lv >= 2) {
      ctx.beginPath();
      ctx.moveTo(54, 72);
      ctx.quadraticCurveTo(45, 69, 37, 58);
      ctx.stroke();
      ctx.beginPath();
      ctx.moveTo(84, 72);
      ctx.quadraticCurveTo(93, 69, 101, 58);
      ctx.stroke();
    }
    if (lv >= 4) {
      ctx.beginPath();
      ctx.moveTo(47, 57);
      ctx.quadraticCurveTo(39, 51, 33, 40);
      ctx.stroke();
      ctx.beginPath();
      ctx.moveTo(91, 57);
      ctx.quadraticCurveTo(99, 51, 105, 40);
      ctx.stroke();
    }
    if (lv >= 7) {
      ctx.beginPath();
      ctx.moveTo(45, 47);
      ctx.quadraticCurveTo(37, 41, 33, 29);
      ctx.stroke();
      ctx.beginPath();
      ctx.moveTo(93, 47);
      ctx.quadraticCurveTo(101, 41, 105, 29);
      ctx.stroke();
    }
    ctx.fillStyle = ink;
    ctx.beginPath();
    ctx.moveTo(69, 84);
    ctx.bezierCurveTo(65, 84, 61, 86, 58, 89);
    ctx.lineTo(40, 82);
    ctx.lineTo(52, 96);
    ctx.bezierCurveTo(53, 104, 60, 111, 69, 118);
    ctx.bezierCurveTo(78, 111, 85, 104, 86, 96);
    ctx.lineTo(98, 82);
    ctx.lineTo(80, 89);
    ctx.bezierCurveTo(77, 86, 73, 84, 69, 84);
    ctx.closePath();
    ctx.fill();
    if (lv >= 10) {
      ctx.beginPath();
      ctx.moveTo(69, 12);
      ctx.quadraticCurveTo(71, 20, 78, 22);
      ctx.quadraticCurveTo(71, 24, 69, 32);
      ctx.quadraticCurveTo(67, 24, 60, 22);
      ctx.quadraticCurveTo(67, 20, 69, 12);
      ctx.closePath();
      ctx.fill();
    }
  }

  private kicker(): string {
    const r: number = this.rev;
    if (r < 0) {
      return '';
    }
    const n = new Date();
    return WD[n.getDay()] + ' · ' + (n.getMonth() + 1) + '.' + pad(n.getDate());
  }

  private greet(): string {
    const r: number = this.rev;
    if (r < 0) {
      return '';
    }
    return greeting() + '，' + (db().profile.name || '机长');
  }

  private nameText(): string {
    const r: number = this.rev;
    return r < 0 ? '机长' : (db().profile.name || '机长');
  }

  private avatarPath(): string {
    const r: number = this.rev;
    return r < 0 ? '' : (db().profile.avatar || '');
  }

  private lit(): number {
    const r: number = this.rev;
    return r < 0 ? 0 : flightDays();
  }

  private dustLabel(): string {
    const r: number = this.rev;
    return r < 0 ? '0' : dustText();
  }

  private weekTotal(): number {
    const r: number = this.rev;
    return r < 0 ? 0 : weekInfo().total;
  }

  private achText(): string {
    const r: number = this.rev;
    if (r < 0) {
      return '0 / 0';
    }
    const list = achievements();
    let n: number = 0;
    for (let i = 0; i < list.length; i++) {
      if (list[i].value >= list[i].target) {
        n++;
      }
    }
    return n + ' / ' + list.length;
  }

  private skinName(): string {
    const r: number = this.rev;
    return r < 0 ? '' : currentSkin(this.rev).name;
  }

  private growthSub(): string {
    const g = growthInfo();
    return g.name + ' · Lv.' + g.level;
  }

  private gallerySub(): string {
    return entriesWithPhotos().length + ' 张照片';
  }

  private destinationSub(): string {
    return destinationStats().length + ' 个目的地';
  }

  private challengeSub(): string {
    const list = weeklyChallenges();
    return list.filter((c) => c.done).length + ' / ' + list.length + ' 完成';
  }

  private tileIdx(key: string): number {
    return key === 'growth' ? 0 : (key === 'gallery' ? 1 : (key === 'destinations' ? 2 : 3));
  }

  /** 被按住瓷砖相对屏幕左边的位置（vp）：内容左留白 18 + 序号 ×(138+14) − 横滑偏移。 */
  private tileScreenX(key: string): number {
    let off: number = 0;
    try {
      off = this.tileScroller.currentOffset().xOffset;
    } catch (err) {
      off = 0;
    }
    return 18 + this.tileIdx(key) * (138 + 14) - off;
  }

  private gutL(): number {
    return this.gutLv;
  }

  private gutR(): number {
    return this.gutRv;
  }

  private touchTile(e: TouchEvent, key: string): void {
    if (e.type === TouchType.Down) {
      this.downKey = key;
      const x: number = this.tileScreenX(key);
      const g: number = 18;
      // 按压缩放外溢约 3.5vp（松手峰值略大），按 10vp 余量计算需要放开多少。
      const over: number = 10;
      const extraL: number = Math.max(0, Math.min(g, g - (x - over)));
      const extraR: number = Math.max(0, Math.min(g, x + 138 + over - (displayWidthVp() - g)));
      this.gutLv = g - extraL;
      this.gutRv = g - extraR;
    } else if (e.type === TouchType.Up || e.type === TouchType.Cancel) {
      this.downKey = '';
      // 等按压缩放的松手回弹结束再恢复 18 边距，避免回弹途中被裁剪边界硬切一下。
      setTimeout(() => {
        if (this.downKey === '') {
          this.gutLv = 18;
          this.gutRv = 18;
        }
      }, 360);
    }
  }

  /** 统计卡图标 / 徽章 / 数值都在这里按 this.rev 现取，避免 @Builder 按值传参后切日夜不刷新。 */
  private statTone(icon: string): string {
    const r: number = this.rev;
    if (icon === 'calendar') {
      return isDay(r) ? '#248A3D' : '#30D158';
    }
    if (icon === 'dust') {
      return cGold(r);
    }
    return isDay(r) ? accent(r) : accentSoft(r);
  }

  private statBadge(icon: string): string {
    const r: number = this.rev;
    if (icon === 'calendar') {
      return isDay(r) ? 'rgba(36,138,61,0.12)' : 'rgba(48,209,88,0.18)';
    }
    if (icon === 'dust') {
      return isDay(r) ? 'rgba(178,94,0,0.12)' : 'rgba(255,214,10,0.16)';
    }
    return accentA(0.16, r);
  }

  private statValue(icon: string): string {
    const r: number = this.rev;
    if (icon === 'calendar') {
      return String(this.lit());
    }
    if (icon === 'dust') {
      return this.dustLabel();
    }
    return String(this.weekTotal());
  }

  private statLabel(icon: string): string {
    if (icon === 'calendar') {
      return '起飞天数';
    }
    return icon === 'dust' ? '星尘' : '本周起飞';
  }

  @Builder
  statIcon(icon: string) {
    Stack({ alignContent: Alignment.Center }) {
      if (icon === 'dust') {
        SymbolGlyph($r('sys.symbol.star_fill'))
          .fontSize(16)
          .fontColor([this.statTone(icon)])
      } else {
        SymbolGlyph(icon === 'calendar' ? $r('sys.symbol.calendar') : $r('sys.symbol.airplane_fill'))
          .fontSize(16)
          .fontColor([this.statTone(icon)])
      }
    }
    .width(29)
    .height(29)
    .borderRadius(10)
    .backgroundColor(this.statBadge(icon))
  }

  @Builder
  statCardPrimary(icon: string) {
    Column() {
      this.statIcon(icon)
      Column() {
        Text(this.statValue(icon))
          .fontSize(31)
          .fontWeight(FontWeight.Bolder)
          .fontColor(cTxt(this.rev))
          .letterSpacing(-1.2)
        Text(this.statLabel(icon))
          .fontSize(11)
          .fontWeight(FontWeight.Medium)
          .fontColor(cTxt2(this.rev))
          .margin({ top: 6 })
      }
      .alignItems(HorizontalAlign.Start)
    }
    .layoutWeight(1.08)
    .height(121)
    .padding({ left: 14, right: 12, top: 13, bottom: 14 })
    .alignItems(HorizontalAlign.Start)
    .justifyContent(FlexAlign.SpaceBetween)
    .borderRadius(22)
    .backgroundColor(cCard2(this.rev))
    .border({ width: 1, color: cOverlay(0.09, this.rev) })
    .shadow({ radius: 18, color: cShadow(0.5, this.rev), offsetY: 10 })
  }

  @Builder
  statCardCompact(icon: string) {
    Row({ space: 10 }) {
      this.statIcon(icon)
      Column() {
        Text(this.statValue(icon))
          .fontSize(24)
          .fontWeight(FontWeight.Bolder)
          .fontColor(cTxt(this.rev))
          .letterSpacing(-0.8)
        Text(this.statLabel(icon))
          .fontSize(11)
          .fontWeight(FontWeight.Medium)
          .fontColor(cTxt2(this.rev))
          .margin({ top: 2 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height(56)
    .padding({ left: 12, right: 10 })
    .alignItems(VerticalAlign.Center)
    .borderRadius(22)
    .backgroundColor(cCard2(this.rev))
    .border({ width: 1, color: cOverlay(0.09, this.rev) })
    .shadow({ radius: 18, color: cShadow(0.5, this.rev), offsetY: 10 })
  }

  @Builder
  tileArtReport() {
    Stack({ alignContent: Alignment.Center }) {
      Column()
        .width('160%')
        .height('160%')
        .position({ x: '-30%', y: '-30%' })
        .radialGradient({ center: ['22%', '12%'], radius: '62%', colors: [[palette(this.rev).l4, 0], [fadeOf(palette(this.rev).l4), 1]] })
        .hitTestBehavior(HitTestMode.None)
      Column()
        .width('160%')
        .height('160%')
        .position({ x: '-30%', y: '-30%' })
        .radialGradient({ center: ['88%', '82%'], radius: '60%', colors: [[palette(this.rev).l3, 0], [fadeOf(palette(this.rev).l3), 1]] })
        .opacity(0.9)
        .hitTestBehavior(HitTestMode.None)
      Row({ space: 6 }) {
        Column().width(11).height(21).borderRadius(4).backgroundColor('rgba(255,255,255,0.92)')
        Column().width(11).height(36).borderRadius(4).backgroundColor('rgba(255,255,255,0.92)')
        Column().width(11).height(27).borderRadius(4).backgroundColor('rgba(255,255,255,0.92)')
        Column().width(11).height(62).borderRadius(4).backgroundColor('#FFFFFF')
      }
      .alignItems(VerticalAlign.Bottom)
      .justifyContent(FlexAlign.Center)
    }
    .width(138)
    .height(138)
    .borderRadius(22)
    .clip(true)
    .linearGradient({ angle: 155, colors: [[palette(this.rev).l2, 0], [palette(this.rev).l1, 0.82]] })
    .shadow({ radius: 18, color: cShadow(0.6, this.rev), offsetY: 12 })
  }

  @Builder
  tileArtSites() {
    Stack({ alignContent: Alignment.Center }) {
      Column()
        .width('180%')
        .height('180%')
        .position({ x: '-40%', y: '-40%' })
        .radialGradient({ center: ['18%', '8%'], radius: '58%', colors: [['#64D2FF', 0], ['rgba(100,210,255,0)', 1]] })
        .hitTestBehavior(HitTestMode.None)
      Column()
        .width('160%')
        .height('160%')
        .position({ x: '-30%', y: '-30%' })
        .radialGradient({ center: ['86%', '90%'], radius: '60%', colors: [['#3B8BFF', 0], ['rgba(59,139,255,0)', 1]] })
        .hitTestBehavior(HitTestMode.None)
      SymbolGlyph($r('sys.symbol.compass'))
        .fontSize(60)
        .fontColor(['rgba(255,255,255,0.95)'])
        .fontWeight(FontWeight.Medium)
    }
    .width(138)
    .height(138)
    .borderRadius(22)
    .clip(true)
    .linearGradient({ angle: 155, colors: [['#3B8BFF', 0], ['#1D5FE0', 0.62], ['#12307A', 1]] })
    .shadow({ radius: 18, color: cShadow(0.6, this.rev), offsetY: 12 })
  }

  @Builder
  tileArtSkin() {
    Stack({ alignContent: Alignment.Center }) {
      Column()
        .width('180%')
        .height('180%')
        .position({ x: '-40%', y: '-40%' })
        .radialGradient({ center: ['18%', '8%'], radius: '56%', colors: [[palette(this.rev).l4, 0], [fadeOf(palette(this.rev).l4), 1]] })
        .hitTestBehavior(HitTestMode.None)
      Text('鹿')
        .fontSize(60)
        .fontWeight(FontWeight.Bolder)
        .fontColor(cOnArt(this.rev))
        .textShadow({ radius: 11, color: isDay(this.rev) ? 'rgba(0,0,0,0)' : 'rgba(0,0,0,0.3)', offsetX: 0, offsetY: 6 })
    }
    .width(138)
    .height(138)
    .borderRadius(22)
    .clip(true)
    .linearGradient({ angle: 155, colors: palette(this.rev).art })
    .shadow({ radius: 18, color: cShadow(0.6, this.rev), offsetY: 12 })
  }

  @Builder
  tileArtPass() {
    Stack({ alignContent: Alignment.Center }) {
      Row() {
        Column() {
          Text('DEERLY AIR')
            .fontSize(6.5)
            .fontWeight(FontWeight.Bold)
            .fontColor('#6C7B6A')
            .letterSpacing(0.7)
          Text('登机牌')
            .fontSize(16)
            .fontWeight(FontWeight.Bolder)
            .fontColor('#1A2A21')
            .letterSpacing(1)
            .margin({ top: 2 })
          Row({ space: 4 }) {
            Row({ space: 1.4 }) {
              ForEach(TP_BARS, (i: number) => {
                Column()
                  .width(1.4)
                  .height(6)
                  .backgroundColor('rgba(26,42,33,0.85)')
              }, (i: number) => String(i))
            }
            .layoutWeight(1)

            Text('NO.014')
              .fontSize(6)
              .fontWeight(FontWeight.Bold)
              .fontColor('#6C7B6A')
              .letterSpacing(0.3)
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)
          .margin({ top: 4 })
        }
        .layoutWeight(1)
        .height('100%')
        .alignItems(HorizontalAlign.Start)
        .justifyContent(FlexAlign.SpaceBetween)
        .padding({ left: 10, right: 8, top: 8, bottom: 8 })

        Column() {
          SymbolGlyph($r('sys.symbol.paperplane_fill'))
            .fontSize(13)
            .fontColor(['#B5522A'])
        }
        .width(24)
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .backgroundColor('rgba(26,42,33,0.035)')
        .border({ width: { left: 1.5 }, color: 'rgba(26,42,33,0.3)', style: { left: BorderStyle.Dashed } })
      }
      .width(102)
      .height(64)
      .borderRadius(11)
      .backgroundColor('#FFFDF8')
      .clip(true)
      .rotate({ angle: -6 })
      .shadow({ radius: 20, color: 'rgba(70,45,10,0.45)', offsetY: 10 })
      .hitTestBehavior(HitTestMode.None)
    }
    .width(138)
    .height(138)
    .borderRadius(22)
    .clip(true)
    .linearGradient({ angle: 155, colors: [['#FBF2DF', 0], ['#EFDFC0', 1]] })
    .shadow({ radius: 18, color: cShadow(0.6, this.rev), offsetY: 12 })
  }

  @Builder
  tileArtGrowth() {
    Stack({ alignContent: Alignment.Center }) {
      Image(levelArt(growthInfo().level, isDay(this.rev)))
        .width(112).height(112).objectFit(ImageFit.Contain)
    }
    .width(138).height(138).borderRadius(22).clip(true)
    .linearGradient({ angle: 155, colors: tileStops(this.rev) })
    .shadow({ radius: 18, color: cShadow(0.6, this.rev), offsetY: 12 })
  }

  @Builder
  tileArtGallery() {
    Stack({ alignContent: Alignment.Center }) {
      Image($r('app.media.ill_album'))
        .width(102).height(102).objectFit(ImageFit.Contain)
        .colorFilter(tintFilter(this.rev))
    }
    .width(138).height(138).borderRadius(22).clip(true)
    .linearGradient({ angle: 155, colors: tileStops(this.rev) })
    .shadow({ radius: 18, color: cShadow(0.6, this.rev), offsetY: 12 })
  }

  @Builder
  tileArtDestinations() {
    Stack({ alignContent: Alignment.Center }) {
      Image($r('app.media.ill_pin'))
        .width(102).height(102).objectFit(ImageFit.Contain)
        .colorFilter(tintFilter(this.rev))
    }
    .width(138).height(138).borderRadius(22).clip(true)
    .linearGradient({ angle: 155, colors: tileStops(this.rev) })
    .shadow({ radius: 18, color: cShadow(0.6, this.rev), offsetY: 12 })
  }

  @Builder
  tileArtChallenges() {
    Stack({ alignContent: Alignment.Center }) {
      Image($r('app.media.ill_checklist'))
        .width(102).height(102).objectFit(ImageFit.Contain)
        .colorFilter(tintFilter(this.rev))
    }
    .width(138).height(138).borderRadius(22).clip(true)
    .linearGradient({ angle: 155, colors: tileStops(this.rev) })
    .shadow({ radius: 18, color: cShadow(0.6, this.rev), offsetY: 12 })
  }

  private tapTile(key: string): void {
    if (key === 'growth') {
      this.onGrowth();
    } else if (key === 'gallery') {
      this.onGallery();
    } else if (key === 'destinations') {
      this.onDestinations();
    } else {
      this.onChallenges();
    }
  }

  private tileTitle(key: string): string {
    if (key === 'growth') {
      return '鹿角成长';
    }
    if (key === 'gallery') {
      return '鹿相册';
    }
    return key === 'destinations' ? '目的地收集' : '每周挑战';
  }

  private tileSub(key: string): string {
    const r: number = this.rev;
    if (r < 0) {
      return '';
    }
    if (key === 'growth') {
      return this.growthSub();
    }
    if (key === 'gallery') {
      return this.gallerySub();
    }
    return key === 'destinations' ? this.destinationSub() : this.challengeSub();
  }

  @Builder
  tile(key: string) {
    Column() {
      Text(this.tileTitle(key))
        .fontSize(13.5)
        .fontWeight(FontWeight.Medium)
        .fontColor(cTxt(this.rev))
        .margin({ top: 8 })
        .maxLines(1)
      if (this.tileSub(key)) {
        Text(this.tileSub(key))
          .fontSize(11.5)
          .fontColor(cTxt2(this.rev))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .margin({ top: 1 })
      }
    }
    .width(138)
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  tileBox(key: string) {
    Column() {
      if (key === 'growth') {
        this.tileArtGrowth()
        this.tile(key)
      } else if (key === 'gallery') {
        this.tileArtGallery()
        this.tile(key)
      } else if (key === 'destinations') {
        this.tileArtDestinations()
        this.tile(key)
      } else {
        this.tileArtChallenges()
        this.tile(key)
      }
    }
    .scale(pressScale(this.downKey === key))
    .animation({ curve: pressCurve() })
    .onTouch((e: TouchEvent) => {
      this.touchTile(e, key);
    })
    .onClick(() => this.tapTile(key))
  }

  build() {
    Scroll() {
      Column() {
        Column() {
        Row() {
          Column() {
            Text(this.kicker())
              .fontSize(11)
              .fontWeight(FontWeight.Bold)
              .fontColor(accentInk(this.rev))
              .letterSpacing(1.1)
            Text(this.greet())
              .fontSize(33)
              .fontWeight(FontWeight.Bolder)
              .fontColor(cTxt(this.rev))
              .margin({ top: 5 })
          }
          .alignItems(HorizontalAlign.Start)

          Blank()

          DeerAvatar({ name: this.nameText(), avatar: this.avatarPath(), sz: 38, fs: 15 })
            .margin({ bottom: 4 })
        }
        .width('100%')
        .alignItems(VerticalAlign.Bottom)
        .margin({ bottom: 16 })

        Stack({ alignContent: Alignment.TopStart }) {
          Column()
            .width('136%')
            .height('136%')
            .position({ x: '-18%', y: '-18%' })
            .radialGradient({ center: ['16%', '6%'], radius: '62%', colors: [[isDay(this.rev) ? palette(this.rev).hero[0][0] : palette(this.rev).l4, 0], [fadeOf(isDay(this.rev) ? palette(this.rev).hero[0][0] : palette(this.rev).l4), 1]] })
            .hitTestBehavior(HitTestMode.None)
          Column()
            .width('136%')
            .height('136%')
            .position({ x: '-18%', y: '-18%' })
            .radialGradient({ center: ['90%', '16%'], radius: '58%', colors: [[isDay(this.rev) ? palette(this.rev).hero[1][0] : palette(this.rev).l3, 0], [fadeOf(isDay(this.rev) ? palette(this.rev).hero[1][0] : palette(this.rev).l3), 1]] })
            .hitTestBehavior(HitTestMode.None)
          Column()
            .width('136%')
            .height('136%')
            .position({ x: '-18%', y: '-18%' })
            .radialGradient({ center: ['74%', '108%'], radius: '66%', colors: [[isDay(this.rev) ? palette(this.rev).hero[2][0] : palette(this.rev).l2, 0], [fadeOf(isDay(this.rev) ? palette(this.rev).hero[2][0] : palette(this.rev).l2), 1]] })
            .hitTestBehavior(HitTestMode.None)
          Column()
            .width('100%')
            .height('100%')
            .linearGradient({ angle: 180, colors: isDay(this.rev) ? [['rgba(255,255,255,0)', 0], ['rgba(255,255,255,0)', 0.4], ['rgba(255,255,255,0.42)', 1]] : [['rgba(0,0,0,0.05)', 0], ['rgba(0,0,0,0)', 0.34], ['rgba(0,0,0,0.66)', 1]] })
            .hitTestBehavior(HitTestMode.None)

          Text('鹿')
            .fontSize(182)
            .fontWeight(FontWeight.Bolder)
            .fontColor(isDay(this.rev) ? 'rgba(28,28,30,0.10)' : 'rgba(255,255,255,0.95)')
            .letterSpacing(-4)
            .rotate({ angle: -5 })
            .position({ x: '50%', y: 14 })
            .textShadow({ radius: 20, color: isDay(this.rev) ? 'rgba(0,0,0,0)' : 'rgba(0,0,0,0.4)', offsetX: 0, offsetY: 14 })
            .hitTestBehavior(HitTestMode.None)

          Column() {
            Row() {
              Text('DEERLY AIR')
                .fontSize(10)
                .fontWeight(FontWeight.Medium)
                .fontColor(cOnArt2(this.rev))
                .letterSpacing(2)
              Blank()
              Text(this.skinName())
                .fontSize(11.5)
                .fontWeight(FontWeight.Medium)
                .fontColor(cOnArt(this.rev))
                .padding({ left: 11, right: 11, top: 4, bottom: 4 })
                .borderRadius(999)
                .backgroundColor(isDay(this.rev) ? 'rgba(255,255,255,0.72)' : 'rgba(0,0,0,0.28)')
                .border({ width: 1, color: isDay(this.rev) ? 'rgba(28,28,30,0.08)' : 'rgba(255,255,255,0.16)' })
                .backdropBlur(14)
            }
            .width('100%')

            Blank()

            Row() {
              Column() {
                Text('今天，鹿了吗？')
                  .fontSize(27)
                  .fontWeight(FontWeight.Bolder)
                  .fontColor(cOnArt(this.rev))
                  .letterSpacing(-0.8)
                  .textShadow({ radius: 7, color: isDay(this.rev) ? 'rgba(0,0,0,0)' : 'rgba(0,0,0,0.35)', offsetX: 0, offsetY: 2 })
                Text('点一下，记录这次起飞')
                  .fontSize(12.5)
                  .fontColor(cOnArt2(this.rev))
                  .fontWeight(FontWeight.Medium)
                  .margin({ top: 4 })
              }
              .alignItems(HorizontalAlign.Start)

              Blank()

              Stack() {
                SymbolGlyph($r('sys.symbol.play_fill'))
                  .fontSize(23)
                  .fontColor([isDay(this.rev) ? '#FFFFFF' : '#1C1C1E'])
              }
              .width(54)
              .height(54)
              .borderRadius(27)
              .backgroundColor(isDay(this.rev) ? '#1C1C1E' : 'rgba(255,255,255,0.94)')
              .shadow({ radius: 13, color: cShadow(0.55, this.rev), offsetY: 10 })
            }
            .width('100%')
            .alignItems(VerticalAlign.Bottom)
          }
          .width('100%')
          .height('100%')
          .padding(18)
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
        .height(312)
        .borderRadius(28)
        .clip(true)
        .linearGradient({ angle: 160, colors: palette(this.rev).hero })
        .border({ width: 1, color: cOverlay(0.07, this.rev) })
        .shadow({ radius: 30, color: cShadow(0.8, this.rev), offsetY: 24 })
        .scale(pressScale(this.heroDown))
        .animation({ curve: pressCurve() })
        .onTouch((e: TouchEvent) => {
          if (e.type === TouchType.Down) {
            this.heroDown = true;
          } else if (e.type === TouchType.Up || e.type === TouchType.Cancel) {
            this.heroDown = false;
          }
        })
        .onClick(() => this.onRecord())

        Row({ space: 9 }) {
          this.statCardPrimary('calendar')
          Column({ space: 9 }) {
            this.statCardCompact('dust')
            this.statCardCompact('plane')
          }
          .layoutWeight(1)
        }
        .width('100%')
        .margin({ top: 18 })

        Text('为你准备')
          .fontSize(21)
          .fontWeight(FontWeight.Bolder)
          .fontColor(cTxt(this.rev))
          .margin({ top: 22, bottom: 6 })
        }
        .width('100%')
        .padding({ left: 18, right: 18 })
        .alignItems(HorizontalAlign.Start)

        // 瓷砖横滑区：裁剪容器占左右各内缩 18 的画布（默认 margin 18 / 宽 calc(100% - 36vp)），裁剪到 18 竖线。
        // 按住某块瓷砖时只把「它所贴的那一侧」margin 归 0（容器与内部 Scroll 同步加宽 / 移位），
        // 放大的瓷砖可溢出到该侧留白（此时那一侧不平行），另一侧仍裁在 18 线上，其他被切一半的瓷砖不会露出来。
        Stack() {
          Scroll(this.tileScroller) {
            Row({ space: TILE_GAP }) {
              this.tileBox('growth')
              this.tileBox('gallery')
              this.tileBox('destinations')
              this.tileBox('challenges')
            }
            .width(TILE_ROW_W)
            .padding({ left: 18, right: 18, top: 6, bottom: 6 })
          }
          .width('calc(100% + ' + (this.gutL() + this.gutR()) + 'vp)')
          .height(196)
          .position({ x: -this.gutL(), y: 0 })
          .scrollable(ScrollDirection.Horizontal)
          .nestedScroll({
            scrollForward: NestedScrollMode.SELF_ONLY,
            scrollBackward: NestedScrollMode.SELF_ONLY
          })
          .scrollBar(BarState.Off)
          .edgeEffect(EdgeEffect.Spring)
          .align(Alignment.TopStart)
        }
        .width('calc(100% - ' + (this.gutL() + this.gutR()) + 'vp)')
        .height(196)
        .margin({ left: this.gutL(), right: this.gutR() })
        .alignContent(Alignment.TopStart)
        .clip(true)

        Column() {
        Row() {
          Text('查看成就')
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor(cTxt(this.rev))
          Blank()
          Text(this.achText())
            .fontSize(12)
            .fontWeight(FontWeight.Medium)
            .fontColor(cTxt2(this.rev))
            .margin({ right: 6 })
          SymbolGlyph($r('sys.symbol.chevron_right'))
            .fontSize(15)
            .fontColor([cTxt2(this.rev)])
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)
        .padding({ left: 17, right: 17, top: 15, bottom: 15 })
        .margin({ top: 6 })
        .borderRadius(18)
        .backgroundColor(this.achDown ? cOverlay(0.10, this.rev) : cOverlay(0.055, this.rev))
        .border({ width: 1, color: cOverlay(0.06, this.rev) })
        .scale(pressScale(this.achDown))
        .animation({ curve: pressCurve() })
        .onTouch((e: TouchEvent) => {
          if (e.type === TouchType.Down) {
            this.achDown = true;
          } else if (e.type === TouchType.Up || e.type === TouchType.Cancel) {
            this.achDown = false;
          }
        })
        .onClick(() => this.onAch())
        }
        .width('100%')
        .padding({ left: 18, right: 18 })
        .alignItems(HorizontalAlign.Start)

      }
      .width('100%')
      .padding({ top: 18 + this.safeTop, bottom: 96 })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('100%')
    .align(Alignment.Top)
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
  }
}
