import { preferences } from '@kit.ArkData';
import { common, ConfigurationConstant, Want } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { UIContext, curves } from '@kit.ArkUI';
import { vibrator } from '@kit.SensorServiceKit';
import { media } from '@kit.MediaKit';
import { audio } from '@kit.AudioKit';
import { fileIo as fs } from '@kit.CoreFileKit';

export interface Entry {
  id: string;
  ts: number;
  dur: number;
  mood: number;
  tags: string[];
  note: string;
  site: string;
  /** 网页快捷起飞时记录的具体页面网址（如某个视频页），普通记录为空串。 */
  url: string;
  dest: string;
  gate: string;
  seat: string;
  hideTime: boolean;
  img: string;
}

export interface Profile {
  name: string;
  pass: string;
  /** 是否开启解锁口令；关闭后打开应用不再验证口令（计算器外壳也一并不再上锁）。 */
  passOn: boolean;
  shell: boolean;
  sound: boolean;
  age: number;
  gender: string;
  /** 头像：空 = 昵称首字渐变；"lv01".."lv11" = 内置鹿等级头像；其余为相册导入的本地图片路径。 */
  avatar: string;
}

export interface DB {
  v: number;
  onboarded: boolean;
  profile: Profile;
  entries: Entry[];
  sites: string[];
  trash: string[];
  sage: string[];
  siteNames: Record<string, string>;
  siteApps: Record<string, string>;
  siteAppNames: Record<string, string>;
  stardust: number;
  skin: string;
  owned: string[];
  day: boolean;
  /** 显示模式：day 白天 / night 黑夜 / auto 跟随系统。 */
  dayMode: string;
  fortuneDate: string;
  fortuneIdx: number;
  restored: number;
  achReady: boolean;
  achSeen: string[];
}

export interface SkinDef {
  id: string;
  name: string;
  desc: string;
  price: number;
}

export interface SkinPalette {
  l1: string;
  l2: string;
  l3: string;
  l4: string;
  st: string;
  am1: string;
  am2: string;
  am3: string;
  am4: string;
  bg1: string;
  bg2: string;
  accent: string;
  accentInk: string;
  accentSoft: string;
  accentDeep: string;
  accentRgb: string;
  hero: Array<[string, number]>;
  art: Array<[string, number]>;
}

export interface Achievement {
  id: string;
  name: string;
  condition: string;
  target: number;
  value: number;
  icon: string;
  hidden: boolean;
}

export interface SiteStat {
  site: string;
  name: string;
  count: number;
  last: number;
}

export interface WeekDay {
  key: string;
  label: string;
  count: number;
  ts: number;
  today: boolean;
}

export interface WeekInfo {
  days: WeekDay[];
  total: number;
  topPeriod: string;
  topMood: string;
  dust: number;
}

export interface GrowthLevel {
  level: number;
  name: string;
  at: number;
  quote: string;
}

export interface GrowthInfo {
  level: number;
  name: string;
  nextAt: number;
  nextName: string;
  pct: number;
  quote: string;
  days: number;
}

/** 鹿角成长 11 阶：称号 / 所需起飞天数 / 梗句（斗破苍穹原文微改）。 */
export const GROWTH_LEVELS: GrowthLevel[] = [
  { level: 1, name: '鹿之气', at: 0, quote: '鹿之力，三段！' },
  { level: 2, name: '鹿者', at: 3, quote: '三十年河东，三十年河西，莫欺少年鹿穷！' },
  { level: 3, name: '鹿师', at: 7, quote: '幼鹿已长，当空而舞，年少不狂枉少年。' },
  { level: 4, name: '大鹿师', at: 14, quote: '一头咬人的鹿并不可怕，可怕的是，这头鹿，懂得隐忍……' },
  { level: 5, name: '鹿灵', at: 30, quote: '这种天赋，就算是放眼整个鹿气大陆，都是凤毛麟角的存在。' },
  { level: 6, name: '鹿王', at: 60, quote: '此鹿不可留，待我回族定要带强者将其铲除。' },
  { level: 7, name: '鹿皇', at: 100, quote: '每一个级别都是一道难以跨越的鸿沟，很多鹿都是停留在这个级别一辈子都无法突破。' },
  { level: 8, name: '鹿宗', at: 150, quote: '鹿宗强者，恐怖如斯！' },
  { level: 9, name: '鹿尊', at: 220, quote: '鹿尊强者，竟然恐怖如斯！' },
  { level: 10, name: '鹿圣', at: 300, quote: '为得鹿角洒热血，我命由我不由天！' },
  { level: 11, name: '鹿帝', at: 365, quote: '吾以鹿帝之名，赦天下美梦，听本帝号令！' }
];

export interface DestinationStat {
  name: string;
  count: number;
  last: number;
  id: string;
}

export interface WeeklyChallenge {
  name: string;
  value: number;
  target: number;
  done: boolean;
  pct: number;
}

export const APP_VERSION: string = '2.1.35';

/**
 * 全应用统一的弹窗 / 半窗滑动曲率（对齐 iOS 半窗的 cubic-bezier(0.32, 0.72, 0, 1)），
 * 与安卓 ui/components/Motion.kt 的 SheetSlideCurve 保持一致：
 * 起步轻盈、快速滑入后缓缓停稳，收回时同一条曲线更短更快。
 * 底部半窗、确认 / 输入弹层、添加路线半窗、应用内网页层与成就顶部弹窗全部共用。
 */
export const SHEET_IN_MS: number = 360;
export const SHEET_OUT_MS: number = 240;

export function slideCurve(): curves.ICurve {
  return curves.cubicBezierCurve(0.32, 0.72, 0, 1);
}

export const C_DANGER = '#FF453A';

export const MOODS: string[] = ['', '有点空', '平静', '回神', '松弛', '尽兴'];
/** 心情档位标签（去掉 0 档的占位空串，滑条用 0..4）。 */
export const MOOD_LABELS: string[] = ['有点空', '平静', '回神', '松弛', '尽兴'];
export const DURS: number[] = [10, 20, 30, 45, 60];
export const TAGS: string[] = ['熬夜', '解压', '睡前', '晨间', '无聊', '想念'];
export const WD: string[] = ['周日', '周一', '周二', '周三', '周四', '周五', '周六'];
export const DEST: string[] = ['梦乡', '被窝', '云层之上', '贤者时间', '明天再说', '手机充电中', '月亮背面', '无网区', '热水澡', '凌晨电台', '棉花云', '软沙发', '慢车道', '甜筒星', '空教室', '海平面', '蓝屏前', '凌晨三点', '自然醒', '下个周末'];
export const GATES: string[] = ['被窝', '床尾', '沙发', '窗边', '阳台', '书桌', '浴室门口', '地毯'];
export const SEATS: string[] = ['1A', '2A', '2F', '3C', '4A', '5B', '6D', '7F'];

export const SKINS: SkinDef[] = [
  { id: 'moss', name: '苔藓号', desc: '初始涂装', price: 0 },
  { id: 'aurora', name: '极光号', desc: '星尘兑换', price: 180 },
  { id: 'tangyuan', name: '汤圆号', desc: '冬季限定', price: 220 },
  { id: 'neon', name: '霓虹号', desc: '星尘兑换', price: 260 }
];

/**
 * 黑夜模式调色板（对应 iOS 深色系统色）：
 * 背景近纯黑只带一层极轻的涂装色晕，卡片由系统灰（#1C1C1E / #2C2C2E）承担，
 * 涂装的主要区分交给强调色（Apple 系统色）与艺术品渐变。
 */
export const PALETTES: Record<string, SkinPalette> = {
  // 苔藓号：Apple systemGreen + systemYellow
  'moss': {
    l1: '#0F2A1D', l2: '#23945A', l3: '#5BE38C', l4: '#FFD60A', st: '#5BE38C',
    am1: '#30D158', am2: '#FFD60A', am3: '#40C8E0', am4: '#8FE388',
    bg1: '#0B0C0B', bg2: '#101712',
    accent: '#30D158', accentInk: '#8CEBA8', accentSoft: '#6BE08F', accentDeep: '#1E8A3C', accentRgb: '48,209,88',
    hero: [['#1C7A4A', 0], ['#0B2418', 0.85]],
    art: [['#5BE38C', 0], ['#1C8A52', 0.52], ['#0B2B1C', 1]]
  },
  // 极光号：Apple systemBlue / systemCyan / systemIndigo
  'aurora': {
    l1: '#0B1B3F', l2: '#1F6FEB', l3: '#64D2FF', l4: '#BF5AF2', st: '#64D2FF',
    am1: '#0A84FF', am2: '#64D2FF', am3: '#5E5CE6', am4: '#30B0C7',
    bg1: '#0A0B0E', bg2: '#0E1524',
    accent: '#0A84FF', accentInk: '#8FD0FF', accentSoft: '#6FB8FF', accentDeep: '#0B5FD6', accentRgb: '10,132,255',
    hero: [['#1D4FD7', 0], ['#0A1535', 0.85]],
    art: [['#64D2FF', 0], ['#2A6BF0', 0.52], ['#0B1B45', 1]]
  },
  // 汤圆号：Apple systemOrange / systemPink / systemYellow
  'tangyuan': {
    l1: '#33150D', l2: '#C94C24', l3: '#FF9F0A', l4: '#FFD60A', st: '#FFB340',
    am1: '#FF9F0A', am2: '#FF375F', am3: '#FFD60A', am4: '#FF8A5C',
    bg1: '#0C0A09', bg2: '#19120E',
    accent: '#FF9F0A', accentInk: '#FFC266', accentSoft: '#FFB340', accentDeep: '#CC6A00', accentRgb: '255,159,10',
    hero: [['#D95B2E', 0], ['#33150D', 0.85]],
    art: [['#FFB340', 0], ['#D9582B', 0.55], ['#3A1B10', 1]]
  },
  // 霓虹号：Apple systemPurple / systemPink / systemCyan
  'neon': {
    l1: '#1B0E33', l2: '#8E44EC', l3: '#64D2FF', l4: '#FF7AA8', st: '#64D2FF',
    am1: '#BF5AF2', am2: '#FF375F', am3: '#64D2FF', am4: '#5E5CE6',
    bg1: '#0B0A0F', bg2: '#151024',
    accent: '#BF5AF2', accentInk: '#DA8FFF', accentSoft: '#CF7CF5', accentDeep: '#8944AB', accentRgb: '191,90,242',
    hero: [['#8A3BEB', 0], ['#1A0D31', 0.85]],
    art: [['#64D2FF', 0], ['#9A4CF0', 0.52], ['#1B0E33', 1]]
  }
};

/** 白天模式：浅色系统底（近白 / 系统灰 6） + 低饱和粉彩 hero / art + 同色相深强调色。 */
export const DAY_PALETTES: Record<string, SkinPalette> = {
  // 苔藓号 · 日间：白底薄荷绿
  'moss': {
    l1: '#1E7A3F', l2: '#34C759', l3: '#8FE3AC', l4: '#FFD966', st: '#8FE3AC',
    am1: '#B8EBC9', am2: '#FFE8A3', am3: '#B8E8E0', am4: '#D6EDC2',
    bg1: '#F7F7F3', bg2: '#EDF4EF',
    accent: '#248A3D', accentInk: '#1D6E33', accentSoft: '#34C759', accentDeep: '#14612C', accentRgb: '36,138,61',
    hero: [['#E6F5EA', 0], ['#F2F7EE', 0.6], ['#FAF1DA', 1]],
    art: [['#E4F7EB', 0], ['#B2EAC8', 0.55], ['#5CC98A', 1]]
  },
  // 极光号 · 日间：冷白晨蓝
  'aurora': {
    l1: '#1A4FBF', l2: '#3B8BFF', l3: '#8FD3FF', l4: '#D9CCFF', st: '#8FD3FF',
    am1: '#B7D3FF', am2: '#BFE9FF', am3: '#CFCCFF', am4: '#BDE6F0',
    bg1: '#F6F7FA', bg2: '#EAF1FC',
    accent: '#007AFF', accentInk: '#0062CC', accentSoft: '#4DA3FF', accentDeep: '#0050B3', accentRgb: '0,122,255',
    hero: [['#DFEBFF', 0], ['#E9F4FF', 0.58], ['#EEE8FF', 1]],
    art: [['#E3F2FF', 0], ['#A8D2FF', 0.55], ['#5B93F5', 1]]
  },
  // 汤圆号 · 日间：暖白杏橙
  'tangyuan': {
    l1: '#A93A1B', l2: '#E8663F', l3: '#FFB08A', l4: '#FFE3BC', st: '#FFC79E',
    am1: '#FFD3B0', am2: '#FFC2CC', am3: '#FFE7A8', am4: '#FFCBB8',
    bg1: '#FBF8F4', bg2: '#F9EFE4',
    accent: '#FF9500', accentInk: '#B25000', accentSoft: '#FFB340', accentDeep: '#C93400', accentRgb: '255,149,0',
    hero: [['#FFE3CC', 0], ['#FFF1DF', 0.58], ['#FFF8EE', 1]],
    art: [['#FFE8D6', 0], ['#FFC29B', 0.55], ['#F08050', 1]]
  },
  // 霓虹号 · 日间：雾白淡紫
  'neon': {
    l1: '#6A2BB5', l2: '#AF52DE', l3: '#D4B5FF', l4: '#FFC2E0', st: '#BFE9FF',
    am1: '#DCC6FF', am2: '#FFC9DC', am3: '#C4EDFF', am4: '#D4CCFF',
    bg1: '#FAF8FC', bg2: '#F2EBFD',
    accent: '#AF52DE', accentInk: '#8E34C4', accentSoft: '#C77DF0', accentDeep: '#7A2BA0', accentRgb: '175,82,222',
    hero: [['#F0DFFF', 0], ['#EFE6FF', 0.55], ['#E3F2FF', 1]],
    art: [['#F6E0FF', 0], ['#CFA8FF', 0.55], ['#9256E8', 1]]
  }
};

/** 日志缩略图装饰渐变 · 日间亮色版（配深色字）。 */
export const LOG_ART_DAY: Array<Array<[string, number]>> = [
  [['#DCE9FF', 0], ['#B3CEFF', 1]],
  [['#FFE1E8', 0], ['#FFB8C8', 1]],
  [['#D8F6E8', 0], ['#A8E8CB', 1]],
  [['#EEE4FF', 0], ['#D2BEFF', 1]]
];

/** 日志缩略图渐变：白天用亮色版，黑夜用原版。 */
export function logArtOf(dest: string, _rev?: number): Array<[string, number]> {
  const list = isDay() ? LOG_ART_DAY : LOG_ART;
  return list[logArtIndex(dest) % list.length];
}

export const LOG_ART: Array<Array<[string, number]>> = [
  [['#4E8CFF', 0], ['#1F2F6E', 1]],
  [['#FF6B8C', 0], ['#7A1733', 1]],
  [['#3CD48A', 0], ['#0E4D36', 1]],
  [['#B07CFF', 0], ['#3F2078', 1]]
];

/** 目的地收集卡片渐变 · 日间粉彩版（配深色字）。 */
export const DEST_ART_DAY: Array<Array<[string, number]>> = [
  [['#D9F7E3', 0], ['#A8E6BF', 1]],
  [['#DCE9FF', 0], ['#A8C8FF', 1]],
  [['#FFE0E6', 0], ['#FFB3C4', 1]],
  [['#EEE3FF', 0], ['#C6AEFF', 1]]
];

/** 目的地收集卡片渐变 · 夜间深色版。 */
export const DEST_ART: Array<Array<[string, number]>> = [
  [['#2E9E5B', 0], ['#0B3B26', 1]],
  [['#2563EB', 0], ['#0E2159', 1]],
  [['#E0526E', 0], ['#4A1424', 1]],
  [['#8E44EC', 0], ['#23103F', 1]]
];

export const DISCLAIMER = '「鹿了吗」是一款私密记录与娱乐向收集应用，适合 18 岁及以上成年人使用。\n\n1. 应用内所有内容仅供自我记录与娱乐，不构成任何医疗、心理或健康建议，也不可作为任何医疗或健康评估的凭证。\n\n2. 我们不提供诊断、治疗、疗效或改善承诺；如果你对自己的身体或情绪有真实困扰，请咨询专业医生或心理咨询师。\n\n3. 所有记录数据只保存在你的设备本地，不上传、无账号体系；读取路线图标时会向对应网站请求 favicon，不会发送你的记录内容。卸载应用或清除数据后，航迹将永久消失。\n\n4. 口令仅用于防止他人误看，属于本机便利性保护，不提供额外的加密安全保证。\n\n5. 登机牌为娱乐性原创设计，与任何真实航空公司无关。\n\n6. 作者：Humour　开源仓库：';

export const AUTHOR_NAME: string = 'Humour';
export const REPO_URL: string = 'https://github.com/Humour213/deerly';

let store: DB = defaultDB();
let pref: preferences.Preferences | null = null;
let uiRef: UIContext | null = null;
let abilityCtx: common.UIAbilityContext | undefined = undefined;
let soundPool: media.SoundPool | null = null;
let dingId: number = -1;
let starId: number = -1;

AppStorage.setOrCreate('rev', 0);
AppStorage.setOrCreate('toastMsg', '');
AppStorage.setOrCreate('toastSeq', 0);

export function defaultDB(): DB {
  return {
    v: 1,
    onboarded: false,
    profile: { name: '机长', pass: '', passOn: true, shell: true, sound: true, age: 0, gender: '', avatar: '' },
    entries: [],
    sites: [],
    trash: [],
    sage: [],
    siteNames: {},
    siteApps: {},
    siteAppNames: {},
    stardust: 0,
    skin: 'moss',
    owned: ['moss'],
    day: false,
    dayMode: 'night',
    fortuneDate: '',
    fortuneIdx: -1,
    restored: 0,
    achReady: false,
    achSeen: []
  };
}

export function db(): DB {
  return store;
}

export function infiniteDust(): boolean {
  return !!(store.profile && String(store.profile.name || '').trim().toLowerCase() === 'humour');
}

export function dustText(): string {
  return infiniteDust() ? '∞' : String(store.stardust || 0);
}

export function touch(): void {
  const n: number = AppStorage.get<number>('rev') ?? 0;
  AppStorage.setOrCreate('rev', n + 1);
}

/** 异步落盘并返回真实结果；只有返回 true 才能提示「已保存」。 */
export async function saveAsync(): Promise<boolean> {
  touch();
  const p = pref;
  if (!p) {
    return false;
  }
  try {
    const raw: string = JSON.stringify(store);
    await p.put('db', raw);
    await p.flush();
    // 落盘成功后自动写一份本机备份（滚动两代），换机/误删时可恢复。
    writeAutoBackup(raw);
    return true;
  } catch (err) {
    return false;
  }
}

export function save(): void {
  saveAsync();
}

export function encodeDb(): string {
  return JSON.stringify(store);
}

/** 解析备份 JSON（不改动当前数据）；无效或版本不符时返回 null。 */
export function parseDb(raw: string): DB | null {
  if (!raw || raw.length === 0) {
    return null;
  }
  try {
    const parsed = JSON.parse(raw) as DB;
    if (parsed && parsed.v === 1) {
      return normalize(parsed);
    }
  } catch (err) {
  }
  return null;
}

/** 用备份内容覆盖当前数据并落盘；失败时恢复原数据。 */
export async function importDb(raw: string): Promise<boolean> {
  const parsed: DB | null = parseDb(raw);
  if (!parsed) {
    return false;
  }
  const backup: DB = store;
  store = parsed;
  const ok: boolean = await saveAsync();
  if (!ok) {
    store = backup;
  }
  return ok;
}

function autoBackupPath(): string {
  return abilityCtx ? (abilityCtx.filesDir + '/deerly_auto_backup.json') : '';
}

function autoBackupPrevPath(): string {
  return abilityCtx ? (abilityCtx.filesDir + '/deerly_auto_backup_prev.json') : '';
}

/** 每次成功落盘后写一份自动备份，并保留上一份。 */
export function writeAutoBackup(json: string): void {
  const p = autoBackupPath();
  if (p === '') {
    return;
  }
  try {
    const prev = autoBackupPrevPath();
    if (fs.accessSync(p)) {
      fs.copyFileSync(p, prev);
    }
    const file = fs.openSync(p, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE | fs.OpenMode.TRUNC);
    try {
      fs.writeSync(file.fd, json);
    } finally {
      fs.closeSync(file);
    }
  } catch (err) {
  }
}

/** 读取最近一次自动备份；不存在时返回空串。 */
export function readAutoBackup(): string {
  const p = autoBackupPath();
  if (p === '' || !fs.accessSync(p)) {
    return '';
  }
  try {
    return fs.readTextSync(p);
  } catch (err) {
    return '';
  }
}

/** 读取上一份自动备份（最新一份损坏时的兜底）。 */
export function readAutoBackupPrev(): string {
  const p = autoBackupPrevPath();
  if (p === '' || !fs.accessSync(p)) {
    return '';
  }
  try {
    return fs.readTextSync(p);
  } catch (err) {
    return '';
  }
}

/** 桌面小组件点击「记录」后置位，Index 启动时读取并打开记录面板。 */
let pendingOpenRecord: boolean = false;

export function setPendingOpenRecord(v: boolean): void {
  pendingOpenRecord = v;
}

export function consumePendingOpenRecord(): boolean {
  const v = pendingOpenRecord;
  pendingOpenRecord = false;
  return v;
}

export async function initStore(ctx: common.UIAbilityContext): Promise<void> {
  try {
    pref = await preferences.getPreferences(ctx, 'deerly');
    const raw = await pref.get('db', '') as string;
    if (raw && raw.length > 0) {
      const parsed = JSON.parse(raw) as DB;
      if (parsed && parsed.v === 1) {
        store = normalize(parsed);
        // 数据是异步读出来的：读完立刻 touch 一次，让背景与各页按已保存的涂装重绘，而不是停在默认苔藓号。
        touch();
        return;
      }
    }
  } catch (err) {
  }
  store = defaultDB();
  touch();
}

function normalize(d: DB): DB {
  if (!d.entries) {
    d.entries = [];
  }
  if (!d.sites) {
    d.sites = [];
  }
  d.sites = d.sites.filter((v: string) => v !== '').slice(0, 100);
  if (!d.trash) {
    d.trash = [];
  }
  d.trash = d.trash.filter((v: string) => v !== '').slice(0, 100);
  if (!d.sage) {
    d.sage = [];
  }
  d.sage = d.sage.filter((v: string) => v !== '').slice(0, 100);
  if (!d.siteNames) {
    d.siteNames = {};
  }
  if (!d.siteApps) {
    d.siteApps = {};
  }
  if (!d.siteAppNames) {
    d.siteAppNames = {};
  }
  if (!d.owned || d.owned.length === 0) {
    d.owned = ['moss'];
  }
  if (!d.profile) {
    d.profile = { name: '机长', pass: '', passOn: true, shell: true, sound: true, age: 0, gender: '', avatar: '' };
  }
  if (typeof d.profile.passOn !== 'boolean') {
    // 旧数据没有 passOn 字段时默认开启，保持原来「每次打开都要验证口令」的行为。
    d.profile.passOn = true;
  }
  if (typeof d.profile.shell !== 'boolean') {
    d.profile.shell = true;
  }
  if (typeof d.profile.sound !== 'boolean') {
    d.profile.sound = true;
  }
  if (typeof d.profile.age !== 'number') {
    d.profile.age = 0;
  }
  if (typeof d.profile.gender !== 'string' || GENDER_OPTIONS.indexOf(d.profile.gender) < 0) {
    // 旧版自由填写 / 旧选项的数据不再有效，重置为未填，重新从四个固定选项里选。
    d.profile.gender = '';
  }
  if (typeof d.profile.avatar !== 'string') {
    d.profile.avatar = '';
  }
  if (d.profile.avatar !== '' && avatarPreset(d.profile.avatar) === 0 && d.profile.avatar.indexOf('/imgs/') < 0) {
    d.profile.avatar = '';
  }
  if (!d.skin) {
    d.skin = 'moss';
  }
  if (typeof d.stardust !== 'number') {
    d.stardust = 0;
  }
  if (typeof d.day !== 'boolean') {
    d.day = false;
  }
  if (d.dayMode !== 'day' && d.dayMode !== 'night' && d.dayMode !== 'auto') {
    // 旧数据没有 dayMode：按已保存的白天 / 黑夜落地为固定模式。
    d.dayMode = d.day ? 'day' : 'night';
  }
  if (typeof d.restored !== 'number' || d.restored < 0) {
    d.restored = 0;
  }
  if (!Array.isArray(d.achSeen)) {
    d.achSeen = [];
  }
  if (typeof d.achReady !== 'boolean') {
    d.achReady = false;
  }
  for (let i = 0; i < d.entries.length; i++) {
    const e = d.entries[i];
    if (!e.tags) {
      e.tags = [];
    }
    if (!e.img) {
      e.img = '';
    }
    if (typeof e.url !== 'string') {
      e.url = '';
    }
  }
  return d;
}

export function bindUi(ui: UIContext, ctx: common.UIAbilityContext): void {
  uiRef = ui;
  abilityCtx = ctx;
  initSound(ctx);
}

export function toast(msg: string): void {
  AppStorage.setOrCreate('toastMsg', String(msg || ''));
  const n: number = AppStorage.get<number>('toastSeq') ?? 0;
  AppStorage.setOrCreate('toastSeq', n + 1);
}

/** 是否需要解锁口令：开关打开且已设置口令；关闭或口令为空时直接进入主界面。 */
export function lockEnabled(): boolean {
  const p = store.profile;
  return !!p && p.passOn === true && String(p.pass || '') !== '';
}

/** 一次瞬时震动（毫秒）；与提示音开关联动，关闭提示音后一并关闭震动。 */
function buzz(ms: number): void {
  try {
    const dur: number = Math.max(5, Math.min(Number(ms) || 20, 120));
    vibrator.startVibration({ type: 'time', duration: dur }, { usage: 'touch' }).catch((err: BusinessError) => {
    });
  } catch (err) {
  }
}

export function vibrate(ms: number): void {
  if (!store.profile.sound) {
    return;
  }
  buzz(ms);
}

/**
 * 带语义的触感反馈（与提示音共用「提示音与震动」开关）：
 * tap 轻点 / select 选中 / armed 二次滑动到位 / success 保存成功 / warn 需要确认 / error 口令错误 / delete 删除 / achieve 成就达成（三连重震）。
 */
export function haptic(kind: string): void {
  if (!store.profile.sound) {
    return;
  }
  if (kind === 'achieve') {
    // 成就达成：三连重震，存在感最强的一档（与安卓 haptic("achieve") 对齐）。
    try {
      buzz(45);
      setTimeout(() => buzz(70), 70);
      setTimeout(() => buzz(110), 160);
    } catch (err) {
    }
    return;
  }
  let steps: number[][] = [[10, 0]];
  let gap: number = 0;
  if (kind === 'select') {
    steps = [[8, 0]];
  } else if (kind === 'armed') {
    steps = [[15, 0]];
  } else if (kind === 'success') {
    steps = [[16, 0], [24, 0]];
    gap = 55;
  } else if (kind === 'warn') {
    steps = [[24, 0], [24, 0]];
    gap = 48;
  } else if (kind === 'error') {
    steps = [[60, 0], [60, 0]];
    gap = 55;
  } else if (kind === 'delete') {
    steps = [[22, 0], [36, 0]];
    gap = 42;
  }
  try {
    let delay: number = 0;
    for (let i = 0; i < steps.length; i++) {
      const d: number = steps[i][0];
      if (delay <= 0) {
        buzz(d);
      } else {
        setTimeout(() => buzz(d), delay);
      }
      delay += d + gap;
    }
  } catch (err) {
  }
}

async function initSound(ctx: common.UIAbilityContext): Promise<void> {
  try {
    const info: audio.AudioRendererInfo = { usage: audio.StreamUsage.STREAM_USAGE_MUSIC, rendererFlags: 0 };
    soundPool = await media.createSoundPool(2, info);
    const f1 = await ctx.resourceManager.getRawFd('ding.wav');
    dingId = await soundPool.load(f1.fd, f1.offset, f1.length);
    const f2 = await ctx.resourceManager.getRawFd('star.wav');
    starId = await soundPool.load(f2.fd, f2.offset, f2.length);
  } catch (err) {
    soundPool = null;
  }
}

export function beep(kind: string): void {
  try {
    if (!store.profile.sound || !soundPool) {
      return;
    }
    const id: number = kind === 'star' ? starId : dingId;
    if (id >= 0) {
      soundPool.play(id).catch((err: BusinessError) => {
      });
    }
  } catch (err) {
  }
}

export function pad(n: number): string {
  return (n < 10 ? '0' : '') + n;
}

// ---------- 资料：性别选项与头像 ----------

/** 性别固定四选一（与安卓 GENDER_OPTIONS 一致）。 */
export const GENDER_OPTIONS: string[] = ['男', '女', '武装直升机', '沃尔玛购物袋'];

/** 头像预设共 11 个，对应鹿等级 lv01..lv11；返回 0 表示不是预设。 */
export const AVATAR_PRESET_COUNT: number = 11;

export function avatarPresetId(level: number): string {
  return 'lv' + pad(level);
}

export function avatarPreset(avatar: string): number {
  if (!avatar || avatar.length !== 4 || avatar.indexOf('lv') !== 0) {
    return 0;
  }
  const n: number = parseInt(avatar.slice(2), 10);
  if (isNaN(n) || n < 1 || n > AVATAR_PRESET_COUNT) {
    return 0;
  }
  return n;
}

/** 是否为相册导入的本地头像文件（非空且不是预设）。 */
export function isLocalAvatar(avatar: string): boolean {
  return !!avatar && avatarPreset(avatar) === 0;
}

export function pick(arr: string[]): string {
  return arr[Math.floor(Math.random() * arr.length)];
}

export function hash(s: string): string {
  let h: number = 5381;
  for (let i = 0; i < s.length; i++) {
    h = ((h * 33) ^ s.charCodeAt(i)) >>> 0;
  }
  return h.toString(36);
}

export function dayKey(ts: number): string {
  const d = new Date(ts);
  return d.getFullYear() + '-' + pad(d.getMonth() + 1) + '-' + pad(d.getDate());
}

export function todayKey(): string {
  return dayKey(Date.now());
}

export function fmtWhen(ts: number): string {
  const d = new Date(ts);
  return (d.getMonth() + 1) + '.' + pad(d.getDate());
}

export function fmtHM(ts: number): string {
  const d = new Date(ts);
  return pad(d.getHours()) + ':' + pad(d.getMinutes());
}

export function fmtDur(v: number): string {
  if (!v) {
    return '';
  }
  return v >= 60 ? '1 小时+' : v + ' 分钟';
}

export function tripDurationText(ms: number): string {
  const m: number = Math.floor(Math.max(0, Number(ms) || 0) / 60000);
  if (m < 1) {
    return '不到 1 分钟';
  }
  if (m < 60) {
    return m + ' 分钟';
  }
  const h: number = Math.floor(m / 60);
  const r: number = m % 60;
  return r > 0 ? (h + ' 小时 ' + r + ' 分钟') : (h + ' 小时');
}

export function normSite(v: string): string {
  let s: string = String(v || '').trim().toLowerCase();
  if (!s) {
    return '';
  }
  s = s.replace(/^[a-z][a-z0-9+.\-]*:\/\//, '').replace(/^www\./, '');
  s = s.split(/[\s/?#]/)[0].replace(/[。，,]+$/, '');
  if (s.length < 3 || s.indexOf('.') < 0) {
    return '';
  }
  return s.slice(0, 48);
}

export function inTrash(v: string): boolean {
  const t: string[] | undefined = store.trash;
  const g: string[] | undefined = store.sage;
  return (!!t && t.indexOf(v) >= 0) || (!!g && g.indexOf(v) >= 0);
}

export function siteName(v: string): string {
  const names: Record<string, string> | undefined = store.siteNames;
  if (!names) {
    return '';
  }
  const n: string = names[v] || '';
  return n;
}

export function siteLabel(v: string): string {
  const n: string = siteName(v);
  return n !== '' ? n : v;
}

// 登机牌/记录的「目的地」：选了网页就取网页名称（自定义名称优先，否则域名），没选网页才用随机目的地。
export function destFor(site: string, fallback: string): string {
  const s: string = normSite(site);
  return s !== '' ? siteLabel(s) : fallback;
}

export function siteAppId(v: string): string {
  const apps: Record<string, string> | undefined = store.siteApps;
  if (!apps) {
    return '';
  }
  return apps[v] || '';
}

export function siteAppName(v: string): string {
  const names: Record<string, string> | undefined = store.siteAppNames;
  if (!names) {
    return '';
  }
  return names[v] || '';
}

export function setSiteApp(site: string, id: string, name: string): void {
  if (!site) {
    return;
  }
  if (!store.siteApps) {
    store.siteApps = {};
  }
  if (!store.siteAppNames) {
    store.siteAppNames = {};
  }
  const appId: string = String(id || '').trim().slice(0, 120);
  if (appId === '') {
    store.siteApps[site] = '';
    store.siteAppNames[site] = '';
    return;
  }
  const appName: string = String(name || '').trim().slice(0, 16);
  store.siteApps[site] = appId;
  store.siteAppNames[site] = appName !== '' ? appName : appId;
}

// ---------- 派生统计记忆化（按 rev + 当天日期失效）----------
// 各页面 build 与辅助方法里会反复调用下面的统计函数，这里按修订号统一缓存，
// 避免每次重绘都从头扫描全部记录；任何数据/主题变化都会通过 touch() 抬高 rev 触发失效。
let memoRev: number = -1;
let memoDay: string = '';
let memoWeek: WeekInfo | null = null;
let memoGrowth: GrowthInfo | null = null;
let memoFlightDays: number = -1;
let memoAch: Achievement[] | null = null;
let memoPhotos: Entry[] | null = null;
let memoDests: DestinationStat[] | null = null;
let memoChallenges: WeeklyChallenge[] | null = null;
let memoSiteStats: SiteStat[] | null = null;
let memoSites: string[] | null = null;
let memoStreak: number = -1;

/** 缓存是否仍然有效；rev 或自然日变化时清空全部派生缓存。 */
function memoFresh(): boolean {
  const rev: number = AppStorage.get<number>('rev') ?? 0;
  let day: string = '';
  try {
    day = todayKey();
  } catch (err) {
    day = '';
  }
  if (rev === memoRev && day === memoDay) {
    return true;
  }
  memoRev = rev;
  memoDay = day;
  memoWeek = null;
  memoGrowth = null;
  memoFlightDays = -1;
  memoAch = null;
  memoPhotos = null;
  memoDests = null;
  memoChallenges = null;
  memoSiteStats = null;
  memoSites = null;
  memoStreak = -1;
  return false;
}

export function quickSites(): string[] {
  if (memoFresh() && memoSites !== null) {
    return memoSites;
  }
  const seen: string[] = [];
  const out: string[] = [];
  for (let i = store.sites.length - 1; i >= 0 && out.length < 6; i--) {
    const v = store.sites[i];
    if (v && seen.indexOf(v) < 0 && !inTrash(v)) {
      seen.push(v);
      out.push(v);
    }
  }
  const list = store.entries;
  for (let i = list.length - 1; i >= 0 && out.length < 6; i--) {
    const v = list[i].site;
    if (v && seen.indexOf(v) < 0 && !inTrash(v)) {
      seen.push(v);
      out.push(v);
    }
  }
  memoSites = out.slice(0, 3);
  return memoSites;
}

export function siteStats(): SiteStat[] {
  if (memoFresh() && memoSiteStats !== null) {
    return memoSiteStats;
  }
  const list: SiteStat[] = [];
  const map = new Map<string, SiteStat>();
  const entries = store.entries;
  for (let i = 0; i < store.sites.length; i++) {
    const site = store.sites[i];
    if (!site || inTrash(site)) {
      continue;
    }
    if (!map.has(site)) {
      const st: SiteStat = { site: site, name: siteName(site), count: 0, last: 0 };
      map.set(site, st);
      list.push(st);
    }
  }
  for (let i = 0; i < entries.length; i++) {
    const e = entries[i];
    if (!e.site || inTrash(e.site)) {
      continue;
    }
    let st = map.get(e.site);
    if (!st) {
      st = { site: e.site, name: siteName(e.site), count: 0, last: 0 };
      map.set(e.site, st);
      list.push(st);
    }
    st.count++;
    if (e.ts > st.last) {
      st.last = e.ts;
    }
  }
  list.sort((a: SiteStat, b: SiteStat) => {
    return (b.count - a.count) || (b.last - a.last);
  });
  memoSiteStats = list;
  return list;
}

export function addSite(v: string, name: string): boolean {
  if (!v) {
    return false;
  }
  if (store.sites.indexOf(v) < 0) {
    store.sites.push(v);
  }
  if (!store.siteNames) {
    store.siteNames = {};
  }
  if (name) {
    store.siteNames[v] = name;
  }
  store.trash = (store.trash || []).filter((x: string) => x !== v);
  store.sage = (store.sage || []).filter((x: string) => x !== v);
  return true;
}

export function deleteSite(v: string): boolean {
  if (!v) {
    return false;
  }
  store.sites = store.sites.filter((x: string) => x !== v);
  if (!store.trash) {
    store.trash = [];
  }
  if (store.trash.indexOf(v) < 0) {
    store.trash.push(v);
  }
  return true;
}

export function editSite(oldSite: string, newSite: string, name: string): boolean {
  const oldV: string = normSite(oldSite);
  const v: string = normSite(newSite);
  if (!oldV || !v) {
    return false;
  }
  if (!store.siteNames) {
    store.siteNames = {};
  }
  if (v !== oldV && store.sites.indexOf(v) >= 0) {
    return false;
  }
  const nm: string = String(name || '').trim().slice(0, 16);
  if (v !== oldV) {
    const had: boolean = store.sites.indexOf(oldV) >= 0;
    store.sites = store.sites.map((x: string) => x === oldV ? v : x);
    if (had && store.sites.indexOf(v) < 0) {
      store.sites.push(v);
    }
    if (store.siteApps && store.siteApps[oldV]) {
      store.siteApps[v] = store.siteApps[oldV];
      store.siteApps[oldV] = '';
    }
    if (store.siteAppNames && store.siteAppNames[oldV]) {
      store.siteAppNames[v] = store.siteAppNames[oldV];
      store.siteAppNames[oldV] = '';
    }
    const entries: Entry[] = store.entries;
    for (let i = 0; i < entries.length; i++) {
      if (entries[i].site === oldV) {
        entries[i].site = v;
      }
    }
    const oldTrashed: boolean = (store.trash || []).indexOf(oldV) >= 0 || (store.sage || []).indexOf(oldV) >= 0;
    store.trash = (store.trash || []).map((x: string) => x === oldV ? v : x);
    store.sage = (store.sage || []).map((x: string) => x === oldV ? v : x);
    // 正常路线改成一个曾在回收站/反贤者里的地址时，需要像 addSite 一样恢复它，否则列表会把它过滤掉。
    if (!oldTrashed) {
      store.trash = (store.trash || []).filter((x: string) => x !== v);
      store.sage = (store.sage || []).filter((x: string) => x !== v);
    }
    store.siteNames[oldV] = '';
  }
  store.siteNames[v] = nm;
  return true;
}

export function restoreSite(v: string): boolean {
  if (!v) {
    return false;
  }
  const tr: string[] = store.trash || [];
  const sg: string[] = store.sage || [];
  const wasTrashed: boolean = tr.indexOf(v) >= 0 || sg.indexOf(v) >= 0;
  store.trash = tr.filter((x: string) => x !== v);
  store.sage = sg.filter((x: string) => x !== v);
  if (store.sites.indexOf(v) < 0) {
    store.sites.push(v);
  }
  if (wasTrashed) {
    store.restored = (store.restored || 0) + 1;
  }
  return true;
}

export function clearTrash(): number {
  const tr: string[] = (store.trash || []).slice();
  if (!store.sage) {
    store.sage = [];
  }
  for (let i = 0; i < tr.length; i++) {
    if (store.sage.indexOf(tr[i]) < 0) {
      store.sage.push(tr[i]);
    }
  }
  store.trash = [];
  return tr.length;
}

export function restoreSage(): number {
  const back: string[] = (store.sage || []).slice();
  for (let i = 0; i < back.length; i++) {
    restoreSite(back[i]);
  }
  store.sage = [];
  return back.length;
}

export function periodOf(ts: number): string {
  const h = new Date(ts).getHours();
  if (h >= 6 && h < 11) {
    return '清晨';
  }
  if (h >= 11 && h < 18) {
    return '白天';
  }
  if (h >= 18 && h < 24) {
    return '夜里';
  }
  return '凌晨';
}

export function greeting(): string {
  const h = new Date().getHours();
  if (h < 5) {
    return '夜深了';
  }
  if (h < 11) {
    return '早上好';
  }
  if (h < 14) {
    return '中午好';
  }
  if (h < 18) {
    return '下午好';
  }
  return '晚上好';
}

export function dropImg(p: string): void {
  if (!p) {
    return;
  }
  try {
    if (fs.accessSync(p)) {
      fs.unlinkSync(p);
    }
  } catch (err) {
  }
}

export function streakDays(): number {
  if (memoFresh() && memoStreak >= 0) {
    return memoStreak;
  }
  const set: Set<string> = new Set<string>();
  const entries = store.entries;
  for (let i = 0; i < entries.length; i++) {
    set.add(dayKey(entries[i].ts));
  }
  const d = new Date();
  if (!set.has(dayKey(d.getTime()))) {
    d.setDate(d.getDate() - 1);
  }
  let n: number = 0;
  while (set.has(dayKey(d.getTime())) && n < 999) {
    n++;
    d.setDate(d.getDate() - 1);
  }
  memoStreak = n;
  return n;
}

export function frequencyReference(age: number): number {
  const a: number = Math.max(18, Math.min(65, age || 30));
  const perYear: number = a <= 25 ? 80 : 80 - (a - 25) * 60 / 40;
  return perYear / 52;
}

function poissonCdf(k: number, lambda: number): number {
  if (k <= 0) {
    return 0;
  }
  let term: number = Math.exp(-lambda);
  let sum: number = term;
  for (let i: number = 1; i <= k; i++) {
    term *= lambda / i;
    sum += term;
  }
  return Math.min(1, sum);
}

export function beatPercent(): number {
  const total: number = weekInfo().total;
  const age: number = store.profile.age || 0;
  const v: number = Math.round(poissonCdf(total - 1, frequencyReference(age)) * 100);
  return Math.max(0, Math.min(99, v));
}

export function beatText(): string {
  const age: number = store.profile.age || 0;
  return '本周 ' + weekInfo().total + ' 次 · 约打败 ' + beatPercent() + '% 同龄人' +
    (age > 0 ? ('（' + age + ' 岁）') : '（按 30 岁参考）');
}

export function frequencyText(): string {
  const total: number = weekInfo().total;
  const age: number = store.profile.age || 0;
  const ratio: number = total / frequencyReference(age);
  const level: string = total === 0 ? '本周休整' : ratio < 0.5 ? '低于参考' : ratio <= 1.5 ? '接近参考' : ratio <= 2.5 ? '高于参考' : '远高于参考';
  return '本周 ' + total + ' 次 · ' + level + (age > 0 ? ('（' + age + ' 岁）') : '');
}

export const FREQ_REF_SOURCE: string = '这里比较的是最近 7 天的记录次数，不计算单次时长，也不生成“打败同龄人”百分比。\n\n' +
  '参考数据：Twenge, Sherman & Wells（2017），Declines in Sexual Frequency among American Adults, 1989–2014，Archives of Sexual Behavior 46(8): 2389–2401。基于美国综合社会调查（GSS），N = 26,620。论文报告：25 岁前后约 80 次/年，65 岁约 20 次/年。\n\n' +
  '应用把这两个已发表锚点按年龄线性插值，18–25 岁使用 80 次/年，66 岁以上使用 20 次/年，再换算为每周。未填年龄时按 30 岁参考显示，但结果不标注同龄人。\n\n' +
  '“低于 / 接近 / 高于 / 远高于参考”是应用自定义的娱乐分档（以参考值的 0.5、1.5、2.5 倍为界），不是论文原文分档，也不是同龄人百分位、正常范围或健康建议。调查来自 1989–2014 年的美国自我报告数据，存在文化与年代差异。\n\n' +
  'DOI：10.1007/s10508-017-0953-1';

export const FREQUENCY_SOURCE: string = '“约打败 XX% 同龄人”是娱乐估算：用最近 7 天的记录次数，对照论文给出的同年龄段平均频率，按泊松分布模型计算“低于本周次数”的概率。它只表示相对高低，不是真实百分位、正常范围或健康建议。\n\n' +
  '参考数据：Twenge, Sherman & Wells（2017），Declines in Sexual Frequency among American Adults, 1989–2014，Archives of Sexual Behavior 46(8): 2389–2401。基于美国综合社会调查（GSS），N = 26,620。论文报告：25 岁前后约 80 次/年，65 岁约 20 次/年。\n\n' +
  '应用把这两个已发表锚点按年龄线性插值，18–25 岁使用 80 次/年，66 岁以上使用 20 次/年，再换算为每周；未填年龄时按 30 岁参考。泊松分布只是把“平均值”换算成周次数概率的简化模型，论文并未给出百分位表。\n\n' +
  '调查来自 1989–2014 年的美国自我报告数据，存在文化与年代差异，请勿用于医疗或自我评价。\n\n' +
  'DOI：10.1007/s10508-017-0953-1';

export function growthInfo(): GrowthInfo {
  if (memoFresh() && memoGrowth !== null) {
    return memoGrowth;
  }
  const days: number = flightDays();
  let idx: number = 0;
  for (let i = 0; i < GROWTH_LEVELS.length; i++) {
    if (days >= GROWTH_LEVELS[i].at) idx = i;
  }
  const cur = GROWTH_LEVELS[idx];
  const hasNext: boolean = idx + 1 < GROWTH_LEVELS.length;
  const nextAt: number = hasNext ? GROWTH_LEVELS[idx + 1].at : cur.at;
  const nextName: string = hasNext ? GROWTH_LEVELS[idx + 1].name : '';
  const pct: number = hasNext ? Math.min(100, Math.max(0, Math.round((days - cur.at) / (nextAt - cur.at) * 100))) : 100;
  memoGrowth = { level: cur.level, name: cur.name, nextAt: nextAt, nextName: nextName, pct: pct, quote: cur.quote, days: days };
  return memoGrowth;
}

export function entriesWithPhotos(): Entry[] {
  if (memoFresh() && memoPhotos !== null) {
    return memoPhotos;
  }
  memoPhotos = store.entries.filter((e: Entry) => e.img !== '').slice().reverse();
  return memoPhotos;
}

export function destinationStats(): DestinationStat[] {
  if (memoFresh() && memoDests !== null) {
    return memoDests;
  }
  const map: Map<string, DestinationStat> = new Map<string, DestinationStat>();
  for (let i = 0; i < store.entries.length; i++) {
    const e: Entry = store.entries[i];
    if (!e.dest) continue;
    const old: DestinationStat | undefined = map.get(e.dest);
    if (!old) {
      map.set(e.dest, { name: e.dest, count: 1, last: e.ts, id: e.id });
    } else {
      old.count++;
      if (e.ts >= old.last) { old.last = e.ts; old.id = e.id; }
    }
  }
  const out: DestinationStat[] = Array.from(map.values());
  out.sort((a: DestinationStat, b: DestinationStat) => b.count - a.count || b.last - a.last);
  memoDests = out;
  return out;
}

export function weeklyChallenges(): WeeklyChallenge[] {
  if (memoFresh() && memoChallenges !== null) {
    return memoChallenges;
  }
  const start: number = weekInfo().days[0].ts;
  let notes: number = 0, photos: number = 0, morning: number = 0;
  for (let i = 0; i < store.entries.length; i++) {
    const e: Entry = store.entries[i];
    if (e.ts < start) continue;
    if (e.note) notes++;
    if (e.img) photos++;
    const h: number = new Date(e.ts).getHours();
    if (h >= 5 && h < 9) morning++;
  }
  const total: number = weekInfo().total;
  const vals: number[] = [total, notes, photos, morning, total];
  const targets: number[] = [3, 2, 1, 1, 7];
  const names: string[] = ['本周起飞 3 次', '写下 2 条留言', '添加 1 张照片', '留下 1 次晨间记录', '本周起飞 7 次'];
  const out: WeeklyChallenge[] = [];
  for (let i = 0; i < names.length; i++) {
    const value: number = Math.min(vals[i], targets[i]);
    out.push({ name: names[i], value: value, target: targets[i], done: value >= targets[i], pct: Math.round(value / targets[i] * 100) });
  }
  memoChallenges = out;
  return out;
}

export function achievements(): Achievement[] {
  if (memoFresh() && memoAch !== null) {
    return memoAch;
  }
  const entries = store.entries;
  const byDay = new Map<string, number>();
  const periodsByDay = new Map<string, Set<string>>();
  const destSet = new Set<string>();
  const times: number[] = [];
  let early = 0;
  let late = 0;
  let deep03 = 0;
  let morning08 = 0;
  let workTime = 0;
  let notes = 0;
  let longNote = 0;
  let photos = 0;
  let longFlights = 0;
  let quick10 = 0;
  let sageDest = 0;
  let laterDest = 0;
  let bestDay = 0;
  let weekBest = 0;
  const weekStart = new Date();
  weekStart.setHours(0, 0, 0, 0);
  weekStart.setDate(weekStart.getDate() - 6);
  for (let i = 0; i < entries.length; i++) {
    const e = entries[i];
    const k = dayKey(e.ts);
    byDay.set(k, (byDay.get(k) ?? 0) + 1);
    const d = new Date(e.ts);
    const h = d.getHours();
    const wd = d.getDay();
    if (h >= 5 && h < 9) early++;
    if (h >= 0 && h < 5) late++;
    if (h >= 0 && h < 3) deep03++;
    if (h >= 5 && h < 8) morning08++;
    if (wd >= 1 && wd <= 5 && h >= 9 && h < 18) workTime++;
    if (e.note) {
      notes++;
      if (e.note.trim().length >= 100) longNote++;
    }
    if (e.img) photos++;
    if (e.dur >= 60) longFlights++;
    if (e.dur > 0 && e.dur <= 10) quick10++;
    if (e.ts >= weekStart.getTime()) weekBest++;
    if (e.dest === '贤者时间') sageDest++;
    if (e.dest === '明天再说') laterDest++;
    if (e.dest) destSet.add(e.dest);
    let ps: Set<string> | undefined = periodsByDay.get(k);
    if (!ps) {
      ps = new Set<string>();
      periodsByDay.set(k, ps);
    }
    ps.add(periodOf(e.ts));
    times.push(e.ts);
  }
  byDay.forEach((v: number) => { if (v > bestDay) bestDay = v; });
  let maxPeriods = 0;
  periodsByDay.forEach((s: Set<string>) => { if (s.size > maxPeriods) maxPeriods = s.size; });
  let weekDays = 0;
  const wk = weekInfo().days;
  for (let i = 0; i < wk.length; i++) {
    if (wk[i].count > 0) weekDays++;
  }
  times.sort((a: number, b: number) => a - b);
  let maxHour = 0;
  let lo = 0;
  for (let hi = 0; hi < times.length; hi++) {
    while (times[hi] - times[lo] >= 3600000) lo++;
    if (hi - lo + 1 > maxHour) maxHour = hi - lo + 1;
  }
  const streak = streakDays();
  const days = flightDays();
  const siteN = siteStats().length;
  const n = entries.length;
  const restored = store.restored || 0;
  const trashNow = (store.trash || []).length;
  const owned = (store.owned || []).length;
  const ids: string[] = ['a0', 'a1', 'a2', 'a3', 'a4', 'a5', 'a6', 'a7', 'a8', 'a9', 'a10', 'a11', 'a12', 'a13',
    'a14', 'a15', 'a16', 'a17', 'a18', 'a19', 'a20', 'a21', 'a22', 'a23', 'a24', 'a25', 'a26', 'a27',
    'a28', 'a29', 'a30', 'a31', 'a32', 'a33', 'a34', 'a35', 'a36', 'a37', 'a38', 'a39', 'a40', 'a41'];
  const names: string[] = ['初尝起飞', '十日飞行员', '半百机长', '百次起落', '三日不落', '全周无休',
    '早起的鹿', '午夜机长', '碎碎念机长', '路线收藏家', '影像记录员', '一日三飞', '耐力选手', '空中劳模',
    '不灭之握', '贪狼之握', '致命节奏', '芜湖起飞', '身体被掏空', '我真的一滴都没有了', '一夜七次郎',
    '强撸灰飞烟灭', '贤者时间', '下次一定', '月亮不睡我不睡', '秃头小宝贝', '早八人早八魂', '时间管理大师',
    '打工人打工魂', '老司机', '秋名山车神', '人在美国刚下飞机', '我全都要', '真香', '逐鹿中原',
    '我命由我不由天', '恐怖如斯', '小作文', '铁杵磨成针', '你已有取死之道', '没有废物的武魂，只有废物的魂师', '复活吧，我的爱人！'];
  const conditions: string[] = ['累计记录 1 次起飞', '累计记录 10 次起飞', '累计记录 50 次起飞', '累计记录 100 次起飞',
    '连续 3 天有起飞记录', '连续 7 天有起飞记录', '在 05:00–09:00 记录 5 次', '在 00:00–05:00 记录 5 次',
    '累计写下 10 条留言', '累计添加 10 个路线', '累计添加 5 张图片', '同一天记录 3 次起飞',
    '累计记录 10 次 1 小时以上', '最近 7 天记录 10 次起飞',
    '同一天记录 5 次起飞', '最近 7 天里有 5 天留下记录', '1 小时内连续记录 3 次', '累计记录 20 次起飞',
    '同一天记录 4 次起飞', '同一天记录 6 次起飞', '同一天记录 7 次起飞',
    '累计记录 10 次 10 分钟以内的起飞', '目的地选「贤者时间」3 次', '目的地选「明天再说」5 次',
    '在 00:00–03:00 记录 10 次', '在 00:00–05:00 记录 20 次', '在 05:00–08:00 记录 3 次',
    '同一天覆盖 3 个时段（清晨/白天/夜里/凌晨）', '工作日 09:00–18:00 记录 5 次', '累计记录 30 次起飞',
    '累计收藏 20 个路线', '累计添加 5 个路线', '拥有 4 套涂装', '从回收站恢复 1 个路线', '累计记录 20 个不同目的地',
    '连续 30 天有记录', '累计记录 20 次 1 小时以上', '单条留言不少于 100 字', '累计记录 200 次起飞',
    '回收站里同时有 3 个被删路线', '累计起飞天数达到 30 天', '累计从回收站恢复 5 个路线'];
  const targets: number[] = [1, 10, 50, 100, 3, 7, 5, 5, 10, 10, 5, 3, 10, 10,
    5, 5, 3, 20, 4, 6, 7, 10, 3, 5, 10, 20, 3, 3, 5, 30, 20, 5, 4, 1, 20, 30, 20, 1, 200, 3, 30, 5];
  const vals: number[] = [n, n, n, n, streak, streak, early, late, notes, siteN, photos, bestDay, longFlights, weekBest,
    bestDay, weekDays, maxHour, n, bestDay, bestDay, bestDay, quick10, sageDest, laterDest, deep03, late, morning08,
    maxPeriods, workTime, n, siteN, siteN, owned, restored, destSet.size, streak, longFlights, longNote, n, trashNow,
    days, restored];
  const icons: string[] = ['plane', 'plane', 'plane', 'plane', 'flame', 'flame', 'sun', 'moon', 'note', 'compass', 'pic',
    'calendar', 'clock', 'calendar', 'flame', 'flame', 'clock', 'plane', 'flame', 'moon', 'moon', 'flame', 'compass',
    'compass', 'moon', 'moon', 'sun', 'clock', 'calendar', 'plane', 'compass', 'plane', 'star', 'star', 'compass',
    'flame', 'star', 'note', 'clock', 'trash', 'leaf', 'star'];
  const out: Achievement[] = [];
  for (let i = 0; i < names.length; i++) {
    out.push({
      id: ids[i], name: names[i], condition: conditions[i], target: targets[i],
      value: Math.min(vals[i], targets[i]), icon: icons[i], hidden: ids[i] === 'a20'
    });
  }
  memoAch = out;
  return out;
}

/** 已达成但尚未弹过提示的成就：首次调用只建立基线，之后返回新解锁的成就。 */
export function syncAchievements(): Achievement[] {
  const list: Achievement[] = achievements();
  if (!store.achReady) {
    const seen: string[] = [];
    for (let i = 0; i < list.length; i++) {
      if (list[i].value >= list[i].target) {
        seen.push(list[i].id);
      }
    }
    store.achSeen = seen;
    store.achReady = true;
    return [];
  }
  const seenSet = new Set<string>(store.achSeen || []);
  const fresh: Achievement[] = [];
  for (let i = 0; i < list.length; i++) {
    const a = list[i];
    if (a.value >= a.target && !seenSet.has(a.id)) {
      seenSet.add(a.id);
      fresh.push(a);
    }
  }
  if (fresh.length > 0) {
    store.achSeen = Array.from(seenSet);
  }
  return fresh;
}

export function achievementSymbol(icon: string): Resource {
  if (icon === 'flame') return $r('sys.symbol.flame_fill');
  if (icon === 'sun') return $r('sys.symbol.sun_max');
  if (icon === 'moon') return $r('sys.symbol.moon_fill');
  if (icon === 'note') return $r('sys.symbol.notepad_fill');
  if (icon === 'compass') return $r('sys.symbol.compass');
  if (icon === 'pic') return $r('sys.symbol.picture');
  if (icon === 'calendar') return $r('sys.symbol.calendar');
  if (icon === 'clock') return $r('sys.symbol.clock');
  if (icon === 'star') return $r('sys.symbol.star_fill');
  if (icon === 'trash') return $r('sys.symbol.trash_fill');
  if (icon === 'leaf') return $r('sys.symbol.leaf_fill');
  return $r('sys.symbol.airplane_fill');
}

export function flightDays(): number {
  if (memoFresh() && memoFlightDays >= 0) {
    return memoFlightDays;
  }
  const seen = new Set<string>();
  const entries = store.entries;
  for (let i = 0; i < entries.length; i++) {
    seen.add(dayKey(entries[i].ts));
  }
  memoFlightDays = seen.size;
  return memoFlightDays;
}

export function flightNum(idx: number): number {
  return 128 + idx;
}

export function weekInfo(): WeekInfo {
  if (memoFresh() && memoWeek !== null) {
    return memoWeek;
  }
  const now = new Date();
  const start = new Date(now.getFullYear(), now.getMonth(), now.getDate() - 6);
  const days: WeekDay[] = [];
  const map = new Map<string, WeekDay>();
  for (let i = 0; i < 7; i++) {
    const d = new Date(start.getFullYear(), start.getMonth(), start.getDate() + i);
    const key = dayKey(d.getTime());
    const wd: WeekDay = { key: key, label: '日一二三四五六'.charAt(d.getDay()), count: 0, ts: d.getTime(), today: key === todayKey() };
    days.push(wd);
    map.set(key, wd);
  }
  const periodCount = new Map<string, number>();
  const moodCount = new Map<number, number>();
  const entries = store.entries;
  let total = 0;
  let dust = 0;
  const startTs = start.getTime();
  for (let i = 0; i < entries.length; i++) {
    const e = entries[i];
    if (e.ts >= startTs) {
      total++;
      const wd = map.get(dayKey(e.ts));
      if (wd) {
        wd.count++;
      }
      const p = periodOf(e.ts);
      periodCount.set(p, (periodCount.get(p) ?? 0) + 1);
      moodCount.set(e.mood, (moodCount.get(e.mood) ?? 0) + 1);
      dust += 10 + (e.note ? 5 : 0);
    }
  }
  let topPeriod = '';
  let pMax = 0;
  periodCount.forEach((v: number, k: string) => {
    if (v > pMax) {
      pMax = v;
      topPeriod = k;
    }
  });
  let topMood = '';
  let mMax = 0;
  const moodKeys: number[] = Array.from(moodCount.keys()).sort((a: number, b: number) => a - b);
  for (let i = 0; i < moodKeys.length; i++) {
    const k: number = moodKeys[i];
    const v: number = moodCount.get(k) ?? 0;
    if (v > mMax) {
      mMax = v;
      topMood = MOODS[k];
    }
  }
  memoWeek = { days: days, total: total, topPeriod: topPeriod, topMood: topMood, dust: dust };
  return memoWeek;
}

export function isDay(_rev?: number): boolean {
  return !!store.day;
}

/** 系统是否深色；由页面启动与系统主题变化时写入，供「跟随系统」判断。 */
let sysDark: boolean = false;

export function setSystemDark(dark: boolean): void {
  sysDark = dark;
  if (store && store.dayMode === 'auto' && store.day !== !dark) {
    store.day = !dark;
    touch();
  }
}

export function modeOf(): string {
  const m: string = store.dayMode;
  return m === 'day' || m === 'night' || m === 'auto' ? m : (store.day ? 'day' : 'night');
}

/** 从当前 Ability 配置里读系统深浅色（交还给系统后以系统为准）。 */
export function refreshSystemDark(): void {
  const c: common.UIAbilityContext | undefined = abilityCtx;
  if (!c) {
    return;
  }
  try {
    setSystemDark(c.config.colorMode === ConfigurationConstant.ColorMode.COLOR_MODE_DARK);
  } catch (err) {
  }
}

/** 切换显示模式（day / night / auto），并让系统控件（键盘等）跟着走。 */
export function setDayMode(mode: string): void {
  if (mode !== 'day' && mode !== 'night' && mode !== 'auto') {
    return;
  }
  store.dayMode = mode;
  store.day = mode === 'day' ? true : (mode === 'night' ? false : !sysDark);
  applyAppColorMode();
  if (mode === 'auto') {
    // 刚把深浅色交还给系统：配置更新是异步的，立即读一次并补一次兜底。
    setTimeout(() => {
      refreshSystemDark();
    }, 60);
    setTimeout(() => {
      refreshSystemDark();
    }, 240);
  }
  save();
}

/** 应用级深浅色最近一次下发的模式，避免同值重复 setColorMode 触发配置变化重排页面。 */
let appliedColorMode: string = '';

function pushColorMode(mode: string, ctx?: common.UIAbilityContext): void {
  if (mode !== 'day' && mode !== 'night' && mode !== 'auto') {
    mode = 'night';
  }
  const c: common.UIAbilityContext | undefined = ctx ? ctx : abilityCtx;
  if (!c || appliedColorMode === mode) {
    return;
  }
  try {
    const app = c.getApplicationContext();
    if (mode === 'day') {
      app.setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_LIGHT);
    } else if (mode === 'night') {
      app.setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_DARK);
    } else {
      app.setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    }
    appliedColorMode = mode;
  } catch (err) {
  }
}

/**
 * 启动早期在 EntryAbility 里同步读一次持久化的显示模式并下发应用级深浅色。
 * 必须在 loadContent 之前调用：否则页面出现后再 setColorMode 会触发配置变化，
 * 冷启动时主界面会明显重排 / 重新入场。
 */
export function applyStartupColorMode(ctx: common.UIAbilityContext): void {
  let mode: string = 'night';
  try {
    const p = preferences.getPreferencesSync(ctx, { name: 'deerly' });
    const raw = p.getSync('db', '') as string;
    if (raw && raw.length > 0) {
      const d = JSON.parse(raw) as DB;
      if (d) {
        if (d.dayMode === 'day' || d.dayMode === 'night' || d.dayMode === 'auto') {
          mode = d.dayMode;
        } else if (d.day === true) {
          mode = 'day';
        } else if (d.day === false) {
          mode = 'night';
        }
      }
    }
  } catch (err) {
  }
  if (mode === 'auto') {
    // 应用默认就是跟随系统，启动时无需调用 setColorMode，避免多一次配置变化。
    appliedColorMode = 'auto';
    return;
  }
  pushColorMode(mode, ctx);
}

/** 应用级深浅色交给系统跟随：固定模式时强制，跟随系统时交还给系统。 */
export function applyAppColorMode(): void {
  pushColorMode(modeOf());
}

/** 统一按压反馈：所有可点控件按下时轻微放大 + 弹簧回弹；小控件幅度略大，视觉增量接近。 */
export function pressScale(down: boolean, small?: boolean): ScaleOptions {
  const k: number = small ? 1.065 : 1.035;
  return { x: down ? k : 1, y: down ? k : 1 };
}

export function pressCurve(): curves.ICurve {
  return curves.springMotion(0.3, 0.42);
}

export function palette(_rev?: number): SkinPalette {
  const map: Record<string, SkinPalette> = store.day ? DAY_PALETTES : PALETTES;
  const p = map[store.skin];
  return p ?? map['moss'];
}

/** 指定涂装的当前（白天 / 黑夜）调色板：涂装预览卡用。 */
export function paletteById(id: string): SkinPalette {
  const map: Record<string, SkinPalette> = store.day ? DAY_PALETTES : PALETTES;
  const p = map[id];
  return p ?? map['moss'];
}

/**
 * 等级鹿头插画（透明底，lv01..lv11 越界自动夹取）：
 * 白天用深墨鹿（d），黑夜用米白鹿（n），叠在主题 art 渐变上。
 */
const LEVEL_ART_DAY: Resource[] = [
  $r('app.media.lv01d'), $r('app.media.lv02d'), $r('app.media.lv03d'), $r('app.media.lv04d'),
  $r('app.media.lv05d'), $r('app.media.lv06d'), $r('app.media.lv07d'), $r('app.media.lv08d'),
  $r('app.media.lv09d'), $r('app.media.lv10d'), $r('app.media.lv11d')
];

const LEVEL_ART_NIGHT: Resource[] = [
  $r('app.media.lv01n'), $r('app.media.lv02n'), $r('app.media.lv03n'), $r('app.media.lv04n'),
  $r('app.media.lv05n'), $r('app.media.lv06n'), $r('app.media.lv07n'), $r('app.media.lv08n'),
  $r('app.media.lv09n'), $r('app.media.lv10n'), $r('app.media.lv11n')
];

export function levelArt(level: number, day?: boolean): Resource {
  const arr: Resource[] = day === false ? LEVEL_ART_NIGHT : LEVEL_ART_DAY;
  const i: number = Math.max(0, Math.min(arr.length - 1, Math.floor(level) - 1));
  return arr[i];
}

/**
 * 首页图标瓷砖 / 成长徽章底色渐变：白天取调色板 art 前两段（浅底配深色线条），
 * 黑夜保留完整 art（亮色 → 深色底配白色线条），随涂装与日夜切换。
 */
export function tileStops(rev?: number): Array<[string, number]> {
  const a: Array<[string, number]> = palette(rev).art;
  if (isDay(rev)) {
    return [[a[0][0], 0], [a[1][0], 1]];
  }
  return a;
}

/** 线稿图标着色（白色线条 PNG → 主题色）4x5 颜色矩阵：白天用涂装最深的 l1，黑夜用白色。 */
export function tintFilter(rev?: number): number[] {
  const hex: string = (isDay(rev) ? palette(rev).l1 : '#FFFFFF').replace('#', '');
  const r: number = parseInt(hex.substring(0, 2), 16) / 255;
  const g: number = parseInt(hex.substring(2, 4), 16) / 255;
  const b: number = parseInt(hex.substring(4, 6), 16) / 255;
  return [r, 0, 0, 0, 0, 0, g, 0, 0, 0, 0, 0, b, 0, 0, 0, 0, 0, 1, 0];
}

// ---------- 日夜模式基础色（对应安卓 DeerColors 动态 getter，取自 iOS 系统灰阶 / 标签色） ----------
export function cTxt(_rev?: number): string {
  return store.day ? '#1C1C1E' : '#FFFFFF';
}

export function cTxtA(a: number, _rev?: number): string {
  return store.day ? ('rgba(28,28,30,' + a + ')') : ('rgba(255,255,255,' + a + ')');
}

export function cTxt2(_rev?: number): string {
  return store.day ? 'rgba(60,60,67,0.60)' : 'rgba(235,235,245,0.60)';
}

export function cTxt3(_rev?: number): string {
  return store.day ? 'rgba(60,60,67,0.30)' : 'rgba(235,235,245,0.30)';
}

export function cCard(_rev?: number): string {
  return store.day ? '#FFFFFF' : '#1C1C1E';
}

export function cCard2(_rev?: number): string {
  return store.day ? '#F2F2F7' : '#2C2C2E';
}

export function cCardDown(_rev?: number): string {
  return store.day ? '#E5E5EA' : '#3A3A3C';
}

export function cRaised(_rev?: number): string {
  return store.day ? '#FFFFFF' : '#262628';
}

export function cSheet(_rev?: number): string {
  return store.day ? '#F5F5F7' : '#1C1C1E';
}

export function cSep(_rev?: number): string {
  return store.day ? 'rgba(60,60,67,0.12)' : 'rgba(84,84,88,0.60)';
}

export function cInputBg(_rev?: number): string {
  return store.day ? 'rgba(118,118,128,0.12)' : 'rgba(118,118,128,0.24)';
}

/** 星尘 / 金色强调色（Apple systemYellow）。 */
export function cGold(_rev?: number): string {
  return store.day ? '#B25E00' : '#FFD60A';
}

/** 中性半透明白色覆盖层（描边 / 轨道 / 药丸底）：白天自动换成黑色低透明。 */
export function cOverlay(a: number, _rev?: number): string {
  return store.day ? ('rgba(60,60,67,' + Math.round(a * 0.9 * 100) / 100 + ')') : ('rgba(255,255,255,' + a + ')');
}
/** 叠在装饰渐变（hero / art / 头像 / 瓷砖）上的文字与图标色：白天近黑，黑夜纯白。 */
export function cOnArt(_rev?: number): string {
  return store.day ? '#1C1C1E' : '#FFFFFF';
}

/** 叠在装饰渐变上的次级文字色。 */
export function cOnArt2(_rev?: number): string {
  return store.day ? 'rgba(28,28,30,0.64)' : 'rgba(255,255,255,0.78)';
}

/** 装饰卡片的投影色：白天很淡，黑夜保持原浓度。 */
export function cShadow(a: number, _rev?: number): string {
  return store.day ? ('rgba(0,0,0,' + Math.round(a * 0.16 * 100) / 100 + ')') : ('rgba(0,0,0,' + a + ')');
}

export function accent(_rev?: number): string {
  return palette(_rev).accent;
}

export function accentInk(_rev?: number): string {
  return palette(_rev).accentInk;
}

export function accentSoft(_rev?: number): string {
  return palette(_rev).accentSoft;
}

export function accentDeep(_rev?: number): string {
  return palette(_rev).accentDeep;
}

export function accentA(alpha: number, _rev?: number): string {
  return 'rgba(' + palette(_rev).accentRgb + ',' + alpha + ')';
}

/** 把 #RRGGBB 转成全透明 rgba：装饰渐变末端的淡出用（Bg / 首页瓷砖 / 涂装预览共用）。 */
export function fadeOf(hex: string): string {
  const r = parseInt(hex.slice(1, 3), 16);
  const g = parseInt(hex.slice(3, 5), 16);
  const b = parseInt(hex.slice(5, 7), 16);
  return 'rgba(' + r + ',' + g + ',' + b + ',0)';
}

export function skinById(id: string): SkinDef {
  for (let i = 0; i < SKINS.length; i++) {
    if (SKINS[i].id === id) {
      return SKINS[i];
    }
  }
  return SKINS[0];
}

export function currentSkin(_rev?: number): SkinDef {
  return skinById(store.skin || 'moss');
}

export function logArtIndex(dest: string): number {
  const dk = String(dest || '鹿');
  let idx = 0;
  for (let i = 0; i < dk.length; i++) {
    idx = (idx * 31 + dk.charCodeAt(i)) % 4;
  }
  return idx;
}

export function findEntryIndex(id: string): number {
  const entries = store.entries;
  for (let i = 0; i < entries.length; i++) {
    if (entries[i].id === id) {
      return i;
    }
  }
  return -1;
}

// 拉起外部软件：支持 system://picker（系统应用选择器）、包名（可带 /Ability）或 scheme:// 链接。
export async function launchExternalApp(raw: string, site: string = ''): Promise<boolean> {
  const c: common.UIAbilityContext | undefined = abilityCtx;
  const val: string = String(raw || '').trim();
  if (!c || val === '') {
    return false;
  }
  if (val === 'system://picker') {
    try {
      const want: Want = {
        action: 'ohos.want.action.viewData',
        uri: site !== '' ? ('https://' + site) : 'https://'
      };
      await c.startAbility(want);
      return true;
    } catch (err) {
      return false;
    }
  }
  if (/^[a-z][a-z0-9+.\-]*:\/\//i.test(val)) {
    try {
      const want: Want = { action: 'ohos.want.action.viewData', uri: val };
      await c.startAbility(want);
      return true;
    } catch (err) {
    }
    try {
      if (/^https?:\/\//i.test(val)) {
        await c.openLink(val);
        return true;
      }
    } catch (err) {
    }
    return false;
  }
  const parts: string[] = val.split('/');
  const bundle: string = parts[0].trim();
  const ability: string = parts.length > 1 ? parts[1].trim() : '';
  if (bundle === '') {
    return false;
  }
  if (ability !== '') {
    try {
      const want: Want = { bundleName: bundle, abilityName: ability };
      await c.startAbility(want);
      return true;
    } catch (err) {
    }
  }
  const guesses: string[] = ['EntryAbility', 'MainAbility', 'MainActivity'];
  for (let i = 0; i < guesses.length; i++) {
    try {
      const want: Want = { bundleName: bundle, abilityName: guesses[i] };
      await c.startAbility(want);
      return true;
    } catch (err) {
    }
  }
  try {
    const want: Want = { bundleName: bundle, action: 'ohos.want.action.home', entities: ['entity.system.home'] };
    await c.startAbility(want);
    return true;
  } catch (err) {
  }
  return false;
}

export function displayHeightVp(): number {
  return AppStorage.get<number>('winH') ?? 820;
}

export function displayWidthVp(): number {
  return AppStorage.get<number>('winW') ?? 390;
}
