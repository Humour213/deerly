/* ============================================================
 * 鹿了吗 Deerly v1.0  —  离线娱乐向飞行日志
 * 所有数据只存本机 localStorage；不联网、无账号。
 * ============================================================ */
(function () {
  'use strict';

  var $ = function (s, r) { return (r || document).querySelector(s); };
  var $$ = function (s, r) { return Array.prototype.slice.call((r || document).querySelectorAll(s)); };
  var pad = function (n) { return (n < 10 ? '0' : '') + n; };
  var pick = function (arr) { return arr[Math.floor(Math.random() * arr.length)]; };
  var hasBridge = function () { return !!(window.DeerBridge && typeof window.DeerBridge.saveImage === 'function'); };

  /* ---------- storage ---------- */
  var LS = 'deerly_v1';
  var DB = null;

  function defaultDB() {
    return {
      v: 1, onboarded: false,
      profile: { name: '机长', pass: '', shell: true, sound: true },
      entries: [], stardust: 0, skin: 'moss', owned: ['moss'],
      fortuneDate: '', fortuneIdx: -1
    };
  }
  function load() {
    try { var raw = localStorage.getItem(LS); if (!raw) return null; var d = JSON.parse(raw); if (!d || d.v !== 1) return null; return d; }
    catch (e) { return null; }
  }
  function save() { try { localStorage.setItem(LS, JSON.stringify(DB)); } catch (e) {} }
  function hash(s) {
    var h = 5381; s = String(s);
    for (var i = 0; i < s.length; i++) h = ((h * 33) ^ s.charCodeAt(i)) >>> 0;
    return h.toString(36);
  }

  /* ---------- feedback ---------- */
  var toastTimer = null;
  function toast(msg) {
    var t = $('#toast'); if (!t) return;
    t.textContent = msg; t.classList.add('show');
    clearTimeout(toastTimer); toastTimer = setTimeout(function () { t.classList.remove('show'); }, 2200);
  }
  function vibrate(ms) {
    try {
      if (window.DeerBridge && window.DeerBridge.vibrate) {
        /* 原生桥只接受单个时长（毫秒）；数组节奏在桥上是拿不到整型的，统一取第一段 */
        var d = Array.isArray(ms) ? (Number(ms[0]) || 20) : (Number(ms) || 20);
        window.DeerBridge.vibrate(d);
      } else if (navigator.vibrate) navigator.vibrate(ms || 20);
    } catch (e) {}
  }
  var audioCtx = null;
  function beep(kind) {
    try {
      if (!DB || !DB.profile.sound) return;
      var C = window.AudioContext || window.webkitAudioContext; if (!C) return;
      audioCtx = audioCtx || new C();
      if (audioCtx.state === 'suspended') audioCtx.resume();
      var t0 = audioCtx.currentTime;
      var notes = kind === 'star' ? [784, 1046] : [660, 880];
      notes.forEach(function (f, i) {
        var o = audioCtx.createOscillator(), g = audioCtx.createGain();
        o.type = 'sine'; o.frequency.value = f;
        g.gain.setValueAtTime(0.0001, t0 + i * 0.09);
        g.gain.exponentialRampToValueAtTime(0.11, t0 + i * 0.09 + 0.02);
        g.gain.exponentialRampToValueAtTime(0.0001, t0 + i * 0.09 + 0.24);
        o.connect(g); g.connect(audioCtx.destination);
        o.start(t0 + i * 0.09); o.stop(t0 + i * 0.09 + 0.28);
      });
    } catch (e) {}
  }

  /* ---------- content ---------- */
  var MOODS = { 1: '有点空', 2: '平静', 3: '回神', 4: '松弛', 5: '尽兴' };
  var DEST = ['梦乡', '被窝', '云层之上', '贤者时间', '明天再说', '手机充电中', '月亮背面', '无网区', '热水澡', '凌晨电台', '棉花云', '软沙发', '慢车道', '甜筒星', '空教室', '海平面', '蓝屏前', '凌晨三点', '自然醒', '下个周末'];
  var GATES = ['被窝', '床尾', '沙发', '窗边', '阳台', '书桌', '浴室门口', '地毯'];
  var SEATS = ['1A', '2A', '2F', '3C', '4A', '5B', '6D', '7F'];
  var CARE = [
    '落地喝口水，顺手把手机充上电。',
    '伸个懒腰，把肩膀转两圈。',
    '用温水洗把脸，镜子里的你挺好看的。',
    '把窗帘拉好，房间会安静一点。',
    '喝两口温水，然后再去忙别的。',
    '如果有点困，就直接睡，别刷了。',
    '整理一下被角，给自己留个舒服的窝。',
    '写一句明天想做的事，然后合上手机。'
  ];
  var TOWER = [
    '今晚气流平稳，适合早睡。落地记得洗把脸。',
    '别把手机举太久，手腕会酸。',
    '今晚航班不多，星星替你值班。',
    '明早如果起不来，今晚就别熬太晚。',
    '落地后喝口水，比刷十分钟手机管用。',
    '这周的你已经很努力了，真的。',
    '窗外没风，愿你心里也没有。',
    '被子已经铺好，早点睡。',
    '如果今晚只做一件事，那就早点睡。',
    '今天的你，不需要向任何人交代。',
    '夜很深了，这盏小灯一直替你留着。',
    '记得把手机亮度调低一点。',
    '下周的事，下周再说。今晚先落地。',
    '热水澡是深夜最划算的头等舱。',
    '风景在路上，别一直低头看屏幕。',
    '想记就记，不想记也没关系。',
    '明天的你，会感谢今晚早睡的你。',
    '别让明天的闹钟成为今晚的敌人。',
    '今夜云层很薄，适合做梦。',
    '伸个懒腰，转两圈肩膀。',
    '累了就休息，没人会扣你的分。',
    '心情不好的时候，先吃点热的。',
    '有些事不用想明白，睡一觉再说。',
    '你今天已经做得够好了。',
    '夜深了，小灯还亮着。',
    '手机充电，人也充电。',
    '别急着赶路，先把鞋脱了。',
    '今晚的风很轻，适合把烦恼放一放。',
    '明天太阳照常升起，你也照常厉害。',
    '如果你刚好在深夜看到这句——晚安。',
    '记得明天吃早饭。',
    '飞得稳比飞得快重要。',
    '今天没记录也没关系，明天再来。',
    '心情像天气，会变的，别太当真。',
    '你不需要表现给谁看。',
    '愿你的每个明天，都比今天轻一点。'
  ];
  var FORTUNES = [
    { y: '早睡', j: '熬夜刷手机', c: '苔绿', t: '今晚把手机放到床头另一边，会好睡很多。' },
    { y: '热水澡', j: '想太多', c: '奶白', t: '温度会让身体比脑子先放松下来。' },
    { y: '记一笔', j: '跟别人比较', c: '尾焰橙', t: '你的节奏只属于你，不赶进度。' },
    { y: '听老歌', j: '翻旧聊天记录', c: '星光紫', t: '旧歌会带你去很好的地方。' },
    { y: '喝够水', j: '硬撑', c: '荧光苔', t: '这几天的你，需要被好好补水。' },
    { y: '早点收工', j: '加班到十一点', c: '夜航黑', t: '没做完的事，明天还在。' },
    { y: '发呆十分钟', j: '秒回消息', c: '棉花白', t: '什么也不干，也是一种正经事。' },
    { y: '吃点热的', j: '空着肚子睡觉', c: '汤圆白', t: '胃暖了，人就没那么慌。' },
    { y: '写一句心得', j: '憋着不说', c: '舱内绿', t: '写给自己看的话，不用修饰。' },
    { y: '换条路回家', j: '边走边看手机', c: '极光蓝', t: '新的路口会有新的风。' },
    { y: '浇浇花', j: '熬到凌晨三点', c: '苔藓绿', t: '照顾点别的东西，心会松一点。' },
    { y: '发个表情包', j: '独自硬扛', c: '尾焰橙', t: '不用聊正事，一个表情就够了。' },
    { y: '早关灯', j: '躺着刷短视频', c: '月光银', t: '黑暗是睡眠的前奏。' },
    { y: '整理桌面', j: '翻购物车', c: '纸白', t: '清出一块空地，脑子也会空一点。' },
    { y: '慢慢吃顿饭', j: '边走边吃', c: '暖黄', t: '今天不赶时间。' },
    { y: '洗个热水澡', j: '把情绪带进被窝', c: '云朵白', t: '热水会冲走一些不必要的东西。' }
  ];
  var SKINS = [
    { id: 'moss', name: '苔藓号', desc: '初始涂装', price: 0 },
    { id: 'aurora', name: '极光号', desc: '星尘兑换', price: 180 },
    { id: 'tangyuan', name: '汤圆号', desc: '冬季限定', price: 220 },
    { id: 'neon', name: '霓虹号', desc: '星尘兑换', price: 260 }
  ];
  var STORY = '极夜航线（节选）\n\n冬至那天，调度室收到一条没有航班号的航线申请：起点是「此刻」，终点是「明天」。\n\n审批员想了很久，盖了章。飞机起飞时没有声音，只有一盏灯亮了一下——像有人在很远的夜里，替你留了一盏小灯。\n\n后来这条航线被画进了星图。没有人知道它飞去了哪里，但每个点亮全部 88 颗星的人都收到过同一句话：\n\n「欢迎返航。你一直都在自己的航线上。」';
  var DISCLAIMER = '「鹿了吗」是一款私密记录与娱乐向收集应用，适合 18 岁及以上成年人使用。\n\n1. 应用内所有内容仅供自我记录与娱乐，不构成任何医疗、心理或健康建议，也不可作为任何医疗或健康评估的凭证。\n\n2. 我们不提供诊断、治疗、疗效或改善承诺；如果你对自己的身体或情绪有真实困扰，请咨询专业医生或心理咨询师。\n\n3. 所有数据只保存在你的设备本地（localStorage），不联网、不上传、无账号体系。卸载应用或清除数据后，航迹将永久消失。\n\n4. 口令仅用于防止他人误看，属于本机便利性保护，不提供额外的加密安全保证。\n\n5. 登机牌为娱乐性原创设计，与任何真实航空公司无关。';

  /* ---------- date helpers ---------- */
  var WD = ['周日', '周一', '周二', '周三', '周四', '周五', '周六'];
  function dayKey(ts) { var d = new Date(ts); return d.getFullYear() + '-' + pad(d.getMonth() + 1) + '-' + pad(d.getDate()); }
  function todayKey() { return dayKey(Date.now()); }
  function fmtWhen(ts) { var d = new Date(ts); return (d.getMonth() + 1) + '.' + pad(d.getDate()); }
  function fmtHM(ts) { var d = new Date(ts); return pad(d.getHours()) + ':' + pad(d.getMinutes()); }
  function fmtDur(v) { if (!v) return ''; return v >= 60 ? '1 小时+' : v + ' 分钟'; }
  /* 起飞网址：只留域名（去掉协议、www、路径），统一小写 */
  function normSite(v) {
    v = String(v || '').trim().toLowerCase();
    if (!v) return '';
    v = v.replace(/^[a-z][a-z0-9+.\-]*:\/\//, '').replace(/^www\./, '');
    v = v.split(/[\s/?#]/)[0].replace(/[。，,]+$/, '');
    if (v.length < 3 || v.indexOf('.') < 0) return '';
    return v.slice(0, 48);
  }
  function quickSites() {
    var seen = {}, out = [];
    for (var i = DB.entries.length - 1; i >= 0 && out.length < 6; i--) {
      var v = DB.entries[i].site;
      if (v && !seen[v]) { seen[v] = 1; out.push(v); }
    }
    return out;
  }
  function renderQuickSites() {
    var box = $('#siteQuick'); if (!box) return;
    box.innerHTML = quickSites().map(function (v) { return '<span class="chip" data-site="' + escapeHtml(v) + '">' + escapeHtml(v) + '</span>'; }).join('');
    syncQuickOn();
  }
  function syncQuickOn() {
    var inp = $('#recSite'); if (!inp) return;
    var v = normSite(inp.value);
    $$('#siteQuick .chip').forEach(function (c) { c.classList.toggle('on', c.getAttribute('data-site') === v); });
  }
  function siteStats() {
    var map = {}, list = [];
    DB.entries.forEach(function (e) {
      if (!e.site) return;
      if (!map[e.site]) { map[e.site] = { site: e.site, count: 0, last: 0 }; list.push(map[e.site]); }
      map[e.site].count++; if (e.ts > map[e.site].last) map[e.site].last = e.ts;
    });
    list.sort(function (a, b) { return b.count - a.count || b.last - a.last; });
    return list;
  }
  function periodOf(ts) { var h = new Date(ts).getHours(); if (h >= 6 && h < 11) return '清晨'; if (h >= 11 && h < 18) return '白天'; if (h >= 18 && h < 24) return '夜里'; return '凌晨'; }
  function greeting() { var h = new Date().getHours(); if (h < 5) return '夜深了'; if (h < 11) return '早上好'; if (h < 14) return '中午好'; if (h < 18) return '下午好'; return '晚上好'; }
  function starsLit() { var s = {}; DB.entries.forEach(function (e) { s[dayKey(e.ts)] = 1; }); return Math.min(88, Object.keys(s).length); }
  function flightNum(idx) { return 127 + idx + 1; } /* first = 128 */
  function monthCount() { var d = new Date(), m = d.getMonth(), y = d.getFullYear(); return DB.entries.filter(function (e) { var t = new Date(e.ts); return t.getMonth() === m && t.getFullYear() === y; }).length; }

  /* ---------- state ---------- */
  var locked = true;
  var pendingLock = false;
  var tab = 'home';
  var calOffset = 0; /* 0 = 本月，-1 = 上个月 ... */
  var rec = { dur: 30, mood: 4, tags: [], note: '' };
  var ob = { first: '', second: '', step: 1, buf: '', name: '' };
  var pinBuf = '';
  var calc = { expr: '', fails: 0, justEq: false };
  var passCtx = null; /* {entryIdx, num} while result overlay open */

  /* ============================================================
   * TOAST / OVERLAY helpers
   * ============================================================ */
  function openOv(id) { var el = $('#' + id); if (el) el.classList.add('show'); }
  function closeOv(id) { var el = $('#' + id); if (el) el.classList.remove('show'); }
  function closeAllOv() { $$('.ov').forEach(function (o) { o.classList.remove('show'); }); }
  $$('[data-close]').forEach(function (b) {
    b.addEventListener('click', function () { closeOv(b.getAttribute('data-close')); });
  });
  $$('.ov').forEach(function (ov) {
    ov.addEventListener('click', function (e) { if (e.target === ov) ov.classList.remove('show'); });
  });

  function openText(opts) {
    $('#txKicker').textContent = opts.kicker || 'TOWER';
    $('#txTitle').textContent = opts.title || '';
    $('#txBody').innerHTML = opts.html || '';
    var act = $('#txActions'); act.innerHTML = '';
    (opts.actions || [{ label: '知道了', cls: 'btn-amber', fn: null }]).forEach(function (a) {
      var b = document.createElement('button');
      b.className = a.cls || 'btn-amber'; b.textContent = a.label;
      b.addEventListener('click', function () { if (a.fn) a.fn(); if (a.close !== false) closeOv('ovText'); });
      act.appendChild(b);
    });
    openOv('ovText');
  }
  function askConfirm(title, msg, okLabel, onOk) {
    openText({
      kicker: 'ARE YOU SURE', title: title, html: '<p class="tx-p">' + msg + '</p>',
      actions: [
        { label: '再想想', cls: 'btn-ghost', fn: null },
        { label: okLabel || '确定', cls: 'btn-amber', fn: onOk }
      ]
    });
  }
  function askInput(title, sub, value, opts, onOk) {
    opts = opts || {};
    openText({
      kicker: opts.kicker || 'EDIT', title: title,
      html: '<p style="margin:4px 0 12px;font-size:12px;color:var(--muted)">' + (sub || '') + '</p>' +
        '<input id="txInput" class="input" maxlength="' + (opts.max || 8) + '" inputmode="' + (opts.mode || 'text') + '" value="' + String(value || '').replace(/"/g, '&quot;') + '" autocomplete="off">',
      actions: [
        { label: '取消', cls: 'btn-ghost', fn: null },
        { label: '保存', cls: 'btn-amber', fn: function () { var v = ($('#txInput') || {}).value || ''; onOk(v.trim()); } }
      ]
    });
    setTimeout(function () { var i = $('#txInput'); if (i) { i.focus(); try { i.setSelectionRange(i.value.length, i.value.length); } catch (e) {} } }, 120);
  }

  /* ============================================================
   * LOCK — calculator shell + pin
   * ============================================================ */
  var CALC_ICON = {
    '÷': '<svg viewBox="0 0 24 24"><path d="M5.2 12h13.6"/><circle cx="12" cy="6.3" r="1.55" fill="currentColor" stroke="none"/><circle cx="12" cy="17.7" r="1.55" fill="currentColor" stroke="none"/></svg>',
    '×': '<svg viewBox="0 0 24 24"><path d="M6.6 6.6l10.8 10.8M17.4 6.6L6.6 17.4"/></svg>',
    '−': '<svg viewBox="0 0 24 24"><path d="M5.2 12h13.6"/></svg>',
    '+': '<svg viewBox="0 0 24 24"><path d="M12 5.2v13.6M5.2 12h13.6"/></svg>',
    '=': '<svg viewBox="0 0 24 24"><path d="M5.4 9.1h13.2M5.4 14.9h13.2"/></svg>',
    '⌫': '<svg viewBox="0 0 24 24"><path d="M9.7 5.8H19a2 2 0 0 1 2 2v8.4a2 2 0 0 1-2 2H9.7L3.4 12z"/><path d="M12.5 9.7l4.6 4.6M17.1 9.7l-4.6 4.6"/></svg>'
  };
  function buildCalcPad() {
    var keys = ['C', '⌫', '%', '÷', '7', '8', '9', '×', '4', '5', '6', '−', '1', '2', '3', '+', '0', '.', '='];
    var html = '';
    keys.forEach(function (k) {
      var cls = 'calc-k';
      if (['÷', '×', '−', '+'].indexOf(k) >= 0) cls += ' op';
      if (k === 'C' || k === '⌫' || k === '%') cls += ' fn';
      if (k === '=') cls += ' eqk';
      if (k === '0') cls += ' zero';
      html += '<button class="' + cls + '" data-k="' + k + '" aria-label="' + k + '">' + (CALC_ICON[k] || k) + '</button>';
    });
    $('#calcPad').innerHTML = html;
  }
  function renderCalc() { $('#calcExpr').textContent = calc.expr || '0'; }
  function calcReset() { calc.expr = ''; calc.justEq = false; }
  /* 手算四则：先 × ÷ 再 + −，支持小数、开头负号、后缀百分号（不 eval） */
  function calcCompute(s) {
    var i = 0;
    function num() {
      var st = i, dot = false;
      while (i < s.length && ((s[i] >= '0' && s[i] <= '9') || (s[i] === '.' && !dot))) { if (s[i] === '.') dot = true; i++; }
      return i > st ? parseFloat(s.slice(st, i)) : NaN;
    }
    function factor() {
      var sign = 1;
      while (s[i] === '+' || s[i] === '−') { if (s[i] === '−') sign = -sign; i++; }
      var v = num(); if (isNaN(v)) return NaN;
      if (s[i] === '%') { i++; v = v / 100; }
      return sign * v;
    }
    function term() {
      var v = factor();
      while (s[i] === '×' || s[i] === '÷') { var o = s[i++], r = factor(); v = o === '×' ? v * r : v / r; }
      return v;
    }
    function expr() {
      var v = term();
      while (s[i] === '+' || s[i] === '−') { var o = s[i++], r = term(); v = o === '+' ? v + r : v - r; }
      return v;
    }
    var out = expr();
    return i === s.length ? out : NaN;
  }
  function calcError() { calc.expr = '错误'; calc.justEq = false; renderCalc(); }
  function calcSubmit() {
    var e = (calc.expr || '').trim();
    if (!e || e === '错误') return;
    e = e.replace(/[÷×−+.]+$/, '');                     /* 末尾挂着的运算符 / 小数点先清掉 */
    if (!e || e === '−') { calcReset(); renderCalc(); return; }
    if (/^\d{4}$/.test(e) && DB.profile.pass) {          /* 4 位口令：按 = 当登机 */
      if (hash(e) === DB.profile.pass) {
        calcReset(); calc.fails = 0; renderCalc(); unlock(); beep('star'); return;
      }
      calc.fails++;
      if (calc.fails >= 5) { calc.fails = 0; toast('忘了口令？数据只在本机，卸载会清空全部航迹。'); }
    }
    if (!/^[0-9+−×÷.%\s]+$/.test(e)) { calcError(); return; }
    var v = calcCompute(e);
    if (!isFinite(v)) { calcError(); return; }
    v = Math.round(v * 1e8) / 1e8;
    calc.expr = String(v === 0 ? 0 : v);                 /* 避免 -0 */
    calc.justEq = true;
    renderCalc();
  }
  function calcPress(k) {
    var ops = '÷×−+';
    if (k === 'C') { calcReset(); vibrate(12); renderCalc(); return; }
    if (k === '⌫') { calc.expr = calc.expr === '错误' ? '' : calc.expr.slice(0, -1); calc.justEq = false; vibrate(12); renderCalc(); return; }
    if (k === '=') { vibrate(18); calcSubmit(); return; }
    if (calc.expr === '错误') calcReset();
    if (calc.justEq) {
      calc.justEq = false;
      if (ops.indexOf(k) < 0) calc.expr = '';            /* 结果后按数字：重新开一段；按运算符：接着算 */
    }
    var last = calc.expr.slice(-1);
    if (ops.indexOf(k) >= 0) {
      if (!calc.expr) { if (k === '−') { calc.expr = '−'; vibrate(10); } else vibrate(6); renderCalc(); return; }
      if (ops.indexOf(last) >= 0) { calc.expr = calc.expr.slice(0, -1) + k; vibrate(10); renderCalc(); return; }  /* 连按运算符：替换上一个 */
      if (last === '.') calc.expr = calc.expr.slice(0, -1);
      calc.expr += k; vibrate(10); renderCalc(); return;
    }
    if (k === '%') {
      if (!calc.expr || ops.indexOf(last) >= 0 || last === '%' || last === '.') { vibrate(6); return; }
      calc.expr += '%'; vibrate(10); renderCalc(); return;
    }
    var tail = calc.expr.split(/[÷×−+]/).pop();
    if (k === '.') {
      if (last === '%' || tail.indexOf('.') >= 0) { vibrate(6); return; }
      calc.expr += (tail === '' ? '0.' : '.'); vibrate(10); renderCalc(); return;
    }
    if (last === '%') { vibrate(6); return; }            /* 百分号后面只能接运算符 */
    if (tail === '0') calc.expr = calc.expr.slice(0, -1) + k;   /* 不出现 05 */
    else if (calc.expr.length < 24) calc.expr += k;
    vibrate(10); renderCalc();
  }

  function buildPinPad(el, onKey) {
    var keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '·', '0', '⌫'];
    el.innerHTML = '';
    keys.forEach(function (k) {
      var b = document.createElement('button');
      if (k === '·') { b.className = 'ghost'; b.textContent = ''; b.disabled = true; }
      else if (k === '⌫') { b.className = 'ghost'; b.textContent = '⌫'; }
      else b.textContent = k;
      if (k !== '·') b.addEventListener('click', function () { onKey(k); });
      el.appendChild(b);
    });
  }
  function paintDots(el, n) { $$('i', el).forEach(function (d, i) { d.classList.toggle('on', i < n); }); }

  function lockNow() {
    closeAllOv();
    locked = true;
    $('#scrOnboard').classList.add('hidden');
    $('#main').classList.add('hidden');
    $('#scrLock').classList.remove('hidden');
    calc.expr = ''; calc.fails = 0; calc.justEq = false; pinBuf = '';
    renderCalc();
    $('#lockHi').textContent = '欢迎回来，' + (DB.profile.name || '机长');
    paintDots($('#lockDots'), 0);
    if (DB.profile.shell) { $('#lockCalc').classList.remove('hidden'); $('#lockPin').classList.add('hidden'); }
    else { $('#lockCalc').classList.add('hidden'); $('#lockPin').classList.remove('hidden'); }
  }
  function unlock() {
    locked = false;
    $('#scrLock').classList.add('hidden');
    $('#scrOnboard').classList.add('hidden');
    $('#main').classList.remove('hidden');
    renderAll();
    popPage($('#pg-' + tab), 1);
  }

  function onLockPinKey(k) {
    if (k === '⌫') { pinBuf = pinBuf.slice(0, -1); paintDots($('#lockDots'), pinBuf.length); return; }
    if (!/^\d$/.test(k) || pinBuf.length >= 4) return;
    pinBuf += k; paintDots($('#lockDots'), pinBuf.length); vibrate(12);
    if (pinBuf.length === 4) {
      if (hash(pinBuf) === DB.profile.pass) { setTimeout(function () { pinBuf = ''; unlock(); beep('star'); }, 120); }
      else {
        var d = $('#lockDots'); d.classList.add('shake'); vibrate(70);
        setTimeout(function () { d.classList.remove('shake'); pinBuf = ''; paintDots(d, 0); }, 380);
        toast('口令不对，再试一次。');
      }
    }
  }

  /* ============================================================
   * ONBOARDING
   * ============================================================ */
  function showOnboard() {
    $('#scrLock').classList.add('hidden');
    $('#main').classList.add('hidden');
    $('#scrOnboard').classList.remove('hidden');
    obShow(1);
    if (!$('#obPad').getAttribute('data-ready')) {
      buildPinPad($('#obPad'), onObPadKey);
      $('#obPad').setAttribute('data-ready', '1');
    }
  }
  function obShow(step) {
    ob.step = step; ob.buf = '';
    ['ob1', 'ob2', 'ob3'].forEach(function (id, i) { $('#' + id).classList.toggle('hidden', i + 1 !== step); });
    if (step === 2) {
      paintDots($('#obDots'), 0);
      $('#ob2Title').textContent = ob.first ? '再输一次' : '设一个 4 位口令';
      $('#ob2Sub').textContent = ob.first ? '两次输入要一样，别忘了它。' : '打开时需要输入；如果被同事或室友拿到，它看起来只是一台计算器。';
    }
    if (step === 3) setTimeout(function () { var i = $('#obName'); if (i) i.focus(); }, 150);
  }
  function onObPadKey(k) {
    if (k === '⌫') { ob.buf = ob.buf.slice(0, -1); paintDots($('#obDots'), ob.buf.length); return; }
    if (!/^\d$/.test(k) || ob.buf.length >= 4) return;
    ob.buf += k; paintDots($('#obDots'), ob.buf.length); vibrate(12);
    if (ob.buf.length === 4) {
      if (!ob.first) {
        ob.first = ob.buf; ob.buf = '';
        setTimeout(function () { paintDots($('#obDots'), 0); $('#ob2Title').textContent = '再输一次'; $('#ob2Sub').textContent = '两次输入要一样，别忘了它。'; }, 180);
      } else if (ob.buf === ob.first) {
        DB.profile.pass = hash(ob.first);
        setTimeout(function () { obShow(3); }, 180);
      } else {
        var d = $('#obDots'); d.classList.add('shake'); vibrate(70);
        setTimeout(function () { d.classList.remove('shake'); ob.first = ''; ob.buf = ''; paintDots(d, 0); $('#ob2Title').textContent = '设一个 4 位口令'; toast('两次不一样，重新设一次。'); }, 380);
      }
    }
  }

  /* ============================================================
   * TABS
   * ============================================================ */
  var TAB_ORDER = ['home', 'log', 'stars', 'me'];
  function popPage(el, dir) {
    if (!el || !el.animate) return;
    el.classList.remove('enter');
    el.style.setProperty('--pgx', (dir * 16) + 'px');
    void el.offsetWidth;
    el.classList.add('enter');
    var done = function () { el.classList.remove('enter'); el.removeEventListener('animationend', done); };
    el.addEventListener('animationend', done);
  }
  function switchTab(name) {
    var prev = tab;
    tab = name;
    var dir = TAB_ORDER.indexOf(name) >= TAB_ORDER.indexOf(prev) ? 1 : -1;
    TAB_ORDER.forEach(function (t) {
      var el = $('#pg-' + t), on = t === name;
      el.classList.toggle('hidden', !on);
      if (on && t !== prev) popPage(el, dir);
    });
    $$('#tabbar .tab').forEach(function (b) { b.classList.toggle('on', b.getAttribute('data-tab') === name); });
    var p = $('#pages'); if (p) p.scrollTop = 0;
    if (name === 'log') renderLog();
    if (name === 'stars') { calOffset = 0; renderStars(); }
    if (name === 'me') renderMe();
    if (name === 'home') renderHome();
  }

  /* ============================================================
   * HOME
   * ============================================================ */
  function weekInfo() {
    var now = new Date(), start = new Date(now.getFullYear(), now.getMonth(), now.getDate() - 6);
    var days = [];
    for (var i = 0; i < 7; i++) {
      var d = new Date(start.getFullYear(), start.getMonth(), start.getDate() + i);
      days.push({ key: dayKey(d.getTime()), label: '日一二三四五六'[d.getDay()], count: 0, ts: d.getTime(), today: dayKey(d.getTime()) === todayKey() });
    }
    var map = {}; days.forEach(function (d) { map[d.key] = d; });
    var periodCount = {}, moodCount = {}, total = 0, dust = 0, startTs = start.getTime();
    DB.entries.forEach(function (e) {
      if (e.ts >= startTs) { total++; if (map[dayKey(e.ts)]) map[dayKey(e.ts)].count++; var p = periodOf(e.ts); periodCount[p] = (periodCount[p] || 0) + 1; moodCount[e.mood] = (moodCount[e.mood] || 0) + 1; dust += 10 + (e.note ? 5 : 0); }
    });
    var topPeriod = '', pMax = 0; Object.keys(periodCount).forEach(function (k) { if (periodCount[k] > pMax) { pMax = periodCount[k]; topPeriod = k; } });
    var topMood = '', mMax = 0; Object.keys(moodCount).forEach(function (k) { if (moodCount[k] > mMax) { mMax = moodCount[k]; topMood = MOODS[k]; } });
    return { days: days, total: total, topPeriod: topPeriod, topMood: topMood, dust: dust };
  }
  function renderHome() {
    var now = new Date(), w = weekInfo(), lit = starsLit();
    var skinObj = SKINS.filter(function (x) { return x.id === DB.skin; })[0] || SKINS[0];
    $('#homeKicker').textContent = WD[now.getDay()] + ' · ' + (now.getMonth() + 1) + '.' + pad(now.getDate());
    $('#homeGreet').textContent = greeting() + '，' + (DB.profile.name || '机长');
    $('#homeAva').textContent = (DB.profile.name || '机').slice(0, 1);
    $('#miniStars').innerHTML = lit + ' <small>/ 88</small>';
    $('#miniDust').textContent = DB.stardust + ' ✦';
    var mw = $('#miniWeek'); if (mw) mw.textContent = w.total;
    var hs = $('#heroSkin'); if (hs) hs.textContent = skinObj.name;
    var hss = $('#homeSkinSub'); if (hss) hss.textContent = '当前：' + skinObj.name;
    $('#homeReportSub').textContent = w.total > 0 ? ('本周 ' + w.total + ' 次 · 最常 ' + w.topPeriod) : '这周还没起飞';
    var st = siteStats();
    $('#homeSiteSub').textContent = st.length ? ('记过 ' + st.length + ' 个网站') : '记录常去的网站';
    document.body.setAttribute('data-skin', DB.skin || 'moss');
  }

  /* ============================================================
   * RECORD
   * ============================================================ */
  function openRecord() {
    rec = { dur: 30, mood: 4, tags: [], note: '' };
    var now = new Date();
    $('#recNo').textContent = 'NO.' + flightNum(DB.entries.length);
    $('#recTime').textContent = (now.getMonth() + 1) + '.' + pad(now.getDate()) + ' ' + WD[now.getDay()] + ' · ' + pad(now.getHours()) + ':' + pad(now.getMinutes()) + ' · 自动填入';
    $$('#recDur .chip').forEach(function (c) { c.classList.toggle('on', +c.getAttribute('data-dur') === 30); });
    $$('#recMood i').forEach(function (d) { d.classList.toggle('on', +d.getAttribute('data-m') === 4); });
    $('#recMoodName').textContent = MOODS[4];
    $('#recNote').value = '';
    $('#recSite').value = '';
    renderQuickSites();
    $$('#recTags .chip').forEach(function (c) { c.classList.remove('on'); });
    openOv('ovRecord');
    vibrate(14);
  }
  function saveRecord() {
    var now = Date.now();
    var note = ($('#recNote').value || '').trim().slice(0, 120);
    var before = starsLit();
    var entry = {
      id: 'e' + now + Math.floor(Math.random() * 1000),
      ts: now, dur: rec.dur, mood: rec.mood, tags: rec.tags.slice(), note: note,
      site: normSite($('#recSite').value),
      dest: pick(DEST), gate: pick(GATES), seat: pick(SEATS), hideTime: false, care: pick(CARE)
    };
    DB.entries.push(entry);
    var after = starsLit();
    var lit = after > before;
    var dust = 10 + (note ? 5 : 0);
    DB.stardust += dust;
    save();
    closeOv('ovRecord');
    renderAll();
    showResult(DB.entries.length - 1, lit, dust);
  }

  /* ---------- boarding pass canvas ---------- */
  function rr(ctx, x, y, w, h, r) {
    ctx.beginPath();
    ctx.moveTo(x + r, y);
    ctx.arcTo(x + w, y, x + w, y + h, r);
    ctx.arcTo(x + w, y + h, x, y + h, r);
    ctx.arcTo(x, y + h, x, y, r);
    ctx.arcTo(x, y, x + w, y, r);
    ctx.closePath();
  }
  function drawPass(entry, num) {
    var cv = $('#passCanvas'), ctx = cv.getContext('2d');
    var W = 720, H = 440;
    var ink = '#1A2A21', muted = '#6C7B6A', accent = '#B5522A', paper = '#F7F1E1';
    ctx.clearRect(0, 0, W, H);
    /* ticket body (transparent canvas: the glass sheet shows through the punched corners) */
    rr(ctx, 18, 16, 684, 408, 24); ctx.fillStyle = paper; ctx.fill();
    ctx.save(); rr(ctx, 18, 16, 684, 408, 24); ctx.clip();
    var pg = ctx.createLinearGradient(0, 16, 0, 424);
    pg.addColorStop(0, 'rgba(255,255,255,.6)'); pg.addColorStop(.45, 'rgba(255,255,255,0)');
    ctx.fillStyle = pg; ctx.fillRect(18, 16, 684, 408);
    ctx.restore();
    rr(ctx, 32, 30, 656, 380, 16); ctx.strokeStyle = 'rgba(26,42,33,.16)'; ctx.lineWidth = 1.5; ctx.stroke();
    /* punch transparent notches */
    ctx.save(); ctx.globalCompositeOperation = 'destination-out'; ctx.fillStyle = '#000';
    ctx.beginPath(); ctx.arc(18, 218, 15, 0, Math.PI * 2); ctx.fill();
    ctx.beginPath(); ctx.arc(702, 218, 15, 0, Math.PI * 2); ctx.fill();
    ctx.restore();
    /* perforation */
    ctx.strokeStyle = 'rgba(26,42,33,.4)'; ctx.lineWidth = 2; ctx.setLineDash([8, 8]);
    ctx.beginPath(); ctx.moveTo(50, 218); ctx.lineTo(670, 218); ctx.stroke(); ctx.setLineDash([]);

    /* header */
    ctx.textBaseline = 'alphabetic';
    ctx.fillStyle = ink; ctx.font = '800 25px sans-serif'; ctx.textAlign = 'left';
    ctx.fillText('DEERLY AIR', 52, 72);
    ctx.font = '600 15px sans-serif'; var pill = 'ECONOMY · 经济舱';
    var pw = ctx.measureText(pill).width + 30;
    rr(ctx, 668 - pw, 50, pw, 30, 15); ctx.strokeStyle = 'rgba(26,42,33,.5)'; ctx.lineWidth = 1.5; ctx.stroke();
    ctx.fillStyle = muted; ctx.textAlign = 'center'; ctx.fillText(pill, 668 - pw / 2, 71);

    /* route */
    ctx.font = '600 13px sans-serif'; ctx.fillStyle = muted;
    ctx.textAlign = 'left'; ctx.fillText('FROM · 起点', 52, 126);
    ctx.textAlign = 'right'; ctx.fillText('TO · 目的地', 668, 126);
    ctx.fillStyle = ink; ctx.font = '900 58px sans-serif'; ctx.textAlign = 'left'; ctx.fillText('此刻', 50, 190);
    ctx.fillStyle = accent; ctx.textAlign = 'right'; ctx.fillText(entry.dest, 668, 190);
    ctx.font = '700 40px sans-serif'; ctx.textAlign = 'center'; ctx.fillStyle = accent; ctx.fillText('→', 356, 178);

    /* meta 2x2 */
    function meta(x, y, label, value, mono) {
      ctx.textAlign = 'left'; ctx.fillStyle = muted; ctx.font = '600 12px sans-serif'; ctx.fillText(label, x, y);
      ctx.fillStyle = ink; ctx.font = (mono ? '800 25px monospace' : '800 25px sans-serif'); ctx.fillText(value, x, y + 32);
    }
    var fn = 'DEER-' + num;
    meta(52, 252, '航班 FLIGHT', fn, true);
    meta(392, 252, '登机 BOARDING', entry.hideTime ? '--:--' : fmtHM(entry.ts), true);
    meta(52, 306, '登机口 GATE', entry.gate, false);
    meta(392, 306, '座位 SEAT', entry.seat, true);

    /* barcode */
    var seed = 0, str = entry.id + entry.dest + num;
    for (var i = 0; i < str.length; i++) seed = (seed * 31 + str.charCodeAt(i)) >>> 0;
    var bx = 52;
    ctx.fillStyle = ink;
    while (bx < 352) {
      seed = (seed * 1103515245 + 12345) >>> 0;
      var wbar = 2 + (seed % 4);
      if ((seed >>> 8) % 3 !== 0) ctx.fillRect(bx, 352, wbar, 42);
      bx += wbar + 2 + ((seed >>> 12) % 3);
    }
    ctx.textAlign = 'right'; ctx.fillStyle = muted; ctx.font = '600 12px sans-serif'; ctx.fillText('登机牌 NO.', 668, 368);
    ctx.fillStyle = ink; ctx.font = '800 28px monospace'; ctx.fillText(String(num), 668, 396);
    /* footer */
    ctx.textAlign = 'center'; ctx.fillStyle = 'rgba(108,123,106,.95)'; ctx.font = '500 11px sans-serif';
    ctx.fillText('娱乐向记录 · 仅存本机 · 非医疗/健康凭证', 360, 416);
  }

  function showResult(idx, lit, dust, review) {
    var entry = DB.entries[idx], num = flightNum(idx);
    passCtx = { idx: idx, num: num };
    $('#resCare').textContent = entry.care || pick(CARE);
    if (review) {
      $('#resTitle').textContent = '电子登机牌';
      $('#resStar').textContent = '航班 DEER-' + num + ' · ' + fmtWhen(entry.ts) + ' ' + WD[new Date(entry.ts).getDay()];
      $('#resDust').textContent = '';
    } else {
      $('#resTitle').textContent = '已返航，登机牌打印好了';
      $('#resStar').textContent = lit ? ('已点亮第 ' + starsLit() + ' 颗星') : '今天已点亮过星 · 记录不限次';
      $('#resDust').textContent = '+ ' + dust + ' 星尘';
      beep(lit ? 'star' : 'ding');
      vibrate(lit ? [18, 40, 24] : 18);
    }
    $('#btnToggleTime').textContent = entry.hideTime ? '显示时间' : '隐藏时间';
    drawPass(entry, num);
    openOv('ovResult');
  }

  function savePassImage() {
    var cv = $('#passCanvas');
    try {
      var dataUrl = cv.toDataURL('image/png');
      var b64 = dataUrl.replace(/^data:image\/png;base64,/, '');
      if (hasBridge()) {
        var msg = window.DeerBridge.saveImage(b64, 'deerly-' + Date.now() + '.png');
        toast(msg || '正在保存登机牌…');
        vibrate(20);
      } else {
        var a = document.createElement('a');
        a.href = dataUrl; a.download = 'deerly-pass.png'; document.body.appendChild(a); a.click(); document.body.removeChild(a);
        toast('已保存登机牌');
      }
    } catch (e) { toast('保存失败，长按图片试试'); }
  }

  /* ============================================================
   * LOG
   * ============================================================ */
  function renderLog() {
    var kw = ($('#logSearch').value || '').trim().toLowerCase();
    $('#logCount').textContent = DB.entries.length + ' 条';
    var list = DB.entries.slice().reverse().filter(function (e) {
      if (!kw) return true;
      var hay = (e.note + ' ' + (e.tags || []).join(' ') + ' ' + e.dest + ' ' + (e.site || '') + ' ' + MOODS[e.mood]).toLowerCase();
      return hay.indexOf(kw) >= 0;
    });
    var box = $('#logList');
    if (!DB.entries.length) {
      box.innerHTML = '<div class="empty-state"><b>还没有起飞记录</b>点「首页」那张封面，记录一次，<br>随手写一句，就会出现在这里。</div>';
      return;
    }
    if (!list.length) {
      box.innerHTML = '<div class="empty-state"><b>没搜到相关的记录</b>换个词试试，或者清空搜索框。</div>';
      return;
    }
    box.innerHTML = list.map(function (e) {
      var d = new Date(e.ts);
      var artIdx = 0, dk = String(e.dest || '鹿'); for (var ci = 0; ci < dk.length; ci++) artIdx = (artIdx * 31 + dk.charCodeAt(ci)) % 4;
      var tags = (e.tags || []).map(function (t) { return '<span>#' + t + '</span>'; }).join('');
      return '<div class="log-item" data-id="' + e.id + '">' +
        '<span class="log-art la-' + artIdx + '">' + escapeHtml(dk.slice(0, 1)) + '</span>' +
        '<div class="log-main">' +
        '<span class="log-meta">' + (d.getMonth() + 1) + '.' + pad(d.getDate()) + ' ' + WD[d.getDay()] + ' ' + fmtHM(e.ts) + ' · ' + MOODS[e.mood] + (e.dur ? ' · ' + fmtDur(e.dur) : '') + '</span>' +
        (e.note ? '<p class="log-note">' + escapeHtml(e.note) + '</p>' : '<p class="log-note empty">这次没有留言</p>') +
        '<div class="log-tags"><span class="dest">→ ' + escapeHtml(e.dest) + '</span>' + (e.site ? '<span class="site">' + escapeHtml(e.site) + '</span>' : '') + tags + '</div>' +
        '</div>' +
        '<button class="log-del" data-del="' + e.id + '" aria-label="删除">×</button>' +
        '</div>';
    }).join('');
  }
  function escapeHtml(s) { return String(s).replace(/[&<>"']/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]; }); }

  /* ============================================================
   * STARS + SKINS
   * ============================================================ */
  function buildStarSvg(lit) {
    var now = new Date(), m = now.getMonth() + 1;
    var cur = (m === 12 || m <= 2) ? 'winter' : (m <= 5 ? 'spring' : (m <= 8 ? 'summer' : 'autumn'));
    var seasons = [
      { k: 'winter', name: '冬', cx: 80, cy: 54 },
      { k: 'spring', name: '春', cx: 240, cy: 50 },
      { k: 'summer', name: '夏', cx: 78, cy: 138 },
      { k: 'autumn', name: '秋', cx: 242, cy: 138 }
    ];
    /* rotate so current season is first (lights up first) */
    var idx = seasons.map(function (s) { return s.k; }).indexOf(cur);
    var order = seasons.slice(idx).concat(seasons.slice(0, idx));
    var seed = 20261221;
    function rnd() { seed = (seed * 1664525 + 1013904223) >>> 0; return seed / 4294967296; }
    var all = [], clusters = [];
    order.forEach(function (s, ci) {
      var pts = [];
      for (var i = 0; i < 22; i++) {
        var ang = (i / 22) * Math.PI * 2 + (rnd() - 0.5) * 0.5;
        var rad = Math.sqrt(rnd()) * 0.92;
        var x = s.cx + Math.cos(ang) * rad * 50;
        var y = s.cy + Math.sin(ang) * rad * 28;
        pts.push({ x: x, y: y, i: pts.length });
      }
      pts.sort(function (a, b) { return a.x - b.x; });
      clusters.push({ s: s, pts: pts, ci: ci });
      pts.forEach(function (p) { all.push({ season: s.k, x: p.x, y: p.y, gi: all.length }); });
    });
    var svg = '<svg viewBox="0 0 320 190" xmlns="http://www.w3.org/2000/svg">';
    svg += '<rect x="0" y="0" width="320" height="190" fill="rgba(0,0,0,0)"/>';
    /* background micro stars */
    for (var b = 0; b < 26; b++) {
      svg += '<circle cx="' + (rnd() * 320).toFixed(1) + '" cy="' + (rnd() * 190).toFixed(1) + '" r="' + (0.5 + rnd() * 0.5).toFixed(2) + '" fill="#FFFFFF" opacity="' + (0.10 + rnd() * 0.16).toFixed(2) + '"/>';
    }
    /* faint cluster lines */
    clusters.forEach(function (c) {
      svg += '<polyline points="' + c.pts.map(function (p) { return p.x.toFixed(1) + ',' + p.y.toFixed(1); }).join(' ') + '" fill="none" stroke="rgba(255,255,255,.10)" stroke-width="0.8"/>';
      svg += '<line x1="' + c.pts[2].x.toFixed(1) + '" y1="' + c.pts[2].y.toFixed(1) + '" x2="' + c.pts[8].x.toFixed(1) + '" y2="' + c.pts[8].y.toFixed(1) + '" stroke="rgba(255,255,255,.06)" stroke-width="0.8"/>';
    });
    /* stars */
    all.forEach(function (st) {
      var on = st.gi < lit;
      if (on) {
        svg += '<circle cx="' + st.x.toFixed(1) + '" cy="' + st.y.toFixed(1) + '" r="6.5" fill="var(--st)" opacity=".2"/>';
        svg += '<circle cx="' + st.x.toFixed(1) + '" cy="' + st.y.toFixed(1) + '" r="2.5" fill="var(--st)"/>';
        svg += '<circle cx="' + st.x.toFixed(1) + '" cy="' + st.y.toFixed(1) + '" r="1" fill="#FFFFFF" opacity=".95"/>';
      } else {
        svg += '<circle cx="' + st.x.toFixed(1) + '" cy="' + st.y.toFixed(1) + '" r="1.6" fill="#FFFFFF" opacity=".17"/>';
      }
    });
    /* season letters */
    clusters.forEach(function (c) {
      svg += '<text x="' + c.s.cx + '" y="' + (c.s.cy + 42) + '" text-anchor="middle" font-size="10" fill="rgba(255,255,255,.34)" font-family="sans-serif">' + c.s.name + '</text>';
    });
    svg += '</svg>';
    return { svg: svg, clusters: clusters, order: order };
  }
  function renderStars() {
    renderCalendar();
    var lit = starsLit();
    var built = buildStarSvg(lit);
    document.body.setAttribute('data-skin', DB.skin || 'moss');
    $('#starTitle').textContent = '星图';
    $('#starDustPill').textContent = '✦ ' + DB.stardust;
    $('#starNum').textContent = lit;
    $('#starMonth').textContent = '本月记录 ' + monthCount() + ' 次';
    $('#starMap').innerHTML = built.svg;
    /* season progress in current-first order */
    var html = '';
    built.clusters.forEach(function (c) {
      var cnt = seasonLit(built, c.s.k, lit);
      html += '<div class="season' + (cnt >= 22 ? ' done' : '') + '" data-k="' + c.s.k + '"><b>' + c.s.name + '季</b><span>' + cnt + ' / 22</span></div>';
    });
    $('#seasonRow').innerHTML = html;
    $('#collectCard').innerHTML = lit >= 88
      ? '<b>COLLECT</b><span>已集齐 88 颗星 · 点击阅读《极夜航线》</span>'
      : '<b>COLLECT</b><span>集齐四季 88 颗星，解锁短篇《极夜航线》。每天第一次记录点亮 1 颗，不用赶。</span>';
  }
  /* ---------- monthly calendar ---------- */
  function renderCalendar() {
    var now = new Date(), todayK = todayKey();
    var cur = new Date(now.getFullYear(), now.getMonth() + calOffset, 1);
    var y = cur.getFullYear(), m = cur.getMonth();
    var byDay = {};
    DB.entries.forEach(function (e) {
      var k = dayKey(e.ts);
      if (!byDay[k]) byDay[k] = { count: 0, moods: {}, last: 0 };
      byDay[k].count++;
      byDay[k].moods[e.mood] = (byDay[k].moods[e.mood] || 0) + 1;
      if (e.ts > byDay[k].last) byDay[k].last = e.ts;
    });
    $('#calTitle').textContent = y + ' 年 ' + (m + 1) + ' 月';
    var lead = (new Date(y, m, 1).getDay() + 6) % 7; /* 周一为一周第一天 */
    var days = new Date(y, m + 1, 0).getDate();
    var html = '', total = 0, litDays = 0, d, i;
    for (i = 0; i < lead; i++) html += '<span class="cal-day blank"></span>';
    for (d = 1; d <= days; d++) {
      var k = y + '-' + pad(m + 1) + '-' + pad(d);
      var rc = byDay[k], cls = 'cal-day';
      if (rc) { cls += ' l' + Math.min(3, rc.count); total += rc.count; litDays++; }
      if (k === todayK) cls += ' today';
      else if (!rc && new Date(y, m, d).getTime() > now.getTime()) cls += ' future';
      html += '<button class="' + cls + '" data-k="' + k + '"' +
        (rc ? ' aria-label="' + (m + 1) + ' 月 ' + d + ' 日，记录 ' + rc.count + ' 次"' : '') +
        '><span>' + d + '</span>' + (rc ? '<i class="dot"></i>' : '') + '</button>';
    }
    var cells = Math.ceil((lead + days) / 7) * 7;
    for (i = lead + days; i < cells; i++) html += '<span class="cal-day blank"></span>';
    $('#calGrid').innerHTML = html;
    $('#calInfo').textContent = total > 0 ? ('本月起飞 ' + total + ' 次 · 点亮 ' + litDays + ' 天') : '本月还没起飞';
  }
  function onCalDayClick(k) {
    var list = DB.entries.filter(function (e) { return dayKey(e.ts) === k; });
    if (!list.length) { renderCalendar(); return; }
    var moods = {}, topM = 0, topC = 0;
    list.forEach(function (e) { moods[e.mood] = (moods[e.mood] || 0) + 1; });
    Object.keys(moods).forEach(function (m) { if (moods[m] > topC) { topC = moods[m]; topM = +m; } });
    var last = list.reduce(function (a, b) { return a.ts > b.ts ? a : b; });
    var p = k.split('-');
    $('#calInfo').textContent = (+p[1]) + '.' + pad(+p[2]) + ' · 起飞 ' + list.length + ' 次 · 心情 ' + MOODS[topM] + ' · 最近 ' + fmtHM(last.ts);
  }
  function renderSkins() {
    var sk = '';
    SKINS.forEach(function (s) {
      var owned = DB.owned.indexOf(s.id) >= 0;
      var cur = DB.skin === s.id;
      sk += '<button class="skin' + (cur ? ' cur' : '') + '" data-skin-id="' + s.id + '">' +
        '<div class="art"></div>' +
        (cur ? '<span class="cur-tag">使用中</span>' : (owned ? '' : '<span class="lock">✦ ' + s.price + '</span>')) +
        '<b>' + s.name + '</b><span>' + (owned ? (cur ? '当前涂装' : '点击换上') : s.desc) + '</span></button>';
    });
    $('#skins').innerHTML = sk;
    var d = $('#skinDust'); if (d) d.textContent = '✦ ' + DB.stardust;
  }
  function openSkins() {
    renderSkins();
    openOv('ovSkins');
  }
  function seasonLit(built, k, lit) {
    /* global index = position in flattened list = (clusterIdx * 22 + localIdx sorted by x) */
    var cnt = 0;
    built.clusters.forEach(function (c) {
      if (c.s.k !== k) return;
      var base = c.ci * 22;
      c.pts.forEach(function (p, i) { if (base + i < lit) cnt++; });
    });
    return cnt;
  }
  function onSkinClick(id) {
    var s = SKINS.filter(function (x) { return x.id === id; })[0]; if (!s) return;
    if (DB.owned.indexOf(id) >= 0) {
      if (DB.skin !== id) { DB.skin = id; save(); renderSkins(); renderHome(); beep('ding'); toast('已换上 ' + s.name); }
      return;
    }
    if (DB.stardust >= s.price) {
      askConfirm('换上 ' + s.name + '？', '将消耗 ' + s.price + ' 星尘，剩余 ' + (DB.stardust - s.price) + ' ✦。', '兑换并换上', function () {
        DB.stardust -= s.price; DB.owned.push(id); DB.skin = id; save(); renderSkins(); renderHome(); beep('star'); toast(s.name + ' 已加入机库');
      });
    } else {
      toast('星尘还差 ' + (s.price - DB.stardust) + ' ✦，慢慢来');
    }
  }

  /* ============================================================
   * REPORT
   * ============================================================ */
  function openReport() {
    var w = weekInfo();
    var max = 0; w.days.forEach(function (d) { if (d.count > max) max = d.count; });
    var bars = '';
    w.days.forEach(function (d) {
      var h = d.count > 0 ? Math.max(10, Math.round(d.count / max * 100)) : 4;
      bars += '<div class="bar-col' + (d.today ? ' today' : '') + '"><div class="bar' + (d.count === 0 ? ' zero' : (d.count === max ? ' peak' : '')) + '" style="height:' + h + '%"></div><label>' + d.label + '</label></div>';
    });
    $('#repBars').innerHTML = bars;
    var first = w.days[0].ts, last = w.days[6].ts;
    $('#repWeek').textContent = (new Date(first).getMonth() + 1) + '.' + pad(new Date(first).getDate()) + ' – ' + (new Date(last).getMonth() + 1) + '.' + pad(new Date(last).getDate());
    $('#repStats').innerHTML =
      '<div class="stat"><b>' + w.total + ' <small>次</small></b><span>本周起飞</span></div>' +
      '<div class="stat"><b>' + (w.topPeriod || '—') + '</b><span>最常时段</span></div>' +
      '<div class="stat"><b>' + (w.topMood || '—') + '</b><span>最常心情</span></div>';
    $('#repNote').innerHTML = w.total > 0
      ? '<b>本周小结：</b>飞了 ' + w.total + ' 次，最常在' + w.topPeriod + '，心情偏「' + w.topMood + '」。星尘 +' + w.dust + '。下周照自己的节奏来就好，没有目标，也不用追赶。'
      : '<b>本周小结：</b>这周还没起飞，不着急。天空一直给你留着，想记的时候随时来。';
    var dn = new Date(), doy = Math.floor((dn - new Date(dn.getFullYear(), 0, 0)) / 86400000);
    $('#repTower').textContent = TOWER[doy % TOWER.length];
    openOv('ovReport');
  }

  /* ============================================================
   * FORTUNE / EXPORT / DISCLAIMER / ME
   * ============================================================ */
  function openSites() {
    var st = siteStats();
    var html;
    if (!st.length) {
      html = '<p class="tx-p">还没有记过网址。下次点「记录这次起飞」时，在「起飞的网址」里贴上域名，这里就会按次数替你排好。</p>';
    } else {
      html = '<div class="site-list">' + st.map(function (x, i) {
        return '<div class="site-row"><span class="site-rank">' + (i + 1) + '</span><div class="site-main"><b>' + escapeHtml(x.site) + '</b><span>' + x.count + ' 次 · 最近 ' + fmtWhen(x.last) + ' ' + fmtHM(x.last) + '</span></div></div>';
      }).join('') + '</div><p class="tx-p">共 ' + st.length + ' 个网站。只存在本机，不会出现在登机牌或分享图里。</p>';
    }
    openText({ kicker: 'SITES · LOCAL', title: '起飞网址', html: html, actions: [{ label: '知道了', cls: 'btn-amber', fn: null }] });
  }
  function openExport() {
    var json = JSON.stringify(DB, null, 2);
    openText({
      kicker: 'EXPORT', title: '导出数据',
      html: '<p style="margin:4px 0 10px;font-size:12px;color:var(--muted)">全部数据都在这里了。复制保存下来，换手机也能留个底。</p>' +
        '<textarea class="textarea" id="exportBox" readonly>___EXP___</textarea>'.replace('___EXP___', function () { return escapeHtml(json); }),
      actions: [
        { label: '关闭', cls: 'btn-ghost', fn: null },
        { label: '复制全部', cls: 'btn-amber', fn: function () {
            var box = $('#exportBox'); if (!box) return;
            box.focus(); box.select();
            var ok = false; try { ok = document.execCommand('copy'); } catch (e) {}
            if (!ok) { try { navigator.clipboard.writeText(json); ok = true; } catch (e2) {} }
            toast(ok ? '已复制到剪贴板' : '请长按文本框全选复制');
          } }
      ]
    });
  }
  function openDisclaimer() {
    openText({ kicker: '18+ · NOT MEDICAL', title: '免责声明', html: '<div>' + escapeHtml(DISCLAIMER).replace(/\n/g, '<br>') + '</div>', actions: [{ label: '我知道了', cls: 'btn-amber', fn: null }] });
  }
  function openStory() {
    openText({ kicker: 'COLLECT · 88', title: '极夜航线', html: '<div class="tx-body">' + escapeHtml(STORY).replace(/\n/g, '<br>') + '</div>', actions: [{ label: '合上杂志', cls: 'btn-amber', fn: null }] });
  }
  function renderMe() {
    var p = DB.profile, ch = (p.name || '机').slice(0, 1);
    var a2 = $('#meAva2'); if (a2) a2.textContent = ch;
    var n2 = $('#meName2'); if (n2) n2.textContent = p.name || '机长';
    var a1 = $('#meAva'); if (a1) a1.textContent = ch;
    $('#meNameText').textContent = p.name || '机长';
    $('#swShell').checked = !!p.shell;
    $('#swSound').checked = !!p.sound;
  }

  function changePass() {
    askInput('输入当前口令', '先确认是你本人。', '', { kicker: 'PASSCODE', max: 4, mode: 'numeric' }, function (oldv) {
      if (hash(oldv) !== DB.profile.pass) { toast('当前口令不对'); return; }
      askInput('设一个新口令', '4 位数字，记牢它。', '', { kicker: 'PASSCODE', max: 4, mode: 'numeric' }, function (n1) {
        if (!/^\d{4}$/.test(n1)) { toast('要 4 位数字'); return; }
        askInput('再输一次', '和上一步保持一致。', '', { kicker: 'PASSCODE', max: 4, mode: 'numeric' }, function (n2) {
          if (n2 !== n1) { toast('两次不一样，口令没改'); return; }
          DB.profile.pass = hash(n1); save(); toast('口令已更新');
        });
      });
    });
  }

  function renderAll() {
    document.body.setAttribute('data-skin', DB.skin || 'moss');
    renderHome();
    renderStars();
    renderSkins();
    renderLog();
    renderMe();
  }

  /* ============================================================
   * EVENTS
   * ============================================================ */
  function bindEvents() {
    /* onboarding */
    $('#btnAgeOk').addEventListener('click', function () { vibrate(14); obShow(2); });
    $('#btnFinishOb').addEventListener('click', function () {
      var nm = ($('#obName').value || '').trim().slice(0, 8) || '机长';
      DB.profile.name = nm; DB.onboarded = true; save();
      ob.first = ''; ob.second = ''; ob.buf = ''; ob.name = '';
      beep('star');
      unlock();
    });

    /* calculator */
    $('#calcPad').addEventListener('click', function (e) {
      var b = e.target.closest('button'); if (!b) return;
      calcPress(b.getAttribute('data-k'));
    });

    /* tabs */
    $('#tabbar').addEventListener('click', function (e) {
      var b = e.target.closest('.tab'); if (!b) return;
      vibrate(10); switchTab(b.getAttribute('data-tab'));
    });

    /* home */
    $('#btnLaunch').addEventListener('click', openRecord);
    $('#btnReport').addEventListener('click', openReport);
    $('#btnSites').addEventListener('click', openSites);
    $('#btnSkins').addEventListener('click', function () { vibrate(10); openSkins(); });
    $('#btnPass').addEventListener('click', function () {
      vibrate(10);
      if (!DB.entries.length) { toast('还没有航迹，先记一笔，登机牌就打印好了。'); return; }
      showResult(DB.entries.length - 1, false, 0, true);
    });

    /* record sheet */
    $('#recDur').addEventListener('click', function (e) {
      var c = e.target.closest('.chip'); if (!c) return;
      var v = +c.getAttribute('data-dur');
      if (rec.dur === v) { rec.dur = null; c.classList.remove('on'); }
      else { rec.dur = v; $$('#recDur .chip').forEach(function (x) { x.classList.toggle('on', x === c); }); }
      vibrate(10);
    });
    $('#recSite').addEventListener('input', syncQuickOn);
    $('#siteQuick').addEventListener('click', function (e) {
      var c = e.target.closest('.chip'); if (!c) return;
      var v = c.getAttribute('data-site'), inp = $('#recSite');
      inp.value = (normSite(inp.value) === v) ? '' : v;
      syncQuickOn(); vibrate(8);
    });
    $('#recMood').addEventListener('click', function (e) {
      var d = e.target.closest('i'); if (!d) return;
      rec.mood = +d.getAttribute('data-m');
      $$('#recMood i').forEach(function (x) { x.classList.toggle('on', +x.getAttribute('data-m') <= rec.mood && +x.getAttribute('data-m') === rec.mood); });
      $('#recMoodName').textContent = MOODS[rec.mood];
      vibrate(10);
    });
    $('#recTags').addEventListener('click', function (e) {
      var c = e.target.closest('.chip'); if (!c) return;
      var t = c.getAttribute('data-tag'), i = rec.tags.indexOf(t);
      if (i >= 0) { rec.tags.splice(i, 1); c.classList.remove('on'); } else { rec.tags.push(t); c.classList.add('on'); }
      vibrate(8);
    });
    $('#btnSaveRec').addEventListener('click', function () { vibrate(18); saveRecord(); });

    /* result */
    $('#btnSavePass').addEventListener('click', savePassImage);
    $('#btnToggleTime').addEventListener('click', function () {
      if (!passCtx) return;
      var e = DB.entries[passCtx.idx]; if (!e) return;
      e.hideTime = !e.hideTime; save();
      $('#btnToggleTime').textContent = e.hideTime ? '显示时间' : '隐藏时间';
      drawPass(e, passCtx.num); vibrate(12);
    });
    $('#btnReroll').addEventListener('click', function () {
      if (!passCtx) return;
      var e = DB.entries[passCtx.idx]; if (!e) return;
      var old = e.dest; do { e.dest = pick(DEST); } while (e.dest === old);
      e.gate = pick(GATES); save(); drawPass(e, passCtx.num); renderLog(); vibrate(12);
    });

    /* log */
    $('#logSearch').addEventListener('input', renderLog);
    $('#logList').addEventListener('click', function (e) {
      var b = e.target.closest('.log-del');
      if (b) {
        var id = b.getAttribute('data-del');
        askConfirm('删除这条航迹？', '删除后无法恢复，对应的留言、标签也会一起消失。', '删除', function () {
          DB.entries = DB.entries.filter(function (x) { return x.id !== id; });
          save(); renderAll(); toast('已删除');
        });
        return;
      }
      /* 点任意一条日志：翻出那次的电子登机牌 */
      var item = e.target.closest('.log-item'); if (!item) return;
      var lid = item.getAttribute('data-id');
      for (var i = 0; i < DB.entries.length; i++) {
        if (DB.entries[i].id === lid) { vibrate(10); showResult(i, false, 0, true); break; }
      }
    });

    /* stars / calendar */
    $('#calPrev').addEventListener('click', function () { calOffset--; renderCalendar(); vibrate(8); });
    $('#calNext').addEventListener('click', function () { calOffset++; renderCalendar(); vibrate(8); });
    $('#calGrid').addEventListener('click', function (e) {
      var b = e.target.closest('.cal-day'); if (!b || b.classList.contains('blank')) return;
      vibrate(8); onCalDayClick(b.getAttribute('data-k'));
    });
    $('#skins').addEventListener('click', function (e) {
      var s = e.target.closest('.skin'); if (!s) return;
      onSkinClick(s.getAttribute('data-skin-id'));
    });
    $('#collectCard').addEventListener('click', function () {
      if (starsLit() >= 88) openStory();
      else toast('还差 ' + (88 - starsLit()) + ' 颗星，每天第一次记录点亮 1 颗。');
    });

    /* me */
    $('#rowName').addEventListener('click', function () {
      askInput('怎么称呼你？', '只显示在本机，最多 8 个字。', DB.profile.name, { kicker: 'CALLSIGN', max: 8 }, function (v) {
        DB.profile.name = v || '机长'; save(); renderMe(); renderHome(); toast('已更新昵称');
      });
    });
    $('#rowPass').addEventListener('click', changePass);
    $('#swShell').addEventListener('change', function () {
      DB.profile.shell = this.checked; save(); toast(this.checked ? '下次启动先看到计算器' : '下次启动直接输口令');
    });
    $('#swSound').addEventListener('change', function () {
      DB.profile.sound = this.checked; save(); if (this.checked) beep('ding');
    });
    $('#btnExport').addEventListener('click', openExport);
    $('#btnDisclaimer').addEventListener('click', openDisclaimer);
    $('#btnWipe').addEventListener('click', function () {
      askConfirm('清空全部航迹？', '所有记录、留言、星图进度与星尘都会消失，找不回来。口令和昵称会保留。', '全部清空', function () {
        DB.entries = []; DB.stardust = 0; DB.fortuneDate = ''; DB.fortuneIdx = -1;
        save(); renderAll(); toast('已清空全部记录。');
      });
    });
  }

  /* ============================================================
   * BACK / LIFECYCLE
   * ============================================================ */
  /* 原生桥异步完成后（如鸿蒙端弹相册确认框）用同一个应用内 toast 提示结果 */
  window.__deerToast = function (msg) { toast(msg); };
  window.__onBack = function () {
    var open = $('.ov.show');
    if (open) { open.classList.remove('show'); return 'handled'; }
    if (locked || !$('#scrOnboard').classList.contains('hidden')) return 'exit';
    if (tab !== 'home') { switchTab('home'); return 'handled'; }
    return 'exit';
  };
  document.addEventListener('visibilitychange', function () {
    if (document.hidden) { if (DB && DB.onboarded && !locked) pendingLock = true; }
    else if (pendingLock) { pendingLock = false; if (DB && DB.onboarded) lockNow(); }
  });

  /* ============================================================
   * DEMO SEED (for preview only: index.html#demo, #demo-stars, #demo-log, #demo-me, #demo-rec, #demo-report, #demo-pass, #demo-pin, #demo-sites, #demo-skins)
   * ============================================================ */
  function seedDemo() {
    var d = defaultDB();
    d.onboarded = true; d.profile.name = '阿哲'; d.profile.pass = hash('1234'); d.profile.shell = true;
    d.stardust = 320; d.owned = ['moss', 'aurora']; d.skin = 'moss';
    var now = Date.now(), H = 3600000, D = 86400000;
    var samples = [
      { ts: now - 12 * D - 3 * H, dur: 30, mood: 3, tags: ['熬夜'], note: '加班到十一点，本来只想放松，结果又刷到两点。下次先洗澡。', site: 'night.example', dest: '梦乡', gate: '被窝', seat: '2A' },
      { ts: now - 9 * D - 2 * H, dur: 15, mood: 4, tags: ['解压'], note: '开完那个会之后只想放松一下，有用。', site: 'video.example', dest: '云层之上', gate: '沙发', seat: '3C' },
      { ts: now - 6 * D - 1.2 * H, dur: 30, mood: 5, tags: ['睡前'], note: '早睡成功的前一晚，心情意外地好。', site: 'night.example', dest: '热水澡', gate: '床尾', seat: '1A' },
      { ts: now - 4 * D - 0.4 * H, dur: 45, mood: 2, tags: ['无聊', '熬夜'], note: '有点空虚。不是身体的问题，可能是想找人说说话。', site: 'story.example', dest: '月亮背面', gate: '窗边', seat: '4A' },
      { ts: now - 2 * D - 0.2 * H, dur: 15, mood: 4, tags: ['解压'], note: '', site: '', dest: '软沙发', gate: '地毯', seat: '2F' },
      { ts: now - 1 * D - 0.9 * H, dur: 30, mood: 4, tags: ['睡前'], note: '今天很稳，记一笔就去睡。', site: 'video.example', dest: '棉花云', gate: '被窝', seat: '5B' }
    ];
    samples.forEach(function (s, i) {
      d.entries.push({ id: 'demo' + i, ts: s.ts, dur: s.dur, mood: s.mood, tags: s.tags, note: s.note, site: s.site || '', dest: s.dest, gate: s.gate, seat: s.seat, hideTime: false, care: CARE[i % CARE.length] });
    });
    /* extra days so the star map isn't empty */
    for (var k = 0; k < 12; k++) {
      var ts2 = now - (14 + k * 2) * D;
      d.entries.unshift({ id: 'demox' + k, ts: ts2, dur: 30, mood: 4, tags: [], note: '', site: '', dest: DEST[k % DEST.length], gate: GATES[k % GATES.length], seat: SEATS[k % SEATS.length], hideTime: false, care: CARE[k % CARE.length] });
    }
    d.entries.sort(function (a, b) { return a.ts - b.ts; });
    DB = d; save();
  }

  /* ============================================================
   * INIT
   * ============================================================ */
  function init() {
    DB = load(); if (!DB) { DB = defaultDB(); save(); }
    buildCalcPad();
    buildPinPad($('#lockPad'), onLockPinKey);
    bindEvents();

    var h = (location.hash || '').replace('#', '');
    if (h.indexOf('demo') === 0) {
      seedDemo();
      if (h === 'demo-owner') { /* noop */ }
      unlock();
      var sub = h.split('-')[1] || '';
      if (sub === 'stars' || sub === 'log' || sub === 'me') switchTab(sub);
      else if (sub === 'skins') { setTimeout(openSkins, 60); }
      else if (sub === 'rec') { setTimeout(openRecord, 60); }
      else if (sub === 'report') { setTimeout(openReport, 60); }
      else if (sub === 'sites') { setTimeout(openSites, 60); }
      else if (sub === 'calc') { setTimeout(lockNow, 60); }
      else if (sub === 'pass') { setTimeout(function () { var i = DB.entries.length - 1; showResult(i, false, 15); }, 60); }
      else if (sub === 'onboard') { $('#main').classList.add('hidden'); showOnboard(); }
      else if (sub === 'pin') { $('#main').classList.add('hidden'); showOnboard(); setTimeout(function () { obShow(2); }, 20); }
      return;
    }
    if (!DB.onboarded) { showOnboard(); return; }
    lockNow();
  }

  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', init); else init();
})();
