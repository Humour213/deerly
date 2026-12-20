import { common } from '@kit.AbilityKit';
import { BusinessError, pasteboard } from '@kit.BasicServicesKit';
import { display } from '@kit.ArkUI';
import {
  DISCLAIMER, SiteStat, SKINS, bindUi, db, dropImg, findEntryIndex, hash, initStore, save, siteStats,
  skinById, toast, vibrate
} from '../common/Data';
import { OnboardView } from '../view/OnboardView';
import { LockView } from '../view/LockView';
import { HomeView } from '../view/HomeView';
import { LogView } from '../view/LogView';
import { StarsView } from '../view/StarsView';
import { MeView } from '../view/MeView';
import { RecordSheet } from '../view/RecordSheet';
import { ResultSheet } from '../view/ResultSheet';
import { DaySheet } from '../view/DaySheet';
import { SkinsSheet } from '../view/SkinsSheet';
import { ReportSheet } from '../view/ReportSheet';
import { AchievementsSheet } from '../view/AchievementsSheet';
import { curves } from '@kit.ArkUI';
import { TextSheet } from '../view/TextSheet';
import { BgLayer } from '../view/Bg';
import { TabItem } from '../view/Bits';

@Entry
@Component
struct Index {
  @StorageLink('rev') rev: number = 0;
  @StorageLink('toastMsg') toastText: string = '';
  @StorageLink('toastSeq') @Watch('onToast') toastSeq: number = 0;
  @State ready: boolean = false;
  @State stage: string = 'onboard';
  @State tab: string = 'home';
  @State ov: string = '';
  @State ovIn: boolean = false;
  @State txIn: boolean = false;
  @State toastShow: boolean = false;
  @State pageOp: number = 1;
  @State pageX: number = 0;
  @State pageY: number = 0;
  @State pageScale: number = 1;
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
  private txAction: string = 'none';
  private txArg: string = '';
  private passTmp: string = '';
  private ctx: common.UIAbilityContext | undefined = undefined;
  private tabs: string[][] = [['home', '首页'], ['log', '日志'], ['stars', '星图'], ['me', '我']];

  aboutToAppear(): void {
    const ui = this.getUIContext();
    const host = ui.getHostContext();
    if (host) {
      this.ctx = host as common.UIAbilityContext;
      bindUi(ui, this.ctx);
    }
    try {
      const d = display.getDefaultDisplaySync();
      AppStorage.setOrCreate('winW', ui.px2vp(d.width));
      AppStorage.setOrCreate('winH', ui.px2vp(d.height));
    } catch (err) {
    }
    this.boot();
  }

  private async boot(): Promise<void> {
    const c = this.ctx;
    if (c) {
      await initStore(c);
    }
    this.stage = db().onboarded ? 'lock' : 'onboard';
    this.ready = true;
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
    }, 1900);
  }

  private openOv(name: string): void {
    this.ovIn = false;
    this.ov = name;
    setTimeout(() => {
      this.getUIContext().animateTo({ duration: 340, curve: curves.cubicBezierCurve(0.22, 0.9, 0.28, 1) }, () => {
        this.ovIn = true;
      });
    }, 16);
  }

  private closeOv(): void {
    if (this.ov === '') {
      return;
    }
    this.getUIContext().animateTo({ duration: 220, curve: Curve.EaseIn, onFinish: () => {
      this.ov = '';
      this.ovIn = false;
    } }, () => {
      this.ovIn = false;
    });
  }

  private closeOvNow(): void {
    this.ovIn = false;
    this.ov = '';
  }

  private openTx(): void {
    this.txIn = false;
    this.txOpen = true;
    setTimeout(() => {
      this.getUIContext().animateTo({ duration: 340, curve: curves.cubicBezierCurve(0.22, 0.9, 0.28, 1) }, () => {
        this.txIn = true;
      });
    }, 16);
  }

  private closeTx(): void {
    if (!this.txOpen) {
      return;
    }
    this.getUIContext().animateTo({ duration: 220, curve: Curve.EaseIn, onFinish: () => {
      this.txOpen = false;
      this.txIn = false;
    } }, () => {
      this.txIn = false;
    });
  }

  private closeTxNow(): void {
    this.txIn = false;
    this.txOpen = false;
  }

  private goTab(name: string): void {
    if (this.tab === name) {
      return;
    }
    const order: string[] = ['home', 'log', 'stars', 'me'];
    const dir: number = order.indexOf(name) > order.indexOf(this.tab) ? 1 : -1;
    this.pageOp = 0;
    this.pageX = dir * 16;
    this.pageY = 10;
    this.pageScale = 0.988;
    this.tab = name;
    setTimeout(() => {
      this.getUIContext().animateTo({ duration: 320, curve: curves.cubicBezierCurve(0.22, 0.9, 0.28, 1) }, () => {
        this.pageOp = 1;
        this.pageX = 0;
        this.pageY = 0;
        this.pageScale = 1;
      });
    }, 16);
  }

  private tabIcon(name: string, on: boolean): Resource {
    if (name === 'home') {
      return on ? $r('sys.symbol.house_fill') : $r('sys.symbol.house');
    }
    if (name === 'log') {
      return on ? $r('sys.symbol.notepad_fill') : $r('sys.symbol.notepad');
    }
    if (name === 'stars') {
      return on ? $r('sys.symbol.star_fill') : $r('sys.symbol.star');
    }
    return on ? $r('sys.symbol.person_fill') : $r('sys.symbol.person');
  }

  onPageHide(): void {
    if (db().onboarded && this.ov !== 'result') {
      this.closeTxNow();
      this.closeOvNow();
      this.stage = 'lock';
    }
  }

  onBackPress(): boolean {
    if (this.txOpen) {
      this.closeTx();
      return true;
    }
    if (this.ov !== '') {
      this.closeOv();
      return true;
    }
    if (this.stage === 'main' && this.tab !== 'home') {
      this.goTab('home');
      return true;
    }
    return false;
  }

  private openResult(id: string, mode: string, lit: boolean, dust: number): void {
    this.resId = id;
    this.resMode = mode;
    this.resLit = lit;
    this.resDust = dust;
    this.openOv('result');
  }

  private openLastPass(): void {
    vibrate(10);
    if (db().entries.length === 0) {
      this.openOv('record');
      return;
    }
    const last = db().entries[db().entries.length - 1];
    this.openResult(last.id, 'review', false, 0);
  }

  private onRecordSaved(idx: number, lit: boolean, dust: number): void {
    const list = db().entries;
    if (idx < 0 || idx >= list.length) {
      this.closeOv();
      return;
    }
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
    this.txAction = 'none';
    this.txArg = '';
  }

  private openText(kicker: string, title: string, body: string, okLabel: string, icon: Resource | null = null): void {
    this.resetText();
    this.txKicker = kicker;
    this.txTitle = title;
    this.txBody = body;
    this.txOkLabel = okLabel;
    this.txIcon = icon;
    this.openTx();
  }

  private openConfirm(title: string, msg: string, okLabel: string, action: string, arg: string): void {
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
      this.openText('SITES', '起飞网址', '', '知道了', $r('sys.symbol.compass'));
      return;
    }
    this.resetText();
    this.txKicker = 'SITES';
    this.txTitle = '起飞网址';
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

  private onTxOk(v: string): void {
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
      if (di >= 0) {
        dropImg(db().entries[di].img);
      }
      db().entries = db().entries.filter((x) => x.id !== arg);
      save();
      this.closeTx();
      toast('已删除');
      return;
    }
    if (act === 'wipe') {
      for (let i = 0; i < db().entries.length; i++) {
        dropImg(db().entries[i].img);
      }
      db().entries = [];
      db().stardust = 0;
      db().fortuneDate = '';
      db().fortuneIdx = -1;
      save();
      this.closeTx();
      toast('已清空');
      return;
    }
    if (act === 'buy') {
      const s = skinById(arg);
      if (db().stardust >= s.price) {
        db().stardust -= s.price;
        if (db().owned.indexOf(s.id) < 0) {
          db().owned.push(s.id);
        }
        db().skin = s.id;
        save();
        toast('已换上 ' + s.name);
      }
      this.closeTx();
      return;
    }
    if (act === 'name') {
      db().profile.name = val || '机长';
      save();
      this.closeTx();
      toast('已更新昵称');
      return;
    }
    if (act === 'age') {
      if (val === '') {
        db().profile.age = 0;
        save();
        this.closeTx();
        toast('已清除年龄');
        return;
      }
      const n: number = parseInt(val, 10);
      if (!(n >= 18 && n <= 99)) {
        toast('请输入 18–99 的年龄');
        return;
      }
      db().profile.age = n;
      save();
      this.closeTx();
      toast('已更新年龄');
      return;
    }
    if (act === 'passOld') {
      this.closeTxNow();
      if (hash(val) !== db().profile.pass) {
        toast('当前口令不对');
        return;
      }
      setTimeout(() => {
        this.openInput('PASSCODE', '设一个新口令', '', '', true, 4, 'passNew');
      }, 140);
      return;
    }
    if (act === 'passNew') {
      this.closeTxNow();
      if (!/^\d{4}$/.test(val)) {
        toast('口令须为 4 位数字');
        return;
      }
      this.passTmp = val;
      setTimeout(() => {
        this.openInput('PASSCODE', '再输一次', '', '', true, 4, 'passAgain');
      }, 140);
      return;
    }
    if (act === 'passAgain') {
      this.closeTx();
      if (val !== this.passTmp) {
        toast('两次不一致');
        return;
      }
      db().profile.pass = hash(val);
      save();
      this.passTmp = '';
      toast('口令已修改');
      return;
    }
    this.closeTx();
  }

  @Builder
  tabItem(name: string, label: string) {
    TabItem({
      label: label,
      icon: this.tabIcon(name, false),
      iconOn: this.tabIcon(name, true),
      on: this.tab === name,
      onTap: () => {
        vibrate(10);
        this.goTab(name);
      }
    })
  }

  @Builder
  mainUi() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column() {
        if (this.tab === 'home') {
          HomeView({
            onRecord: () => {
              vibrate(14);
              this.openOv('record');
            },
            onReport: () => {
              this.openOv('report');
            },
            onSites: () => this.openSites(),
            onSkins: () => {
              vibrate(10);
              this.openOv('skins');
            },
            onPass: () => this.openLastPass()
          })
        } else if (this.tab === 'log') {
          LogView({
            onOpenPass: (id: string) => this.openResult(id, 'review', false, 0),
            onOpenDay: (k: string) => this.openDay(k),
            onDelete: (id: string) => {
              this.openConfirm('删除这条记录？', '', '删除', 'del', id);
            }
          })
        } else if (this.tab === 'stars') {
          StarsView()
        } else {
          MeView({
            onEditName: () => {
              this.openInput('CALLSIGN', '怎么称呼你？', '', db().profile.name, false, 8, 'name');
            },
            onEditAge: () => {
              const a: number = db().profile.age || 0;
              this.openInput('AGE', '年龄', '', a > 0 ? String(a) : '', true, 3, 'age');
            },
            onChangePass: () => {
              this.openInput('PASSCODE', '输入当前口令', '', '', true, 4, 'passOld');
            },
            onExport: () => this.openExport(),
            onDisclaimer: () => this.openText('18+ · NOT MEDICAL', '免责声明', DISCLAIMER, '我知道了'),
            onWipe: () => {
              this.openConfirm('清空全部记录？', '', '全部清空', 'wipe', '');
            },
            onAchievements: () => this.openOv('achievements')
          })
        }
      }
      .width('100%')
      .height('100%')
      .padding({ bottom: 84 })
      .opacity(this.pageOp)
      .translate({ x: this.pageX, y: this.pageY })
      .scale({ x: this.pageScale, y: this.pageScale })

      Row() {
        Row() {
          ForEach(this.tabs, (t: string[]) => {
            this.tabItem(t[0], t[1])
          }, (t: string[]) => 'tab-' + t[0])
        }
        .width('100%')
        .height(64)
        .padding(6)
        .borderRadius(32)
        .backgroundColor('rgba(34,34,38,0.62)')
        .backdropBlur(30)
        .border({ width: 1, color: 'rgba(255,255,255,0.12)' })
        .shadow({ radius: 25, color: 'rgba(0,0,0,0.9)', offsetY: 26 })
      }
      .width('100%')
      .padding({ left: 12, right: 12, bottom: 12 })
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  sheetLayer() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.55)')
        .opacity(this.ovIn ? 1 : 0)
        .onClick(() => {
          this.closeOv();
        })

      if (this.ov === 'record') {
        RecordSheet({
          onClose: () => {
            this.closeOv();
          },
          onSaved: (idx: number, lit: boolean, dust: number) => this.onRecordSaved(idx, lit, dust)
        })
          .translate({ y: this.ovIn ? 0 : 36 })
          .opacity(this.ovIn ? 1 : 0)
      } else if (this.ov === 'result') {
        ResultSheet({
          entryId: this.resId,
          mode: this.resMode,
          lit: this.resLit,
          dust: this.resDust,
          onClose: () => {
            this.closeOv();
          }
        })
          .translate({ y: this.ovIn ? 0 : 36 })
          .opacity(this.ovIn ? 1 : 0)
      } else if (this.ov === 'day') {
        DaySheet({
          dayKeyStr: this.dayKeyStr,
          onClose: () => {
            this.closeOv();
          },
          onOpenEntry: (id: string) => this.openDayEntry(id)
        })
          .translate({ y: this.ovIn ? 0 : 36 })
          .opacity(this.ovIn ? 1 : 0)
      } else if (this.ov === 'skins') {
        SkinsSheet({
          onClose: () => {
            this.closeOv();
          },
          onBuy: (id: string, name: string, price: number) => this.confirmBuy(id, name, price)
        })
          .translate({ y: this.ovIn ? 0 : 36 })
          .opacity(this.ovIn ? 1 : 0)
      } else if (this.ov === 'achievements') {
        AchievementsSheet({ onClose: () => this.closeOv() })
          .translate({ y: this.ovIn ? 0 : 36 })
          .opacity(this.ovIn ? 1 : 0)
      } else if (this.ov === 'report') {
        ReportSheet({
          onClose: () => {
            this.closeOv();
          }
        })
          .translate({ y: this.ovIn ? 0 : 36 })
          .opacity(this.ovIn ? 1 : 0)
      }
    }
    .width('100%')
    .height('100%')
    .zIndex(40)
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
      .margin({ bottom: 96 })
    }
    .width('100%')
    .height('100%')
    .hitTestBehavior(HitTestMode.None)
    .zIndex(60)
  }

  build() {
    Stack() {
      BgLayer()

      if (!this.ready) {
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('#000000')
      } else if (this.stage === 'onboard') {
        OnboardView({
          onDone: () => {
            this.stage = 'main';
            this.tab = 'home';
          }
        })
      } else if (this.stage === 'lock') {
        LockView({
          onUnlock: () => {
            this.stage = 'main';
          }
        })
      } else {
        this.mainUi()
      }

      if (this.ready && this.stage === 'main' && this.ov !== '') {
        this.sheetLayer()
      }
      if (this.ready && this.stage === 'main' && this.txOpen) {
        this.textLayer()
      }
      this.toastLayer()
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#000000')
  }
}
