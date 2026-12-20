import {
  C_CARD, C_RED_INK, C_TXT2, StarMap, StarPoint, StarSeason,
  buildStarMap, db, monthCount, palette, seasonLit, starsLit, toast, vibrate
} from '../common/Data';

@Component
export struct StarsView {
  onOpenStory: () => void = () => {};
  @StorageLink('rev') rev: number = 0;
  @State lit: number = 0;
  private ctx: CanvasRenderingContext2D = new CanvasRenderingContext2D(new RenderingContextSettings(true));
  private ctxReady: boolean = false;
  private built: StarMap = buildStarMap();

  aboutToAppear(): void {
    this.built = buildStarMap();
    this.lit = starsLit();
  }

  private draw(): void {
    if (!this.ctxReady) {
      return;
    }
    const ctx = this.ctx;
    const w: number = ctx.width;
    const h: number = ctx.height;
    if (w <= 0 || h <= 0) {
      return;
    }
    const s: number = w / 320;
    const lit: number = starsLit();
    const st: string = palette().st;
    ctx.clearRect(0, 0, w, h);
    ctx.save();
    ctx.scale(s, s);

    let seed: number = 20261221;
    const rnd = (): number => {
      seed = (seed * 1664525 + 1013904223) >>> 0;
      return seed / 4294967296;
    };
    for (let b = 0; b < 26; b++) {
      const bx: number = rnd() * 320;
      const by: number = rnd() * 190;
      const br: number = 0.5 + rnd() * 0.5;
      const bo: number = 0.10 + rnd() * 0.16;
      ctx.beginPath();
      ctx.arc(bx, by, br, 0, Math.PI * 2);
      ctx.fillStyle = 'rgba(255,255,255,' + bo.toFixed(2) + ')';
      ctx.fill();
    }

    const clusters: StarSeason[] = this.built.clusters;
    for (let ci = 0; ci < clusters.length; ci++) {
      const pts: StarPoint[] = clusters[ci].pts;
      ctx.beginPath();
      for (let i = 0; i < pts.length; i++) {
        if (i === 0) {
          ctx.moveTo(pts[i].x, pts[i].y);
        } else {
          ctx.lineTo(pts[i].x, pts[i].y);
        }
      }
      ctx.strokeStyle = 'rgba(255,255,255,0.10)';
      ctx.lineWidth = 0.8;
      ctx.stroke();
      ctx.beginPath();
      ctx.moveTo(pts[2].x, pts[2].y);
      ctx.lineTo(pts[8].x, pts[8].y);
      ctx.strokeStyle = 'rgba(255,255,255,0.06)';
      ctx.lineWidth = 0.8;
      ctx.stroke();
    }

    for (let ci = 0; ci < clusters.length; ci++) {
      const c = clusters[ci];
      const base: number = ci * 22;
      for (let j = 0; j < c.pts.length; j++) {
        const p = c.pts[j];
        if (base + j < lit) {
          ctx.beginPath();
          ctx.arc(p.x, p.y, 6.5, 0, Math.PI * 2);
          ctx.fillStyle = st;
          ctx.globalAlpha = 0.2;
          ctx.fill();
          ctx.globalAlpha = 1;
          ctx.beginPath();
          ctx.arc(p.x, p.y, 2.5, 0, Math.PI * 2);
          ctx.fillStyle = st;
          ctx.fill();
          ctx.beginPath();
          ctx.arc(p.x, p.y, 1, 0, Math.PI * 2);
          ctx.fillStyle = 'rgba(255,255,255,0.95)';
          ctx.fill();
        } else {
          ctx.beginPath();
          ctx.arc(p.x, p.y, 1.6, 0, Math.PI * 2);
          ctx.fillStyle = 'rgba(255,255,255,0.17)';
          ctx.fill();
        }
      }
    }

    ctx.font = '10px sans-serif';
    ctx.textAlign = 'center';
    ctx.fillStyle = 'rgba(255,255,255,0.34)';
    for (let ci = 0; ci < clusters.length; ci++) {
      const c = clusters[ci];
      ctx.fillText(c.name, c.cx, c.cy + 42);
    }
    ctx.restore();
  }

  private seasonCount(k: string): number {
    const r: number = this.rev;
    if (r < 0) {
      return 0;
    }
    return seasonLit(this.built, k, starsLit());
  }

  private dust(): number {
    const r: number = this.rev;
    return r < 0 ? 0 : db().stardust;
  }

  private monthText(): string {
    const r: number = this.rev;
    return r < 0 ? '' : ('本月记录 ' + monthCount() + ' 次');
  }

  private litNow(): number {
    const r: number = this.rev;
    return r < 0 ? 0 : starsLit();
  }

  private onCollect(): void {
    vibrate(8);
    const n: number = starsLit();
    if (n >= 88) {
      this.onOpenStory();
      return;
    }
    toast('还差 ' + (88 - n) + ' 颗星，每天第一次记录点亮 1 颗，急不来。');
  }

  @Builder
  seasonCell(c: StarSeason) {
    Column() {
      Text(c.name + '季')
        .fontSize(11.5)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.seasonCount(c.k) >= 22 ? C_RED_INK : '#FFFFFF')
      Text(this.seasonCount(c.k) + ' / 22')
        .fontSize(9)
        .fontColor(C_TXT2)
        .margin({ top: 2 })
    }
    .layoutWeight(1)
    .padding({ top: 8, bottom: 8 })
    .borderRadius(14)
    .backgroundColor('rgba(255,255,255,0.06)')
  }

  build() {
    Scroll() {
      Column() {
        Row() {
          Column() {
            Text('STAR MAP · 88')
              .fontSize(11)
              .fontWeight(FontWeight.Bold)
              .fontColor(C_RED_INK)
              .letterSpacing(1.1)
            Text('星图')
              .fontSize(33)
              .fontWeight(FontWeight.Bolder)
              .fontColor('#FFFFFF')
              .margin({ top: 5 })
          }
          .alignItems(HorizontalAlign.Start)

          Blank()

          Text('✦ ' + this.dust())
            .fontSize(11.5)
            .fontWeight(FontWeight.Medium)
            .fontColor('#C7B2FF')
            .padding({ left: 11, right: 11, top: 5, bottom: 5 })
            .borderRadius(999)
            .backgroundColor('rgba(140,110,255,0.16)')
            .margin({ bottom: 4 })
        }
        .width('100%')
        .alignItems(VerticalAlign.Bottom)
        .margin({ bottom: 16 })

        Stack({ alignContent: Alignment.TopStart }) {
          Column()
            .width('100%')
            .height('70%')
            .radialGradient({ center: ['50%', '0%'], radius: '110%', colors: [['rgba(90,70,220,0.28)', 0], ['rgba(90,70,220,0)', 1]] })
            .hitTestBehavior(HitTestMode.None)
          Column()
            .width('100%')
            .height('55%')
            .position({ x: 0, y: '45%' })
            .radialGradient({ center: ['80%', '100%'], radius: '85%', colors: [['rgba(250,45,72,0.12)', 0], ['rgba(250,45,72,0)', 1]] })
            .hitTestBehavior(HitTestMode.None)

          Column() {
            Row() {
              Row() {
                Text(String(this.litNow()))
                  .fontSize(30)
                  .fontWeight(FontWeight.Bolder)
                  .fontColor(C_RED_INK)
                Text(' / 88')
                  .fontSize(15)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#FFFFFF')
                  .margin({ left: 2 })
                Text('颗星')
                  .fontSize(11)
                  .fontColor(C_TXT2)
                  .margin({ left: 5, bottom: 2 })
              }
              .alignItems(VerticalAlign.Bottom)

              Blank()

              Text(this.monthText())
                .fontSize(11.5)
                .fontColor(C_TXT2)
            }
            .width('100%')
            .alignItems(VerticalAlign.Bottom)
            .margin({ bottom: 4 })

            Canvas(this.ctx)
              .width('100%')
              .aspectRatio(320 / 190)
              .onReady(() => {
                this.ctxReady = true;
                this.draw();
              })

            Row({ space: 7 }) {
              ForEach(this.built.clusters, (c: StarSeason) => {
                this.seasonCell(c)
              }, (c: StarSeason) => 'season-' + c.k)
            }
            .width('100%')
            .margin({ top: 8 })
          }
          .width('100%')
          .padding({ left: 14, right: 14, top: 16, bottom: 14 })
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
        .borderRadius(24)
        .clip(true)
        .backgroundColor(C_CARD)
        .border({ width: 1, color: 'rgba(255,255,255,0.05)' })

        Row({ space: 10 }) {
          Text('COLLECT')
            .fontSize(9.5)
            .fontWeight(FontWeight.Bold)
            .fontColor(C_RED_INK)
            .letterSpacing(1.1)
            .padding({ left: 8, right: 8, top: 3, bottom: 3 })
            .borderRadius(999)
            .backgroundColor('rgba(250,45,72,0.14)')
          Text(this.litNow() >= 88
            ? '已集齐 88 颗星 · 点击阅读《极夜航线》'
            : '集齐四季 88 颗星，解锁短篇《极夜航线》。每天第一次记录点亮 1 颗，不用赶。')
            .fontSize(12.5)
            .fontColor(C_TXT2)
            .lineHeight(20)
            .layoutWeight(1)
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)
        .padding({ left: 15, right: 15, top: 14, bottom: 14 })
        .margin({ top: 14 })
        .borderRadius(20)
        .backgroundColor(C_CARD)
        .border({ width: 1, color: 'rgba(255,255,255,0.05)' })
        .onClick(() => this.onCollect())
      }
      .width('100%')
      .padding({ left: 18, right: 18, top: 18, bottom: 30 })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('100%')
    .align(Alignment.Top)
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
    .onAppear(() => {
      this.built = buildStarMap();
      this.draw();
    })
  }
}
