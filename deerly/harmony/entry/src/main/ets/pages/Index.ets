import { common } from '@kit.AbilityKit';
import { BusinessError, pasteboard } from '@kit.BasicServicesKit';
import { display } from '@kit.ArkUI';
import {
  DISCLAIMER, STORY, SiteStat, SKINS, bindUi, db, findEntryIndex, hash, initStore, save, siteStats,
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
import { TextSheet } from '../view/TextSheet';

@Entry
@Component
struct Index {
  @StorageLink('rev') rev: number = 0;
  @State ready: boolean = false;
  @State stage: string = 'onboard';
  @State tab: string = 'home';
  @State ov: string = '';
  @State resId: string = '';
  @State resMode: string = 'new';
  @State resLit: boolean = false;
  @State resDust: number = 0;
  @State dayKeyStr: string = '';
  @State txOpen: boolean = false;
  @State txKicker: string = 'TOWER';
  @State txTitle: string = '';
  @State txBody: string = '';
  @State txNote: string = '';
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

  onPageHide(): void {
    if (db().onboarded && this.ov !== 'result') {
      this.txOpen = false;
      this.ov = '';
      this.stage = 'lock';
    }
  }

  onBackPress(): boolean {
    if (this.txOpen) {
      this.txOpen = false;
      return true;
    }
    if (this.ov !== '') {
      this.ov = '';
      return true;
    }
    if (this.stage === 'main' && this.tab !== 'home') {
      this.tab = 'home';
      return true;
    }
    return false;
  }

  private openResult(id: string, mode: string, lit: boolean, dust: number): void {
    this.resId = id;
    this.resMode = mode;
    this.resLit = lit;
    this.resDust = dust;
    this.ov = 'result';
  }

  private openLastPass(): void {
    vibrate(10);
    if (db().entries.length === 0) {
      toast('还没有记录，先飞一次再来翻牌子。');
      return;
    }
    const last = db().entries[db().entries.length - 1];
    this.openResult(last.id, 'review', false, 0);
  }

  private onRecordSaved(idx: number, lit: boolean, dust: number): void {
    const list = db().entries;
    if (idx < 0 || idx >= list.length) {
      this.ov = '';
      return;
    }
    this.openResult(list[idx].id, 'new', lit, dust);
  }

  private openDay(k: string): void {
    this.dayKeyStr = k;
    this.ov = 'day';
  }

  private openDayEntry(id: string): void {
    if (findEntryIndex(id) < 0) {
      return;
    }
    this.openResult(id, 'review', false, 0);
  }

  private confirmBuy(id: string, name: string, price: number): void {
    this.openConfirm('换上 ' + name + '？', '将消耗 ' + price + ' 星尘，剩余 ' + (db().stardust - price) + ' ✦。', '兑换并换上', 'buy', id);
  }

  private resetText(): void {
    this.txBody = '';
    this.txNote = '';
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

  private openText(kicker: string, title: string, body: string, okLabel: string): void {
    this.resetText();
    this.txKicker = kicker;
    this.txTitle = title;
    this.txBody = body;
    this.txOkLabel = okLabel;
    this.txOpen = true;
  }

  private openConfirm(title: string, msg: string, okLabel: string, action: string, arg: string): void {
    this.resetText();
    this.txKicker = 'ARE YOU SURE';
    this.txTitle = title;
    this.txBody = msg;
    this.txOkLabel = okLabel;
    this.txShowCancel = true;
    this.txCancelLabel = '再想想';
    this.txAction = action;
    this.txArg = arg;
    this.txOpen = true;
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
    this.txOpen = true;
  }

  private openSites(): void {
    const st: SiteStat[] = siteStats();
    if (st.length === 0) {
      this.openText('SITES · LOCAL', '起飞网址', '还没有记过网址。下次点「记录这次起飞」时，在「起飞的网址」里贴上域名，这里就会按次数替你排好。', '知道了');
      return;
    }
    this.resetText();
    this.txKicker = 'SITES · LOCAL';
    this.txTitle = '起飞网址';
    this.txSites = st;
    this.txBody = '共 ' + st.length + ' 个网站。只存在本机，不会出现在登机牌或分享图里。';
    this.txOpen = true;
  }

  private openExport(): void {
    this.resetText();
    this.txKicker = 'EXPORT';
    this.txTitle = '导出数据';
    this.txNote = '全部数据都在这里了。复制保存下来，换手机也能留个底。';
    this.txExport = JSON.stringify(db(), null, 2);
    this.txOkLabel = '复制全部';
    this.txShowCancel = true;
    this.txCancelLabel = '关闭';
    this.txAction = 'copy';
    this.txOpen = true;
  }

  private copyExport(): void {
    try {
      const data = pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, this.txExport);
      pasteboard.getSystemPasteboard().setDataSync(data);
      toast('已复制到剪贴板');
    } catch (err) {
      const e = err as BusinessError;
      toast('复制失败：' + (e && e.message ? e.message : '请长按文本框手动复制'));
    }
    this.txOpen = false;
  }

  private onTxOk(v: string): void {
    const act: string = this.txAction;
    const arg: string = this.txArg;
    const val: string = String(v || '').trim();
    if (act === 'none') {
      this.txOpen = false;
      return;
    }
    if (act === 'copy') {
      this.copyExport();
      return;
    }
    if (act === 'del') {
      db().entries = db().entries.filter((x) => x.id !== arg);
      save();
      this.txOpen = false;
      toast('已删除');
      return;
    }
    if (act === 'wipe') {
      db().entries = [];
      db().stardust = 0;
      db().fortuneDate = '';
      db().fortuneIdx = -1;
      save();
      this.txOpen = false;
      toast('已清空全部记录。');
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
        toast(s.name + ' 已加入机库');
      }
      this.txOpen = false;
      return;
    }
    if (act === 'name') {
      db().profile.name = val || '机长';
      save();
      this.txOpen = false;
      toast('已更新昵称');
      return;
    }
    if (act === 'passOld') {
      this.txOpen = false;
      if (hash(val) !== db().profile.pass) {
        toast('当前口令不对');
        return;
      }
      setTimeout(() => {
        this.openInput('PASSCODE', '设一个新口令', '4 位数字，记牢它。', '', true, 4, 'passNew');
      }, 140);
      return;
    }
    if (act === 'passNew') {
      this.txOpen = false;
      if (!/^\d{4}$/.test(val)) {
        toast('要 4 位数字');
        return;
      }
      this.passTmp = val;
      setTimeout(() => {
        this.openInput('PASSCODE', '再输一次', '和上一步保持一致。', '', true, 4, 'passAgain');
      }, 140);
      return;
    }
    if (act === 'passAgain') {
      this.txOpen = false;
      if (val !== this.passTmp) {
        toast('两次不一样，口令没改');
        return;
      }
      db().profile.pass = hash(val);
      save();
      this.passTmp = '';
      toast('口令已更新');
      return;
    }
    this.txOpen = false;
  }

  @Builder
  tabItem(name: string, label: string) {
    Column() {
      Text(label)
        .fontSize(this.tab === name ? 13.5 : 12.5)
        .fontWeight(this.tab === name ? FontWeight.Bold : FontWeight.Medium)
        .fontColor(this.tab === name ? '#FF5B72' : 'rgba(235,235,245,0.62)')
        .letterSpacing(0.5)
      Circle()
        .width(4)
        .height(4)
        .fill(this.tab === name ? '#FF5B72' : '#00000000')
        .margin({ top: 3 })
    }
    .layoutWeight(1)
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .borderRadius(26)
    .backgroundColor(this.tab === name ? 'rgba(255,255,255,0.09)' : '#00000000')
    .onClick(() => {
      vibrate(10);
      this.tab = name;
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
              this.ov = 'record';
            },
            onReport: () => {
              this.ov = 'report';
            },
            onSites: () => this.openSites(),
            onSkins: () => {
              vibrate(10);
              this.ov = 'skins';
            },
            onPass: () => this.openLastPass()
          })
        } else if (this.tab === 'log') {
          LogView({
            onOpenPass: (id: string) => this.openResult(id, 'review', false, 0),
            onOpenDay: (k: string) => this.openDay(k),
            onDelete: (id: string) => {
              this.openConfirm('删除这条航迹？', '删除后无法恢复，对应的留言、标签也会一起消失。', '删除', 'del', id);
            }
          })
        } else if (this.tab === 'stars') {
          StarsView({
            onOpenStory: () => this.openText('COLLECT · 88', '极夜航线', STORY, '合上杂志')
          })
        } else {
          MeView({
            onEditName: () => {
              this.openInput('CALLSIGN', '怎么称呼你？', '只显示在本机，最多 8 个字。', db().profile.name, false, 8, 'name');
            },
            onChangePass: () => {
              this.openInput('PASSCODE', '输入当前口令', '先确认是你本人。', '', true, 4, 'passOld');
            },
            onExport: () => this.openExport(),
            onDisclaimer: () => this.openText('18+ · NOT MEDICAL', '免责声明', DISCLAIMER, '我知道了'),
            onWipe: () => {
              this.openConfirm('清空全部航迹？', '所有记录、留言、星图进度与星尘都会消失，找不回来。口令和昵称会保留。', '全部清空', 'wipe', '');
            }
          })
        }
      }
      .width('100%')
      .height('100%')
      .padding({ bottom: 84 })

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
        .backgroundColor('rgba(26,26,28,0.94)')
        .border({ width: 1, color: 'rgba(255,255,255,0.08)' })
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
        .onClick(() => {
          this.ov = '';
        })

      if (this.ov === 'record') {
        RecordSheet({
          onClose: () => {
            this.ov = '';
          },
          onSaved: (idx: number, lit: boolean, dust: number) => this.onRecordSaved(idx, lit, dust)
        })
      } else if (this.ov === 'result') {
        ResultSheet({
          entryId: this.resId,
          mode: this.resMode,
          lit: this.resLit,
          dust: this.resDust,
          onClose: () => {
            this.ov = '';
          }
        })
      } else if (this.ov === 'day') {
        DaySheet({
          dayKeyStr: this.dayKeyStr,
          onClose: () => {
            this.ov = '';
          },
          onOpenEntry: (id: string) => this.openDayEntry(id)
        })
      } else if (this.ov === 'skins') {
        SkinsSheet({
          onClose: () => {
            this.ov = '';
          },
          onBuy: (id: string, name: string, price: number) => this.confirmBuy(id, name, price)
        })
      } else if (this.ov === 'report') {
        ReportSheet({
          onClose: () => {
            this.ov = '';
          }
        })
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
        .onClick(() => {
          this.txOpen = false;
        })

      TextSheet({
        kicker: this.txKicker,
        title: this.txTitle,
        body: this.txBody,
        note: this.txNote,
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
          this.txOpen = false;
        }
      })
    }
    .width('100%')
    .height('100%')
    .zIndex(50)
  }

  build() {
    Stack() {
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
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#000000')
  }
}
