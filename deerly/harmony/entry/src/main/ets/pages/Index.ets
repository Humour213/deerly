import { common, Configuration, ConfigurationConstant } from '@kit.AbilityKit';
import { BusinessError, pasteboard } from '@kit.BasicServicesKit';
import { display, window } from '@kit.ArkUI';
import { HdsTabs, HdsTabsController, HdsTabsFloatingStyle, hdsMaterial } from '@kit.UIDesignKit';
import { picker, fileIo as fs } from '@kit.CoreFileKit';
import {Achievement, DISCLAIMER, Entry, REPO_URL, FREQ_REF_SOURCE, FREQUENCY_SOURCE, GENDER_OPTIONS, SHEET_IN_MS, SHEET_OUT_MS, SiteStat, achievementSymbol, bindUi, consumePendingOpenRecord, db, dropImg, encodeDb, findEntryIndex, haptic, hash, importDb, infiniteDust, initStore, isDay, launchExternalApp, lockEnabled, pad, parseDb, readAutoBackup, readAutoBackupPrev, saveAsync, siteAppId, siteAppName, siteLabel, siteStats, skinById, slideCurve, syncAchievements, toast, vibrate, accent, accentA, accentInk, accentSoft, palette, cCard, cShadow, cTxt, cTxt2, cTxtA, cOverlay, pressScale, pressCurve, applyAppColorMode, refreshSystemDark, setSystemDark} from '../common/Data';
import { OnboardView } from '../view/OnboardView';
import { LockView } from '../view/LockView';
import { HomeView } from '../view/HomeView';
import { LogView } from '../view/LogView';
import { SitesView } from '../view/SitesView';
import { MeView } from '../view/MeView';
import { RecordSheet } from '../view/RecordSheet';
import { ResultSheet } from '../view/ResultSheet';
import { DaySheet } from '../view/DaySheet';
import { SkinsSheet } from '../view/SkinsSheet';
import { ReportSheet } from '../view/ReportSheet';
import { AchievementsSheet } from '../view/AchievementsSheet';
import { curves, KeyboardAvoidMode, SymbolGlyphModifier } from '@kit.ArkUI';
import { TextSheet } from '../view/TextSheet';
import { webview } from '@kit.ArkWeb';
import { BgLayer } from '../view/Bg';
import { ChallengesSheet, DestinationsSheet, GallerySheet, GrowthSheet } from '../view/CollectionSheets';
import { AddSiteSheet } from '../view/AddSiteSheet';
import { TrashSheet } from '../view/TrashSheet';
import { TripSheet } from '../view/TripSheet';
import { DataSheet } from '../view/DataSheet';
import { PrivacySheet } from '../view/PrivacySheet';
import { GenderSheet, AvatarSheet } from '../view/ProfileSheets';

/** 半窗转场：遮罩淡入淡出、面板自下而上滑入 / 滑出，由节点挂载与卸载自动触发。 */
function sheetPanelTransition(): TransitionEffect {
  return TransitionEffect.asymmetric(
    TransitionEffect.opacity(0)
      .combine(TransitionEffect.translate({ y: 36 }))
      .animation({ duration: SHEET_IN_MS, curve: slideCurve() }),
    TransitionEffect.opacity(0)
      .combine(TransitionEffect.translate({ y: 36 }))
      .animation({ duration: SHEET_OUT_MS, curve: slideCurve() })
  );
}

function sheetMaskTransition(): TransitionEffect {
  return TransitionEffect.asymmetric(
    TransitionEffect.OPACITY.animation({ duration: SHEET_IN_MS, curve: slideCurve() }),
    TransitionEffect.OPACITY.animation({ duration: SHEET_OUT_MS, curve: slideCurve() })
  );
}

@Entry
@Component
struct Index {
  @StorageLink('rev') @Watch('onRev') rev: number = 0;
  @StorageLink('toastMsg') toastText: string = '';
  @StorageLink('toastSeq') @Watch('onToast') toastSeq: number = 0;
  @StorageLink('safeTop') safeTop: number = 0;
  @StorageLink('safeBottom') safeBottom: number = 0;
  @StorageLink('kbHeight') kbHeight: number = 0;
  @State ready: boolean = false;
  @State stage: string = 'onboard';
  @State tab: string = 'home';
  @State ov: string = '';
  @State txIn: boolean = false;
  @State toastShow: boolean = false;
  @State achShow: boolean = false;
  @State achName: string = '';
  @State achCond: string = '';
  @State achIcon: string = 'star';
  private achQueue: Achievement[] = [];
  private achTimer: number = -1;
  @State mainIn: boolean = false;
  // Dock 背板蒙层只跟随白天/黑夜切换：单独用一个状态，避免每次 save() 后 rev 变化都重设
  // barFloatingStyle 触发 HDS 悬浮栏重新定位动画（表现为点开关时 Dock 从顶部闪到底部）。
  @State dockDay: boolean = false;
  private tabsController: HdsTabsController = new HdsTabsController();
  private toastTimer: number = -1;
  @State resId: string = '';
  @State resMode: string = 'new';
  @State resLit: boolean = false;
  @State resDust: number = 0;
  @State dayKeyStr: string = '';
  @State txOpen: boolean = false;
  @State txKicker: string = 'INFO';
  @State txTitle: string = '';
  @State txBody: string = '';
  @State txNote: string = '';
  @State txIcon: Resource | null = null;
  @State txSites: SiteStat[] = [];
  @State txExport: string = '';
  @State txInput: boolean = false;
  @State txInputValue: string = '';
  @State txNumeric: boolean = false;
  @State txMax: number = 8;
  @State txOkLabel: string = '知道了';
  @State txShowCancel: boolean = false;
  @State txCancelLabel: string = '再想想';
  @State txLink: string = '';
  @State addSiteOpen: boolean = false;
  @State addSiteIn: boolean = false;
  @State editSiteKey: string = '';
  @State webOpen: boolean = false;
  @State webIn: boolean = false;
  @State webCloseDown: boolean = false;
  @State webQuickDown: boolean = false;
  @State webRetryDown: boolean = false;
  @State webFailed: boolean = false;
  @State webUrl: string = '';
  @State webTitle: string = '';
  @State webSub: string = '';
  @State tripSite: string = '';
  @State tripMs: number = 0;
  @State recInitSite: string = '';
  @State recInitDur: number = 0;
  @State recInitUrl: string = '';
  @State recFixedDur: boolean = false;
  @State recEditId: string = '';
  private webSite: string = '';
  private webAt: number = 0;
  private webCurUrl: string = '';
  private webLoaded: boolean = false;
  // 本次网页会话内已经通过快捷起飞记过一笔：退出网页时不再问「鹿了没」。
  private webRecorded: boolean = false;
  private recFromWeb: boolean = false;
  private tripUrl: string = '';
  private passAfterEnable: boolean = false;
  private pendingJumpSite: string = '';
  // 仅跳转外部软件（不回开网站）时也保持登录态，返回后不要求重新验证。
  private pendingExternalOnly: boolean = false;
  private pendingJumpAt: number = 0;
  private webCtrl: webview.WebviewController = new webview.WebviewController();
  private txAction: string = 'none';
  private txArg: string = '';
  private passTmp: string = '';
  private txSeq: number = 0;
  private addSiteSeq: number = 0;
  private ctx: common.UIAbilityContext | undefined = undefined;
  private envId: number = -1;
  private tabNames: string[] = ['home', 'log', 'sites', 'me'];

  aboutToAppear(): void {
    const ui = this.getUIContext();
    const host = ui.getHostContext();
    if (host) {
      this.ctx = host as common.UIAbilityContext;
      bindUi(ui, this.ctx);
    }
    try {
      // 由自己按键盘避让区高度收底，避免系统只顶起输入框而把底部弹层其他内容留在键盘后。
      ui.setKeyboardAvoidMode(KeyboardAvoidMode.NONE);
    } catch (err) {
    }
    try {
      const d = display.getDefaultDisplaySync();
      AppStorage.setOrCreate('winW', ui.px2vp(d.width));
      AppStorage.setOrCreate('winH', ui.px2vp(d.height));
    } catch (err) {
    }
    this.listenEnvironment();
    this.applySafeArea();
    this.boot();
  }

  /** 系统深浅色变化：仅「跟随系统」模式下跟随切换。 */
  private listenEnvironment(): void {
    const c = this.ctx;
    if (!c) {
      return;
    }
    try {
      this.envId = c.getApplicationContext().on('environment', {
        onConfigurationUpdated: (config: Configuration) => {
          setSystemDark(config.colorMode === ConfigurationConstant.ColorMode.COLOR_MODE_DARK);
        },
        onMemoryLevel: () => {
        }
      });
    } catch (err) {
    }
  }

  private async applySafeArea(): Promise<void> {
    const c = this.ctx;
    if (!c) {
      return;
    }
    try {
      const win = await window.getLastWindow(c);
      const ui = this.getUIContext();
      const apply = (area: window.AvoidArea): void => {
        AppStorage.setOrCreate('safeTop', ui.px2vp(area.topRect.height));
        AppStorage.setOrCreate('safeBottom', ui.px2vp(area.bottomRect.height));
      };
      apply(win.getWindowAvoidArea(window.AvoidAreaType.TYPE_SYSTEM));
      const applyKb = (area: window.AvoidArea): void => {
        AppStorage.setOrCreate('kbHeight', ui.px2vp(area.bottomRect.height));
      };
      applyKb(win.getWindowAvoidArea(window.AvoidAreaType.TYPE_KEYBOARD));
      win.on('avoidAreaChange', (data) => {
        if (data.type === window.AvoidAreaType.TYPE_SYSTEM) {
          apply(data.area);
        } else if (data.type === window.AvoidAreaType.TYPE_KEYBOARD) {
          applyKb(data.area);
        }
      });
    } catch (err) {
    }
  }

  private async boot(): Promise<void> {
    const c = this.ctx;
    if (c) {
      await initStore(c);
    }
    // 显示模式：先按系统当前深浅色校准一次，再把应用级深浅色交回给系统或按固定模式强制。
    refreshSystemDark();
    applyAppColorMode();
    this.dockDay = isDay();
    this.stage = db().onboarded ? (lockEnabled() ? 'lock' : 'main') : 'onboard';
    this.ready = true;
    if (this.stage === 'main') {
      // 未开启口令时冷启动直接进主界面：必须走 enterMain 播放入场动画（mainIn 置 true），
      // 否则 HdsTabs 的 opacity 会停在 0，表现为白屏但可点击。
      this.enterMain();
    }
  }

  onToast(): void {
    if (this.toastTimer >= 0) {
      clearTimeout(this.toastTimer);
      this.toastTimer = -1;
    }
    this.toastShow = true;
    this.toastTimer = setTimeout(() => {
      this.toastShow = false;
      this.toastTimer = -1;
    }, 2200);
  }

  // 每次数据变更后检查是否有新解锁的成就；首次只建立基线，不补弹旧成就。
  onRev(): void {
    this.dockDay = isDay();
    const fresh: Achievement[] = syncAchievements();
    if (fresh.length > 0) {
      for (let i = 0; i < fresh.length; i++) {
        this.achQueue.push(fresh[i]);
      }
      saveAsync();
      if (!this.achShow) {
        this.nextAch();
      }
    }
  }

  private nextAch(): void {
    if (this.achTimer >= 0) {
      clearTimeout(this.achTimer);
      this.achTimer = -1;
    }
    if (this.achQueue.length === 0) {
      this.achShow = false;
      return;
    }
    const a: Achievement | undefined = this.achQueue.shift();
    if (!a) {
      this.achShow = false;
      return;
    }
    this.achName = a.name;
    this.achCond = a.condition;
    this.achIcon = a.icon;
    this.achShow = true;
    // 成就弹出时伴随强震动（三连重震，与安卓 AchBanner 对齐）。
    haptic('achieve');
    this.achTimer = setTimeout(() => {
      this.achShow = false;
      this.achTimer = setTimeout(() => {
        this.nextAch();
      }, SHEET_OUT_MS + 40);
    }, 2800);
  }

  @Builder
  achLayer() {
    Stack({ alignContent: Alignment.Top }) {
      Row({ space: 12 }) {
        Stack() {
          SymbolGlyph(achievementSymbol(this.achIcon))
            .fontSize(20)
            .fontColor([accentInk(this.rev)])
        }
        .width(42)
        .height(42)
        .borderRadius(14)
        .backgroundColor(accentA(0.16, this.rev))
        .border({ width: 1, color: accentA(0.30, this.rev) })

        Column() {
          Text('ACHIEVEMENT UNLOCKED · 成就达成')
            .fontSize(9.5)
            .fontWeight(FontWeight.Bold)
            .fontColor(accentInk(this.rev))
            .letterSpacing(0.8)
            .maxLines(1)
          Text(this.achName)
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor(cTxt(this.rev))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .margin({ top: 2 })
          Text(this.achCond)
            .fontSize(11)
            .fontColor(cTxt2(this.rev))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .margin({ top: 1 })
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
      }
      .width('88%')
      .padding({ left: 14, right: 16, top: 12, bottom: 12 })
      .borderRadius(22)
      .backgroundColor(cCard(this.rev))
      .linearGradient({ angle: 135, colors: [[accentA(0.20, this.rev), 0], [accentA(0.0, this.rev), 1]] })
      .border({ width: 1, color: accentA(0.38, this.rev) })
      .backdropBlur(22)
      .shadow({ radius: 22, color: cShadow(0.55, this.rev), offsetY: 12 })
      .margin({ top: this.safeTop + 8 })
      .opacity(this.achShow ? 1 : 0)
      .translate({ y: this.achShow ? 0 : -150 })
      .scale({ x: this.achShow ? 1 : 0.94, y: this.achShow ? 1 : 0.94 })
      .animation({ duration: SHEET_IN_MS, curve: slideCurve() })
    }
    .width('100%')
    .height('100%')
    .hitTestBehavior(HitTestMode.None)
    .zIndex(62)
  }

  /**
   * 切换到指定半窗：直接换状态，旧半窗的退场与新半窗的入场都由各自节点的 transition 播放，
   * 不再需要「先等旧的收回、再等一帧、再 animateTo」的定时器编排。
   */
  private swapOv(name: string, before: () => void): void {
    before();
    this.ov = name;
  }

  private openOv(name: string): void {
    this.swapOv(name, () => {
      if (name === 'record') {
        this.recInitSite = '';
        this.recInitDur = 0;
        this.recInitUrl = '';
        this.recFixedDur = false;
        this.recFromWeb = false;
        this.recEditId = '';
      }
    });
  }

  private closeOv(): void {
    if (this.ov === '') {
      return;
    }
    this.ov = '';
    this.recInitSite = '';
    this.recInitDur = 0;
    this.recInitUrl = '';
    this.recFixedDur = false;
    this.recFromWeb = false;
    this.recEditId = '';
    this.tripSite = '';
    this.tripUrl = '';
  }

  private closeOvNow(): void {
    this.closeOv();
  }

  private openTx(): void {
    const s: number = ++this.txSeq;
    this.txIn = false;
    this.txOpen = true;
    setTimeout(() => {
      if (this.txSeq !== s) {
        return;
      }
      this.getUIContext().animateTo({ duration: SHEET_IN_MS, curve: slideCurve() }, () => {
        this.txIn = true;
      });
    }, 16);
  }

  private closeTx(): void {
    if (!this.txOpen) {
      return;
    }
    const s: number = ++this.txSeq;
    this.getUIContext().animateTo({ duration: SHEET_OUT_MS, curve: slideCurve(), onFinish: () => {
      if (this.txSeq !== s) {
        return;
      }
      this.txOpen = false;
      this.txIn = false;
    } }, () => {
      this.txIn = false;
    });
  }

  private closeTxNow(): void {
    this.txSeq++;
    this.txIn = false;
    this.txOpen = false;
  }

  private goTab(name: string): void {
    const index: number = this.tabNames.indexOf(name);
    if (index < 0 || this.tab === name) {
      return;
    }
    this.tab = name;
    this.tabsController.changeIndex(index);
  }

  private onTabChange(index: number): void {
    if (index < 0 || index >= this.tabNames.length) {
      return;
    }
    const name: string = this.tabNames[index];
    if (name !== this.tab) {
      this.tab = name;
    }
  }

  private enterMain(): void {
    this.tab = 'home';
    this.tabsController.changeIndex(0);
    this.stage = 'main';
    this.mainIn = false;
    setTimeout(() => {
      this.getUIContext().animateTo({ duration: SHEET_IN_MS, curve: slideCurve() }, () => {
        this.mainIn = true;
      });
    }, 16);
    setTimeout(() => this.resumePendingJump(), SHEET_IN_MS + 20);
    // 桌面小组件「记一笔」：解锁进入主界面后自动打开记录面板。
    if (consumePendingOpenRecord()) {
      setTimeout(() => {
        this.openOv('record');
      }, 420);
    }
  }

  onPageShow(): void {
    this.pendingExternalOnly = false;
    // 回到前台时再校准一次系统深浅色：后台期间系统主题可能已变化。
    refreshSystemDark();
    // 兜底：未开启口令 / 从外部应用返回时 stage 仍是 main，若 mainIn 被置回 false，
    // HdsTabs 透明度会停在 0（只剩背景板，可点但看不见），这里补一次淡入。
    if (this.stage === 'main' && !this.mainIn) {
      setTimeout(() => {
        if (this.stage === 'main' && !this.mainIn) {
          this.getUIContext().animateTo({ duration: SHEET_IN_MS, curve: slideCurve() }, () => {
            this.mainIn = true;
          });
        }
      }, 16);
    }
    if (this.stage !== 'lock') {
      this.resumePendingJump();
      // 已在主界面时从小组件唤起，直接打开记录面板。
      if (consumePendingOpenRecord()) {
        this.openOv('record');
      }
    }
  }

  onPageHide(): void {
    // 应用内跳转外部软件期间保持登录态，返回后不要求重新验证口令。
    if (this.pendingJumpSite !== '' || this.pendingExternalOnly) {
      return;
    }
    if (db().onboarded && this.ov !== 'result') {
      this.closeTxNow();
      this.closeOvNow();
      this.addSiteOpen = false;
      this.addSiteIn = false;
      this.editSiteKey = '';
      this.webOpen = false;
      this.webIn = false;
      this.webSite = '';
      this.webAt = 0;
      this.webCurUrl = '';
      this.webLoaded = false;
      this.webRecorded = false;
      this.webFailed = false;
      this.tripSite = '';
      this.tripUrl = '';
      this.recInitSite = '';
      this.recInitDur = 0;
      this.recInitUrl = '';
      this.recFixedDur = false;
      this.recFromWeb = false;
      if (lockEnabled()) {
        // 只有确实要切到锁屏时才隐藏主界面；关闭口令后保持 mainIn 不变，返回前台正常显示。
        this.mainIn = false;
        this.stage = 'lock';
      }
    }
  }

  private showAddSite(): void {
    const s: number = ++this.addSiteSeq;
    this.addSiteOpen = true;
    this.addSiteIn = false;
    setTimeout(() => {
      if (this.addSiteSeq !== s) {
        return;
      }
      this.getUIContext().animateTo({ duration: SHEET_IN_MS, curve: slideCurve() }, () => {
        this.addSiteIn = true;
      });
    }, 16);
  }

  private openAddSite(): void {
    this.editSiteKey = '';
    this.showAddSite();
  }

  private openEditSite(site: string): void {
    if (site === '') {
      return;
    }
    this.editSiteKey = site;
    this.showAddSite();
  }

  // 添加 / 编辑路线半窗统一收回：×、遮罩、保存、返回键都走这里，动画一致。
  private closeAddSite(): void {
    if (!this.addSiteOpen) {
      return;
    }
    const s: number = ++this.addSiteSeq;
    this.getUIContext().animateTo({ duration: SHEET_OUT_MS, curve: slideCurve(), onFinish: () => {
      if (this.addSiteSeq !== s) {
        return;
      }
      this.addSiteOpen = false;
      this.addSiteIn = false;
      this.editSiteKey = '';
    } }, () => {
      this.addSiteIn = false;
    });
  }

  private openWeb(url: string, title: string, sub: string): void {
    this.webUrl = url;
    this.webTitle = title;
    this.webSub = sub;
    this.webSite = url.replace(/^https?:\/\//, '').split('/')[0];
    this.webCurUrl = url;
    this.webLoaded = false;
    this.webRecorded = false;
    this.webFailed = false;
    this.webAt = Date.now();
    this.webIn = false;
    this.webOpen = true;
    setTimeout(() => {
      this.getUIContext().animateTo({ duration: SHEET_IN_MS, curve: slideCurve() }, () => {
        this.webIn = true;
      });
    }, 16);
  }

  // 打开路线：若配置了跳转软件，先拉起该软件，返回应用后再打开网站。
  private openSiteWithApp(site: string, title: string, sub: string): void {
    const appId: string = siteAppId(site);
    if (appId === '') {
      this.openWeb('https://' + site, title, sub);
      return;
    }
    // 必须在拉起外部应用之前置位，避免 onPageHide 先于 launchExternalApp 的 Promise 回调触发而导致重新上锁。
    this.pendingJumpSite = site;
    this.pendingJumpAt = Date.now();
    launchExternalApp(appId, site).then((ok: boolean) => {
      if (ok) {
        toast('先打开' + (siteAppName(site) || '跳转软件') + '，返回后继续打开网站');
      } else {
        this.pendingJumpSite = '';
        toast('没有找到这个软件，可改用系统选择或 scheme 链接；先打开网站');
        this.openWeb('https://' + site, title, sub);
      }
    });
  }

  private launchSiteApp(site: string): void {
    const appId: string = siteAppId(site);
    if (appId === '') {
      return;
    }
    this.pendingExternalOnly = true;
    launchExternalApp(appId, site).then((ok: boolean) => {
      if (!ok) {
        this.pendingExternalOnly = false;
        toast('没有找到这个软件');
      }
    });
  }

  private resumePendingJump(): void {
    const site: string = this.pendingJumpSite;
    if (site === '') {
      return;
    }
    this.pendingJumpSite = '';
    if (Date.now() - this.pendingJumpAt > 10 * 60 * 1000) {
      return;
    }
    setTimeout(() => {
      this.openWeb('https://' + site, siteLabel(site), site);
    }, 280);
  }

  private closeWeb(): void {
    if (!this.webOpen) {
      return;
    }
    const site: string = this.webSite;
    const pageUrl: string = this.webCurUrl !== '' ? this.webCurUrl : this.webUrl;
    const ms: number = this.webAt > 0 ? Math.max(0, Date.now() - this.webAt) : 0;
    // 网页根本没加载出来，或本次已经用快捷起飞记过一笔：退出时不再问「鹿了没」。
    const askTrip: boolean = site !== '' && this.webLoaded && !this.webRecorded;
    this.webSite = '';
    this.webAt = 0;
    this.webCurUrl = '';
    this.webLoaded = false;
    this.webRecorded = false;
    this.getUIContext().animateTo({ duration: SHEET_OUT_MS, curve: slideCurve(), onFinish: () => {
      this.webOpen = false;
      this.webIn = false;
      this.webUrl = '';
      this.webFailed = false;
      if (askTrip) {
        this.tripSite = site;
        this.tripUrl = pageUrl;
        this.tripMs = ms;
        this.openOv('trip');
      }
    } }, () => {
      this.webIn = false;
    });
  }

  // 应用内网页右上角飞机按钮：在网页上方直接弹出记录面板并预填当前页面网址与停留时长（时长固定不可改），不关闭网页。
  private quickRecordFromWeb(): void {
    if (!this.webOpen || this.webSite === '') {
      return;
    }
    let pageUrl: string = this.webUrl;
    try {
      const cur: string = this.webCtrl.getUrl();
      if (cur && cur !== '') {
        pageUrl = cur;
        this.webCurUrl = cur;
      }
    } catch (err) {
      pageUrl = this.webCurUrl !== '' ? this.webCurUrl : this.webUrl;
    }
    const site: string = this.webSite;
    const ms: number = this.webAt > 0 ? Math.max(0, Date.now() - this.webAt) : 0;
    this.swapOv('record', () => {
      this.recInitSite = site;
      this.recInitUrl = pageUrl;
      this.recInitDur = ms;
      this.recEditId = '';
      this.recFixedDur = true;
      this.recFromWeb = true;
    });
  }

  // 网页加载失败后的「重新加载」：重新请求当前地址（没有则回到最初进入的地址）。
  private reloadWeb(): void {
    const target: string = this.webCurUrl !== '' ? this.webCurUrl : this.webUrl;
    this.webFailed = false;
    if (target === '') {
      return;
    }
    try {
      this.webCtrl.loadUrl(target);
    } catch (err) {
      try {
        this.webCtrl.refresh();
      } catch (e) {
      }
    }
  }

  onBackPress(): boolean {
    // 半窗叠在网页上时，返回键先关半窗，再处理网页历史。
    if (this.ov !== '') {
      this.closeOv();
      return true;
    }
    if (this.addSiteOpen) {
      this.closeAddSite();
      return true;
    }
    if (this.txOpen) {
      this.closeTx();
      return true;
    }
    if (this.webOpen) {
      try {
        if (this.webCtrl.accessBackward()) {
          this.webCtrl.backward();
          return true;
        }
      } catch (err) {
      }
      this.closeWeb();
      return true;
    }
    if (this.stage === 'main' && this.tab !== 'home') {
      this.goTab('home');
      return true;
    }
    return false;
  }

  private openResult(id: string, mode: string, lit: boolean, dust: number): void {
    this.swapOv('result', () => {
      this.resId = id;
      this.resMode = mode;
      this.resLit = lit;
      this.resDust = dust;
    });
  }

  private openLastPass(): void {
    if (db().entries.length === 0) {
      this.openOv('record');
      return;
    }
    const last = db().entries[db().entries.length - 1];
    this.openResult(last.id, 'review', false, 0);
  }

  private openRecEdit(id: string): void {
    if (findEntryIndex(id) < 0) {
      toast('记录不存在');
      return;
    }
    this.swapOv('record', () => {
      this.recInitSite = '';
      this.recInitDur = 0;
      this.recInitUrl = '';
      this.recFixedDur = false;
      this.recFromWeb = false;
      this.recEditId = id;
    });
  }

  private onRecordSaved(idx: number, lit: boolean, dust: number): void {
    // 网页快捷起飞保存成功后，退出网页时不再询问「鹿了没」。
    if (this.recFromWeb) {
      this.webRecorded = true;
    }
    if (this.recEditId !== '') {
      this.closeOv();
      haptic('success');
      toast('已保存');
      return;
    }
    const list = db().entries;
    if (idx < 0 || idx >= list.length) {
      this.closeOv();
      return;
    }
    // 直接换到登机牌半窗（内部会先收回记录半窗，再弹出登机牌）。
    this.openResult(list[idx].id, 'new', lit, dust);
  }

  private openDay(k: string): void {
    this.dayKeyStr = k;
    this.openOv('day');
  }

  private openDayEntry(id: string): void {
    if (findEntryIndex(id) < 0) {
      return;
    }
    this.openResult(id, 'review', false, 0);
  }

  private confirmBuy(id: string, name: string, price: number): void {
    this.openConfirm('换上 ' + name + '？', '', '兑换并换上', 'buy', id);
  }

  private resetText(): void {
    this.txBody = '';
    this.txNote = '';
    this.txIcon = null;
    this.txSites = [];
    this.txExport = '';
    this.txInput = false;
    this.txInputValue = '';
    this.txNumeric = false;
    this.txMax = 8;
    this.txOkLabel = '知道了';
    this.txShowCancel = false;
    this.txCancelLabel = '再想想';
    this.txLink = '';
    this.txAction = 'none';
    this.txArg = '';
  }

  private openText(kicker: string, title: string, body: string, okLabel: string, icon: Resource | null = null, link: string = ''): void {
    this.resetText();
    this.txKicker = kicker;
    this.txTitle = title;
    this.txBody = body;
    this.txOkLabel = okLabel;
    this.txIcon = icon;
    this.txLink = link;
    this.openTx();
  }

  private openConfirm(title: string, msg: string, okLabel: string, action: string, arg: string): void {
    haptic('warn');
    this.resetText();
    this.txKicker = 'CONFIRM';
    this.txTitle = title;
    this.txBody = msg;
    this.txOkLabel = okLabel;
    this.txShowCancel = true;
    this.txCancelLabel = '再想想';
    this.txAction = action;
    this.txArg = arg;
    this.openTx();
  }

  private openInput(kicker: string, title: string, note: string, value: string, numeric: boolean, max: number, action: string): void {
    this.resetText();
    this.txKicker = kicker;
    this.txTitle = title;
    this.txNote = note;
    this.txInput = true;
    this.txInputValue = value;
    this.txNumeric = numeric;
    this.txMax = max;
    this.txOkLabel = '保存';
    this.txShowCancel = true;
    this.txCancelLabel = '取消';
    this.txAction = action;
    this.openTx();
  }

  private openSites(): void {
    const st: SiteStat[] = siteStats();
    if (st.length === 0) {
      this.openText('SITES', '起飞路线', '', '知道了', $r('sys.symbol.compass'));
      return;
    }
    this.resetText();
    this.txKicker = 'SITES';
    this.txTitle = '起飞路线';
    this.txSites = st;
    this.openTx();
  }

  private openExport(): void {
    this.resetText();
    this.txKicker = 'EXPORT';
    this.txTitle = '导出数据';
    this.txNote = '';
    this.txExport = JSON.stringify(db(), null, 2);
    this.txOkLabel = '复制全部';
    this.txShowCancel = true;
    this.txCancelLabel = '关闭';
    this.txAction = 'copy';
    this.openTx();
  }

  private copyExport(): void {
    try {
      const data = pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, this.txExport);
      pasteboard.getSystemPasteboard().setDataSync(data);
      toast('已复制');
    } catch (err) {
      const e = err as BusinessError;
      toast('复制失败，请长按全选复制');
    }
    this.closeTx();
  }

  // ---- 备份 / 恢复：系统文件选择器 + 本机自动备份 ----
  private pendingImportRaw: string = '';

  private backupHost(): common.UIAbilityContext | undefined {
    try {
      return this.getUIContext().getHostContext() as common.UIAbilityContext;
    } catch (err) {
      return undefined;
    }
  }

  private async exportToFile(): Promise<void> {
    const host = this.backupHost();
    if (!host) {
      toast('导出失败，请重试');
      return;
    }
    try {
      const p = new picker.DocumentViewPicker(host);
      const opts = new picker.DocumentSaveOptions();
      const d = new Date();
      const ts = d.getFullYear() + '' + pad(d.getMonth() + 1) + pad(d.getDate()) + '-' + pad(d.getHours()) + pad(d.getMinutes());
      opts.newFileNames = ['deerly-backup-' + ts + '.json'];
      const uris: string[] = await p.save(opts);
      if (!uris || uris.length === 0) {
        return;
      }
      const f = fs.openSync(uris[0], fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE | fs.OpenMode.TRUNC);
      try {
        fs.writeSync(f.fd, encodeDb());
      } finally {
        fs.closeSync(f);
      }
      toast('已导出到文件');
    } catch (err) {
      toast('导出失败，请重试');
    }
  }

  private async importFromFile(): Promise<void> {
    const host = this.backupHost();
    if (!host) {
      toast('读取文件失败');
      return;
    }
    try {
      const p = new picker.DocumentViewPicker(host);
      const opts = new picker.DocumentSelectOptions();
      opts.maxSelectNumber = 1;
      const uris: string[] = await p.select(opts);
      if (!uris || uris.length === 0) {
        return;
      }
      const raw: string = fs.readTextSync(uris[0]);
      if (!parseDb(raw)) {
        toast('备份文件无效');
        return;
      }
      this.pendingImportRaw = raw;
      this.openConfirm('从文件恢复？', '将覆盖当前全部记录、路线与设置，此操作不可撤销。', '恢复并覆盖', 'import', '');
    } catch (err) {
      toast('读取文件失败');
    }
  }

  private restoreAutoBackup(): void {
    let raw: string = readAutoBackup();
    if (raw === '') {
      raw = readAutoBackupPrev();
    }
    if (raw === '') {
      toast('本机还没有自动备份');
      return;
    }
    if (!parseDb(raw)) {
      toast('自动备份已损坏');
      return;
    }
    this.pendingImportRaw = raw;
    this.openConfirm('恢复自动备份？', '将覆盖当前全部数据，使用最近一次保存时的自动备份。', '恢复并覆盖', 'import', '');
  }

  private async onTxOk(v: string): Promise<void> {
    const act: string = this.txAction;
    const arg: string = this.txArg;
    const val: string = String(v || '').trim();
    if (act === 'none') {
      this.closeTx();
      return;
    }
    if (act === 'copy') {
      this.copyExport();
      return;
    }
    if (act === 'del') {
      const di: number = findEntryIndex(arg);
      if (di < 0) {
        this.closeTx();
        toast('记录已不存在');
        return;
      }
      const removed: Entry = db().entries[di];
      db().entries = db().entries.filter((x) => x.id !== arg);
      const ok: boolean = await saveAsync();
      if (!ok) {
        db().entries.splice(di, 0, removed);
        this.closeTx();
        toast('删除失败，请重试');
        return;
      }
      dropImg(removed.img);
      haptic('delete');
      this.closeTx();
      toast('已删除');
      return;
    }
    if (act === 'wipe') {
      const backup: Entry[] = db().entries.slice();
      const dust: number = db().stardust;
      const fDate: string = db().fortuneDate;
      const fIdx: number = db().fortuneIdx;
      db().entries = [];
      db().stardust = 0;
      db().fortuneDate = '';
      db().fortuneIdx = -1;
      const ok: boolean = await saveAsync();
      if (!ok) {
        db().entries = backup;
        db().stardust = dust;
        db().fortuneDate = fDate;
        db().fortuneIdx = fIdx;
        this.closeTx();
        toast('清空失败，请重试');
        return;
      }
      for (let i = 0; i < backup.length; i++) {
        dropImg(backup[i].img);
      }
      this.closeTx();
      this.closeOv();
      toast('已清空');
      return;
    }
    if (act === 'import') {
      const raw: string = this.pendingImportRaw;
      this.pendingImportRaw = '';
      if (raw === '') {
        this.closeTx();
        toast('没有可恢复的内容');
        return;
      }
      const ok: boolean = await importDb(raw);
      this.closeTx();
      if (ok) {
        this.closeOv();
      }
      toast(ok ? '已恢复备份' : '恢复失败，数据未改动');
      return;
    }
    if (act === 'buy') {
      const s = skinById(arg);
      if (infiniteDust() || db().stardust >= s.price) {
        if (!infiniteDust()) {
          db().stardust -= s.price;
        }
        if (db().owned.indexOf(s.id) < 0) {
          db().owned.push(s.id);
        }
        db().skin = s.id;
        if (await saveAsync()) {
          toast(infiniteDust() ? ('已换上 ' + s.name + ' · 无限星尘') : ('已换上 ' + s.name));
        } else {
          toast('保存失败，请重试');
        }
      }
      this.closeTx();
      return;
    }
    if (act === 'name') {
      const prev: string = db().profile.name;
      db().profile.name = val || '机长';
      if (await saveAsync()) {
        this.closeTx();
        toast('已更新昵称');
      } else {
        db().profile.name = prev;
        toast('保存失败，请重试');
      }
      return;
    }
    if (act === 'age') {
      const prevAge: number = db().profile.age;
      if (val === '') {
        db().profile.age = 0;
        if (await saveAsync()) {
          this.closeTx();
          toast('已清除年龄');
        } else {
          db().profile.age = prevAge;
          toast('保存失败，请重试');
        }
        return;
      }
      const n: number = parseInt(val, 10);
      if (!(n >= 18 && n <= 99)) {
        toast('请输入 18–99 的年龄');
        return;
      }
      db().profile.age = n;
      if (await saveAsync()) {
        this.closeTx();
        toast('已更新年龄');
      } else {
        db().profile.age = prevAge;
        toast('保存失败，请重试');
      }
      return;
    }
    if (act === 'gender') {
      const g: string = (val || '').trim();
      if (g && GENDER_OPTIONS.indexOf(g) < 0) {
        toast('可选：' + GENDER_OPTIONS.join(' / '));
        return;
      }
      const prev: string = db().profile.gender;
      db().profile.gender = g;
      if (await saveAsync()) {
        this.closeTx();
        toast(g ? '已更新性别' : '已清除性别');
      } else {
        db().profile.gender = prev;
        toast('保存失败，请重试');
      }
      return;
    }
    if (act === 'passOld') {
      this.closeTx();
      if (hash(val) !== db().profile.pass) {
        toast('当前口令不对');
        return;
      }
      setTimeout(() => {
        this.openInput('PASSCODE', '设一个新口令', '', '', true, 4, 'passNew');
      }, SHEET_OUT_MS + 60);
      return;
    }
    if (act === 'passNew') {
      this.closeTx();
      if (!/^\d{4}$/.test(val)) {
        toast('口令须为 4 位数字');
        return;
      }
      this.passTmp = val;
      setTimeout(() => {
        this.openInput('PASSCODE', '再输一次', '', '', true, 4, 'passAgain');
      }, SHEET_OUT_MS + 60);
      return;
    }
    if (act === 'passAgain') {
      this.closeTx();
      if (val !== this.passTmp) {
        toast('两次不一致');
        return;
      }
      const prev: string = db().profile.pass;
      const prevOn: boolean = db().profile.passOn;
      const enable: boolean = this.passAfterEnable;
      db().profile.pass = hash(val);
      if (enable) {
        db().profile.passOn = true;
      }
      if (await saveAsync()) {
        this.passTmp = '';
        this.passAfterEnable = false;
        haptic('success');
        toast(enable ? '口令已开启' : '口令已修改');
      } else {
        db().profile.pass = prev;
        db().profile.passOn = prevOn;
        toast('保存失败，请重试');
      }
      return;
    }
    this.closeTx();
  }

  @Builder
  homePage() {
    Column() {
      HomeView({
        onRecord: () => {
          vibrate(14);
          this.openOv('record');
        },
        onGrowth: () => this.openOv('growth'),
        onGallery: () => this.openOv('gallery'),
        onDestinations: () => this.openOv('destinations'),
        onChallenges: () => this.openOv('challenges'),
        onAch: () => this.openOv('achievements')
      })
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  logPage() {
    Column() {
      LogView({
        onOpenPass: (id: string) => this.openResult(id, 'review', false, 0),
        onOpenDay: (k: string) => this.openDay(k),
        onDelete: (id: string) => this.openConfirm('删除这条记录？', '', '删除', 'del', id),
        onEditEntry: (id: string) => this.openRecEdit(id),
        onReport: () => this.openOv('report')
      })
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  sitesPage() {
    Column() {
      SitesView({
        onOpenSite: (site: string, title: string, sub: string) => this.openSiteWithApp(site, title, sub),
        onLaunchApp: (site: string) => this.launchSiteApp(site),
        onOpenTrash: () => this.openOv('trash'),
        onAddSite: () => this.openAddSite(),
        onEditSite: (site: string) => this.openEditSite(site)
      })
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  mePage() {
    Column() {
      MeView({
        onEditName: () => this.openInput('CALLSIGN', '怎么称呼你？', '', db().profile.name, false, 8, 'name'),
        onEditAge: () => {
          const a: number = db().profile.age || 0;
          this.openInput('AGE', '年龄', '', a > 0 ? String(a) : '', true, 3, 'age');
        },
        onEditGender: () => {
          this.openOv('gender');
        },
        onEditAvatar: () => {
          this.openOv('avatar');
        },
        onData: () => this.openOv('data'),
        onDisclaimer: () => this.openText('18+ · NOT MEDICAL', '免责声明', DISCLAIMER, '我知道了', null, REPO_URL),
        onSkins: () => this.openOv('skins'),
        onPrivacy: () => this.openOv('privacy')
      })
    }
    .width('100%')
    .height('100%')
  }

  // 悬浮 Dock 样式：胶囊保持 v2.0.0 的 HDS 自适应液态玻璃材质（手指按下有光效），白天 / 黑夜一致。
  // 仅背板蒙层按主题区分：默认蒙层跟随系统深色模式是黑色 #99000000，白天在浅色背景底部会形成一整条黑带，
  // 白天改为全透明蒙层；黑夜沿用默认黑色 #99000000。
  // 样式对象只在 dockDay 变化时重新设置，普通保存（rev++）不会重绘悬浮栏，避免 Dock 重新播放定位动画。
  private dockStyleDay: HdsTabsFloatingStyle = {
    barSideMargin: 24,
    barBottomMargin: 20,
    gradientMask: {
      maskColor: '#00000000',
      maskHeight: 92
    },
    systemMaterialEffect: {
      materialType: hdsMaterial.MaterialType.ADAPTIVE,
      materialLevel: hdsMaterial.MaterialLevel.ADAPTIVE
    }
  };
  private dockStyleNight: HdsTabsFloatingStyle = {
    barSideMargin: 24,
    barBottomMargin: 20,
    gradientMask: {
      maskColor: '#99000000',
      maskHeight: 92
    },
    systemMaterialEffect: {
      materialType: hdsMaterial.MaterialType.ADAPTIVE,
      materialLevel: hdsMaterial.MaterialLevel.ADAPTIVE
    }
  };

  private dockStyle(): HdsTabsFloatingStyle {
    return this.dockDay ? this.dockStyleDay : this.dockStyleNight;
  }

  private tabStyle(icon: Resource, iconOn: Resource, label: string): BottomTabBarStyle {
    const r: number = this.rev;
    const onColor: string = r < 0 ? '#FF375F' : accent(this.rev);
    const normal: SymbolGlyphModifier = new SymbolGlyphModifier(icon)
      .fontSize(22)
      .fontColor([cTxt2(this.rev)]);
    const selected: SymbolGlyphModifier = new SymbolGlyphModifier(iconOn)
      .fontSize(22)
      .fontColor([onColor]);
    const symbols: TabBarSymbol = { normal: normal, selected: selected };
    return new BottomTabBarStyle(symbols, label)
      .labelStyle({ unselectedColor: cTxt2(this.rev), selectedColor: onColor });
  }

  @Builder
  mainUi() {
    HdsTabs({ controller: this.tabsController }) {
      TabContent() {
        this.homePage()
      }
      .tabBar(this.tabStyle($r('sys.symbol.house'), $r('sys.symbol.house_fill'), '首页'))

      TabContent() {
        this.logPage()
      }
      .tabBar(this.tabStyle($r('sys.symbol.notepad'), $r('sys.symbol.notepad_fill'), '日志'))

      TabContent() {
        this.sitesPage()
      }
      .tabBar(this.tabStyle($r('sys.symbol.compass'), $r('sys.symbol.compass'), '路线'))

      TabContent() {
        this.mePage()
      }
      .tabBar(this.tabStyle($r('sys.symbol.person'), $r('sys.symbol.person_fill'), '我的'))
    }
    .width('100%')
    .height('100%')
    .scrollable(false)
    .barOverlap(true)
    .vertical(false)
    .barPosition(BarPosition.End)
    .animationDuration(280)
    .opacity(this.mainIn ? 1 : 0)
    .scale({ x: this.mainIn ? 1 : 0.985, y: this.mainIn ? 1 : 0.985 })
    .animation({ duration: SHEET_IN_MS, curve: slideCurve() })
    .barFloatingStyle(this.dockStyle())
    .onSelected((index: number) => this.onTabChange(index))
  }

  @Builder
  sheetLayer() {
    Stack({ alignContent: Alignment.Bottom }) {
      if (this.ov !== '') {
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('rgba(0,0,0,0.55)')
          .transition(sheetMaskTransition())
          .onClick(() => {
            this.closeOv();
          })
      }

      if (this.ov === 'record') {
        RecordSheet({
          onClose: () => {
            this.closeOv();
          },
          onSaved: (idx: number, lit: boolean, dust: number) => this.onRecordSaved(idx, lit, dust),
          initSite: this.recInitSite,
          initDur: this.recInitDur,
          initUrl: this.recInitUrl,
          fixedDur: this.recFixedDur,
          editEntryId: this.recEditId,
          onAddSite: () => {
            this.openAddSite();
          }
        })
          .transition(sheetPanelTransition())
      }

      if (this.ov === 'trip') {
        TripSheet({
          site: this.tripSite,
          ms: this.tripMs,
          onNo: () => {
            this.closeOv();
          },
          onYes: () => {
            const site: string = this.tripSite;
            const pageUrl: string = this.tripUrl;
            const stay: number = this.tripMs;
            this.swapOv('record', () => {
              this.recInitSite = site;
              this.recInitUrl = pageUrl;
              this.recInitDur = stay;
              this.recEditId = '';
              this.recFixedDur = true;
              this.recFromWeb = false;
            });
          }
        })
          .transition(sheetPanelTransition())
      }

      if (this.ov === 'trash') {
        TrashSheet({ onClose: () => this.closeOv() })
          .transition(sheetPanelTransition())
      }

      if (this.ov === 'gender') {
        GenderSheet({ onClose: () => this.closeOv() })
          .transition(sheetPanelTransition())
      }

      if (this.ov === 'avatar') {
        AvatarSheet({ onClose: () => this.closeOv() })
          .transition(sheetPanelTransition())
      }

      if (this.ov === 'data') {
        DataSheet({
          onClose: () => this.closeOv(),
          onExport: () => this.openExport(),
          onExportFile: () => {
            this.exportToFile();
          },
          onImportFile: () => {
            this.importFromFile();
          },
          onRestoreAuto: () => this.restoreAutoBackup(),
          onWipe: () => this.openConfirm('清空全部记录？', '', '全部清空', 'wipe', '')
        })
          .transition(sheetPanelTransition())
      }

      if (this.ov === 'privacy') {
        PrivacySheet({
          onClose: () => {
            this.closeOv();
          },
          onChangePass: () => {
            this.passAfterEnable = false;
            if (db().profile.pass === '') {
              this.openInput('PASSCODE', '设一个口令', '4 位数字', '', true, 4, 'passNew');
            } else {
              this.openInput('PASSCODE', '输入当前口令', '', '', true, 4, 'passOld');
            }
          },
          onEnablePass: () => {
            this.passAfterEnable = true;
            this.openInput('PASSCODE', '设一个口令', '开启后每次打开都要验证', '', true, 4, 'passNew');
          }
        })
          .transition(sheetPanelTransition())
      }

      if (this.ov === 'growth') {
        GrowthSheet({ onClose: () => this.closeOv() })
          .transition(sheetPanelTransition())
      }

      if (this.ov === 'gallery') {
        GallerySheet({
          onClose: () => this.closeOv(),
          onOpenEntry: (id: string) => { this.openResult(id, 'review', false, 0); }
        }).transition(sheetPanelTransition())
      }

      if (this.ov === 'destinations') {
        DestinationsSheet({
          onClose: () => this.closeOv(),
          onOpenEntry: (id: string) => { this.openResult(id, 'review', false, 0); }
        }).transition(sheetPanelTransition())
      }

      if (this.ov === 'challenges') {
        ChallengesSheet({ onClose: () => this.closeOv() })
          .transition(sheetPanelTransition())
      }

      if (this.ov === 'result') {
        ResultSheet({
          entryId: this.resId,
          mode: this.resMode,
          lit: this.resLit,
          dust: this.resDust,
          onClose: () => {
            this.closeOv();
          },
          onSource: () => this.openText('REFERENCE · 娱乐参考', '每周频率参考依据', FREQ_REF_SOURCE, '知道了')
        })
          .transition(sheetPanelTransition())
      }

      if (this.ov === 'day') {
        DaySheet({
          dayKeyStr: this.dayKeyStr,
          onClose: () => {
            this.closeOv();
          },
          onOpenEntry: (id: string) => this.openDayEntry(id)
        })
          .transition(sheetPanelTransition())
      }

      if (this.ov === 'skins') {
        SkinsSheet({
          onClose: () => {
            this.closeOv();
          },
          onBuy: (id: string, name: string, price: number) => this.confirmBuy(id, name, price)
        })
          .transition(sheetPanelTransition())
      }

      if (this.ov === 'achievements') {
        AchievementsSheet({ onClose: () => this.closeOv() })
          .transition(sheetPanelTransition())
      }

      if (this.ov === 'report') {
        ReportSheet({
          onClose: () => {
            this.closeOv();
          },
          onSource: () => this.openText('REFERENCE · 娱乐估算', '每周同龄参考依据', FREQUENCY_SOURCE, '知道了')
        })
          .transition(sheetPanelTransition())
      }
    }
    .width('100%')
    .height('100%')
    .zIndex(this.webOpen ? 60 : 40)
    // 弹层容器常驻以播放退场动画：没有半窗时关闭命中测试，避免空容器挡住下层主界面。
    .hitTestBehavior(this.ov === '' ? HitTestMode.None : HitTestMode.Default)
  }

  @Builder
  textLayer() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.55)')
        .opacity(this.txIn ? 1 : 0)
        .onClick(() => {
          this.closeTx();
        })

      TextSheet({
        kicker: this.txKicker,
        title: this.txTitle,
        body: this.txBody,
        note: this.txNote,
        icon: this.txIcon,
        sites: this.txSites,
        exportJson: this.txExport,
        hasInput: this.txInput,
        inputValue: this.txInputValue,
        numeric: this.txNumeric,
        maxLen: this.txMax,
        okLabel: this.txOkLabel,
        showCancel: this.txShowCancel,
        cancelLabel: this.txCancelLabel,
        link: this.txLink,
        onOk: (v: string) => this.onTxOk(v),
        onClose: () => {
          this.closeTx();
        }
      })
        .translate({ y: this.txIn ? 0 : 36 })
        .opacity(this.txIn ? 1 : 0)
    }
    .width('100%')
    .height('100%')
    .zIndex(50)
  }

  @Builder
  webLayer() {
    Stack() {
      // 背景层随涂装：与整个应用同一张 BgLayer，头部/状态栏区域透出同一背景，自然融为一体。
      BgLayer()

      Column() {
      Row() {
        Stack() {
          SymbolGlyph($r('sys.symbol.xmark'))
            .fontSize(16)
            .fontColor([cTxt(this.rev)])
        }
        .width(34)
        .height(34)
        .borderRadius(17)
        .backgroundColor(cOverlay(0.12, this.rev))
        .border({ width: 1, color: cOverlay(0.10, this.rev) })
        .scale(pressScale(this.webCloseDown, true))
        .animation({ curve: pressCurve() })
        .onTouch((e: TouchEvent) => {
          if (e.type === TouchType.Down) {
            this.webCloseDown = true;
          } else if (e.type === TouchType.Up || e.type === TouchType.Cancel) {
            this.webCloseDown = false;
          }
        })
        .onClick(() => this.closeWeb())

        Column() {
          Text(this.webTitle)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(cTxt(this.rev))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          if (this.webSub !== '' && this.webSub !== this.webTitle) {
            Text(this.webSub)
              .fontSize(10.5)
              .fontColor(cTxtA(0.66, this.rev))
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .margin({ top: 1 })
          }
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
        .margin({ left: 10, right: 10 })

        Stack() {
          SymbolGlyph($r('sys.symbol.airplane'))
            .fontSize(17)
            .fontColor(['#FFFFFF'])
        }
        .width(36)
        .height(36)
        .borderRadius(18)
        .linearGradient({ angle: 135, colors: [[accentSoft(this.rev), 0], [accent(this.rev), 1]] })
        .shadow({ radius: 14, color: accentA(0.5, this.rev), offsetX: 0, offsetY: 5 })
        .scale(pressScale(this.webQuickDown, true))
        .animation({ curve: pressCurve() })
        .onTouch((e: TouchEvent) => {
          if (e.type === TouchType.Down) {
            this.webQuickDown = true;
          } else if (e.type === TouchType.Up || e.type === TouchType.Cancel) {
            this.webQuickDown = false;
          }
        })
        .onClick(() => this.quickRecordFromWeb())
      }
      .width('100%')
      .height(54)
      .padding({ left: 14, right: 14 })
      .alignItems(VerticalAlign.Center)

      Stack({ alignContent: Alignment.Center }) {
        Web({ src: this.webUrl, controller: this.webCtrl })
          .width('100%')
          .height('100%')
          .javaScriptAccess(true)
          .domStorageAccess(true)
          .backgroundColor('#000000')
          .onPageBegin((e) => {
            // 新一次导航先清掉上次的失败态，失败时下面回调会重新置位。
            this.webFailed = false;
            if (e.url) {
              this.webCurUrl = e.url;
            }
          })
          .onPageEnd((e) => {
            if (e.url) {
              this.webCurUrl = e.url;
            }
            if (!this.webFailed) {
              this.webLoaded = true;
            }
          })
          .onErrorReceive((e) => {
            if (e.request.isMainFrame()) {
              this.webFailed = true;
            }
          })
          .onHttpErrorReceive((e) => {
            // 404 / 5xx 这类整页错误也显示迷失提示；子资源失败不处理，避免误伤正常页面。
            if (e.request.isMainFrame() && e.response.getResponseCode() >= 400) {
              this.webFailed = true;
            }
          })

        if (this.webFailed) {
          Column() {
            // 与右上角实心飞机不同的纸飞机图标，呼应「迷失方向」。
            SymbolGlyph($r('sys.symbol.paperplane'))
              .fontSize(46)
              .fontColor([cTxtA(0.78, this.rev)])
            Text('飞机迷失方向了')
              .fontSize(18)
              .fontWeight(FontWeight.Bolder)
              .fontColor(cTxt(this.rev))
              .margin({ top: 16 })
            Text('这个网页没能打开，检查一下网络，或稍后再试')
              .fontSize(12.5)
              .fontColor(cTxtA(0.55, this.rev))
              .textAlign(TextAlign.Center)
              .margin({ top: 8 })
            Text('重新加载')
              .fontSize(13.5)
              .fontWeight(FontWeight.Bold)
              .fontColor(cTxt(this.rev))
              .padding({ left: 22, right: 22, top: 10, bottom: 10 })
              .margin({ top: 20 })
              .borderRadius(999)
              .backgroundColor(cOverlay(0.12, this.rev))
              .border({ width: 1, color: cOverlay(0.14, this.rev) })
              .scale(pressScale(this.webRetryDown, true))
              .animation({ curve: pressCurve() })
              .onTouch((e: TouchEvent) => {
                if (e.type === TouchType.Down) {
                  this.webRetryDown = true;
                } else if (e.type === TouchType.Up || e.type === TouchType.Cancel) {
                  this.webRetryDown = false;
                }
              })
              .onClick(() => this.reloadWeb())
          }
          .width('100%')
          .height('100%')
          .justifyContent(FlexAlign.Center)
          .backgroundColor('#000000')
          .transition(TransitionEffect.OPACITY.animation({ duration: 200, curve: Curve.EaseOut }))
        }
      }
      .width('100%')
      .layoutWeight(1)
      .borderRadius({ topLeft: 18, topRight: 18 })
      .clip(true)
      .backgroundColor('#000000')
      }
      .width('100%')
      .height('100%')
      .padding({ top: this.safeTop, bottom: this.safeBottom })
    }
    .width('100%')
    .height('100%')
    .opacity(this.webIn ? 1 : 0)
    .translate({ y: this.webIn ? 0 : 30 })
    .zIndex(55)
  }

  @Builder
  toastLayer() {
    Stack({ alignContent: Alignment.Bottom }) {
      Row() {
        Text(this.toastText)
          .fontSize(12.5)
          .fontColor('#FFFFFF')
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .textAlign(TextAlign.Center)
      }
      .constraintSize({ maxWidth: '84%' })
      .padding({ left: 20, right: 20, top: 11, bottom: 11 })
      .borderRadius(999)
      .backgroundColor('rgba(44,44,46,0.88)')
      .border({ width: 1, color: 'rgba(255,255,255,0.14)' })
      .backdropBlur(22)
      .shadow({ radius: 18, color: 'rgba(0,0,0,0.8)', offsetY: 18 })
      .opacity(this.toastShow ? 1 : 0)
      .translate({ y: this.toastShow ? 0 : 14 })
      .scale({ x: this.toastShow ? 1 : 0.96, y: this.toastShow ? 1 : 0.96 })
      .animation({ duration: 240, curve: curves.cubicBezierCurve(0.3, 1.3, 0.5, 1) })
      .margin({ bottom: 88 })
    }
    .width('100%')
    .height('100%')
    .padding({ bottom: Math.max(this.safeBottom, this.kbHeight) })
    .hitTestBehavior(HitTestMode.None)
    .zIndex(60)
  }

  build() {
    Stack() {
      // 背景层单独铺满整屏（含状态栏/导航栏/键盘区域），保证 Dock 悬浮胶囊下方透出的是背景而不是黑条。
      BgLayer()

      Stack() {
        if (!this.ready) {
          Column()
            .width('100%')
            .height('100%')
            .backgroundColor('#000000')
        } else if (this.stage === 'onboard') {
          OnboardView({
            onDone: () => {
              this.tab = 'home';
              this.enterMain();
            }
          })
        } else if (this.stage === 'lock') {
          LockView({
            onUnlock: () => this.enterMain()
          })
        } else {
          this.mainUi()
        }
      }
      .width('100%')
      .height('100%')
      // 主界面内容铺到状态栏后面（各页自己按 safeTop 内缩标题），未解锁页保持避让。
      // 主界面不再按 kbHeight 收底：否则搜索框弹键盘时含 Dock 的 HdsTabs 整体被顶起；
      // 键盘由系统直接覆盖屏幕底部（Dock 留在原处被遮住），日志页自身滚动区按 kbHeight 留白保证可滚到键盘上方。
      .padding({
        top: this.stage === 'main' ? 0 : this.safeTop,
        bottom: this.stage === 'main' ? this.safeBottom : Math.max(this.safeBottom, this.kbHeight)
      })

      if (this.webOpen) {
        this.webLayer()
      }
      // 弹层与网页同级：网页打开时记录半窗 zIndex 60 叠在网页（55）上方。
      if (this.ready && this.stage === 'main') {
        this.sheetLayer()
      }
      if (this.ready && this.stage === 'main' && this.txOpen) {
        this.textLayer()
      }
      if (this.addSiteOpen) {
        AddSiteSheet({
          editSite: this.editSiteKey,
          inAnim: this.addSiteIn,
          onClose: () => {
            this.closeAddSite();
          },
          onAdded: (site: string, _name: string) => {
            const oldKey: string = this.editSiteKey;
            if (oldKey !== '' && site !== oldKey) {
              if (this.recInitSite === oldKey) {
                this.recInitSite = site;
              }
              if (this.tripSite === oldKey) {
                this.tripSite = site;
              }
            }
          }
        })
          .zIndex(55)
      }
      this.toastLayer()
      this.achLayer()
    }
    .width('100%')
    .height('100%')
    .backgroundColor(palette(this.rev).bg1)
  }
}
