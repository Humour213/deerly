(function () {
  'use strict';

  var $ = function (s, r) { return (r || document).querySelector(s); };
  var $$ = function (s, r) { return Array.prototype.slice.call((r || document).querySelectorAll(s)); };
  var pad = function (n) { return (n < 10 ? '0' : '') + n; };
  var IC = {
    star: '<svg class="ic fill" viewBox="0 0 24 24"><path d="M12 3.5l2.4 5.3 5.6.7-4.2 3.9 1.1 5.7L12 16.3 7.1 19.1 8.2 13.4 4 9.5l5.6-.7z"/></svg>',
    plane: '<svg class="ic fill" viewBox="0 0 24 24"><path d="M2.6 14.3l18.9-7.4-3.9 10.3-4.2-2.5-2.9 3.3-.7-4.3z"/></svg>',
    note: '<svg class="ic" viewBox="0 0 24 24"><rect x="5" y="3.5" width="14" height="17" rx="3"/><path d="M9 8.5h6M9 12.5h6M9 16.5h3.5"/></svg>',
    search: '<svg class="ic" viewBox="0 0 24 24"><circle cx="11" cy="11" r="6.5"/><path d="M16 16l4.5 4.5"/></svg>',
    cal: '<svg class="ic" viewBox="0 0 24 24"><rect x="4" y="5.5" width="16" height="14.5" rx="3"/><path d="M4 10h16M8.5 3.5v4M15.5 3.5v4"/></svg>',
    compass: '<svg class="ic" viewBox="0 0 24 24"><circle cx="12" cy="12" r="9"/><path d="M3 12h18M12 3c2.7 2.7 4 5.7 4 9s-1.3 6.3-4 9c-2.7-2.7-4-5.7-4-9s1.3-6.3 4-9z"/></svg>',
    check: '<svg class="ic" viewBox="0 0 24 24"><path d="M5.5 12.5l4.2 4.2 8.8-9.4"/></svg>',
    pic: '<svg class="ic" viewBox="0 0 24 24"><rect x="3.5" y="5" width="17" height="14" rx="3"/><circle cx="8.5" cy="10" r="1.6"/><path d="M4 17l4.8-4.2 3.7 3.1 3-2.4L20 17"/></svg>'
  };
  var pick = function (arr) { return arr[Math.floor(Math.random() * arr.length)]; };
  var hasBridge = function () { return !!(window.DeerBridge && typeof window.DeerBridge.saveImage === 'function'); };

  var LS = 'deerly_v1';
  var DB = null;

  function defaultDB() {
    return {
      v: 1, onboarded: false,
      profile: { name: '机长', pass: '', shell: true, sound: true, age: 0 },
      entries: [], stardust: 0, skin: 'moss', owned: ['moss'],
      fortuneDate: '', fortuneIdx: -1
    };
  }
  function load() {
    try {
      var raw = localStorage.getItem(LS); if (!raw) return null;
      var d = JSON.parse(raw); if (!d || d.v !== 1) return null;
      if (!d.profile) d.profile = { name: '机长', pass: '', shell: true, sound: true, age: 0 };
      if (typeof d.profile.age !== 'number') d.profile.age = 0;
      return d;
    } catch (e) { return null; }
  }
  function save() {
    try { localStorage.setItem(LS, JSON.stringify(DB)); } catch (e) { toast('本机存储空间不足，图片可能没有保存'); }
  }
  function hash(s) {
    var h = 5381; s = String(s);
    for (var i = 0; i < s.length; i++) h = ((h * 33) ^ s.charCodeAt(i)) >>> 0;
    return h.toString(36);
  }

  var toastTimer = null;
  function toast(msg) {
    var t = $('#toast'); if (!t) return;
    t.textContent = msg; t.classList.add('show');
    clearTimeout(toastTimer); toastTimer = setTimeout(function () { t.classList.remove('show'); }, 2200);
  }
  function vibrate(ms) {
    try {
      if (window.DeerBridge && window.DeerBridge.vibrate) {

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

  var MOODS = { 1: '有点空', 2: '平静', 3: '回神', 4: '松弛', 5: '尽兴' };
  var DEST = ['梦乡', '被窝', '云层之上', '贤者时间', '明天再说', '手机充电中', '月亮背面', '无网区', '热水澡', '凌晨电台', '棉花云', '软沙发', '慢车道', '甜筒星', '空教室', '海平面', '蓝屏前', '凌晨三点', '自然醒', '下个周末'];
  var GATES = ['被窝', '床尾', '沙发', '窗边', '阳台', '书桌', '浴室门口', '地毯'];
  var SEATS = ['1A', '2A', '2F', '3C', '4A', '5B', '6D', '7F'];
  var SKINS = [
    { id: 'moss', name: '苔藓号', desc: '初始涂装', price: 0 },
    { id: 'aurora', name: '极光号', desc: '星尘兑换', price: 180 },
    { id: 'tangyuan', name: '汤圆号', desc: '冬季限定', price: 220 },
    { id: 'neon', name: '霓虹号', desc: '星尘兑换', price: 260 }
  ];
  var DISCLAIMER = '「鹿了吗」是一款私密记录与娱乐向收集应用，适合 18 岁及以上成年人使用。\n\n1. 应用内所有内容仅供自我记录与娱乐，不构成任何医疗、心理或健康建议，也不可作为任何医疗或健康评估的凭证。\n\n2. 我们不提供诊断、治疗、疗效或改善承诺；如果你对自己的身体或情绪有真实困扰，请咨询专业医生或心理咨询师。\n\n3. 所有数据只保存在你的设备本地（localStorage），不联网、不上传、无账号体系。卸载应用或清除数据后，航迹将永久消失。\n\n4. 口令仅用于防止他人误看，属于本机便利性保护，不提供额外的加密安全保证。\n\n5. 登机牌为娱乐性原创设计，与任何真实航空公司无关。';

  var WD = ['周日', '周一', '周二', '周三', '周四', '周五', '周六'];
  function dayKey(ts) { var d = new Date(ts); return d.getFullYear() + '-' + pad(d.getMonth() + 1) + '-' + pad(d.getDate()); }
  function todayKey() { return dayKey(Date.now()); }
  function fmtWhen(ts) { var d = new Date(ts); return (d.getMonth() + 1) + '.' + pad(d.getDate()); }
  function fmtHM(ts) { var d = new Date(ts); return pad(d.getHours()) + ':' + pad(d.getMinutes()); }
  function fmtDur(v) { if (!v) return ''; return v >= 60 ? '1 小时+' : v + ' 分钟'; }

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
  function flightNum(idx) { return 127 + idx + 1; }
  function monthCount() { var d = new Date(), m = d.getMonth(), y = d.getFullYear(); return DB.entries.filter(function (e) { var t = new Date(e.ts); return t.getMonth() === m && t.getFullYear() === y; }).length; }

  var locked = true;
  var pendingLock = false;
  var tab = 'home';
  var calOffset = 0;
  var rec = { dur: 30, mood: 4, tags: [], note: '', img: '' };
  var ob = { first: '', second: '', step: 1, buf: '', name: '' };
  var pinBuf = '';
  var calc = { expr: '', fails: 0, justEq: false };
  var passCtx = null;
  var passImg = { src: '', el: null };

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
    $('#txKicker').textContent = opts.kicker || 'INFO';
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
      kicker: 'CONFIRM', title: title, html: msg ? '<p class="tx-p">' + msg + '</p>' : '',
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
      html: (sub ? '<p style="margin:4px 0 12px;font-size:12px;color:var(--muted)">' + sub + '</p>' : '<div style="height:10px"></div>') +
        '<input id="txInput" class="input" maxlength="' + (opts.max || 8) + '" inputmode="' + (opts.mode || 'text') + '" value="' + String(value || '').replace(/"/g, '&quot;') + '" autocomplete="off">',
      actions: [
        { label: '取消', cls: 'btn-ghost', fn: null },
        { label: '保存', cls: 'btn-amber', fn: function () { var v = ($('#txInput') || {}).value || ''; onOk(v.trim()); } }
      ]
    });
    setTimeout(function () { var i = $('#txInput'); if (i) { i.focus(); try { i.setSelectionRange(i.value.length, i.value.length); } catch (e) {} } }, 120);
  }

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
    e = e.replace(/[÷×−+.]+$/, '');
    if (!e || e === '−') { calcReset(); renderCalc(); return; }
    if (/^\d{4}$/.test(e) && DB.profile.pass) {
      if (hash(e) === DB.profile.pass) {
        calcReset(); calc.fails = 0; renderCalc(); unlock(); beep('star'); return;
      }
      calc.fails++;
      if (calc.fails >= 5) { calc.fails = 0; toast('口令不对'); }
    }
    if (!/^[0-9+−×÷.%\s]+$/.test(e)) { calcError(); return; }
    var v = calcCompute(e);
    if (!isFinite(v)) { calcError(); return; }
    v = Math.round(v * 1e8) / 1e8;
    calc.expr = String(v === 0 ? 0 : v);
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
      if (ops.indexOf(k) < 0) calc.expr = '';
    }
    var last = calc.expr.slice(-1);
    if (ops.indexOf(k) >= 0) {
      if (!calc.expr) { if (k === '−') { calc.expr = '−'; vibrate(10); } else vibrate(6); renderCalc(); return; }
      if (ops.indexOf(last) >= 0) { calc.expr = calc.expr.slice(0, -1) + k; vibrate(10); renderCalc(); return; }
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
    if (last === '%') { vibrate(6); return; }
    if (tail === '0') calc.expr = calc.expr.slice(0, -1) + k;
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
        toast('口令不对');
      }
    }
  }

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
      $('#ob2Sub').textContent = '';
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
        setTimeout(function () { paintDots($('#obDots'), 0); $('#ob2Title').textContent = '再输一次'; $('#ob2Sub').textContent = ''; }, 180);
      } else if (ob.buf === ob.first) {
        DB.profile.pass = hash(ob.first);
        setTimeout(function () { obShow(3); }, 180);
      } else {
        var d = $('#obDots'); d.classList.add('shake'); vibrate(70);
        setTimeout(function () { d.classList.remove('shake'); ob.first = ''; ob.buf = ''; paintDots(d, 0); $('#ob2Title').textContent = '设一个 4 位口令'; $('#ob2Sub').textContent = ''; toast('两次不一样'); }, 380);
      }
    }
  }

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
    if (name === 'stars') renderStars();
    if (name === 'me') renderMe();
    if (name === 'home') renderHome();
  }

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
    var hss = $('#homeSkinSub'); if (hss) hss.textContent = skinObj.name;
    $('#homeReportSub').textContent = String(w.total);
    var st = siteStats();
    $('#homeSiteSub').textContent = st.length ? String(st.length) : '';
    document.body.setAttribute('data-skin', DB.skin || 'moss');
  }

    function streakDays() {
    var set = {};
    DB.entries.forEach(function (e) { set[dayKey(e.ts)] = 1; });
    var d = new Date();
    if (!set[dayKey(d.getTime())]) d.setDate(d.getDate() - 1);
    var n = 0;
    while (set[dayKey(d.getTime())] && n < 999) { n++; d.setDate(d.getDate() - 1); }
    return n;
  }
  function achievements() {
    var byDay = {}, early = 0, late = 0, notes = 0, sites = 0, photos = 0, longFlights = 0, bestDay = 0, weekBest = 0;
    var start = new Date(); start.setHours(0, 0, 0, 0); start.setDate(start.getDate() - 6);
    DB.entries.forEach(function (e) {
      var k = dayKey(e.ts); byDay[k] = (byDay[k] || 0) + 1;
      var h = new Date(e.ts).getHours();
      if (h >= 5 && h < 9) early++;
      if (h >= 0 && h < 5) late++;
      if (e.note) notes++;
      if (e.site) sites++;
      if (e.img) photos++;
      if (e.dur >= 60) longFlights++;
      if (e.ts >= start.getTime()) weekBest++;
    });
    Object.keys(byDay).forEach(function (k) { if (byDay[k] > bestDay) bestDay = byDay[k]; });
    var vals = [DB.entries.length, DB.entries.length, DB.entries.length, DB.entries.length, streakDays(), streakDays(), early, late, notes, sites, photos, bestDay, longFlights, weekBest, starsLit(), starsLit()];
    var targets = [1, 10, 50, 100, 3, 7, 5, 5, 10, 10, 5, 3, 10, 10, 22, 88];
    var names = ['初次起飞', '十次航迹', '五十次航迹', '百次航迹', '连续三天', '连续一周', '早起飞行员', '夜航者', '十篇留言', '十个网址', '五张照片', '单日三飞', '慢飞者', '一周十飞', '星图初成', '满天星'];
    var icons = ['plane', 'plane', 'plane', 'plane', 'flame', 'flame', 'sun', 'moon', 'note', 'compass', 'pic', 'calendar', 'clock', 'calendar', 'star', 'star'];
    return names.map(function (name, i) { return { id: 'a' + i, name: name, target: targets[i], value: Math.min(vals[i], targets[i]), icon: icons[i], done: vals[i] >= targets[i] }; });
  }
  function achievementIcon(name) {
    if (name === 'flame') return '<svg class="ic fill" viewBox="0 0 24 24"><path d="M12 3c2 4-1 5 1 8 1-2 3-3 3-5 4 4 4 8 2 11a7 7 0 0 1-12-1c-2-4 1-7 3-9 0 3 1 4 2 4-1-3 0-5 1-8z"/></svg>';
    if (name === 'sun') return '<svg class="ic" viewBox="0 0 24 24"><circle cx="12" cy="12" r="4"/><path d="M12 2v2M12 20v2M2 12h2M20 12h2M5 5l1.5 1.5M17.5 17.5L19 19M5 19l1.5-1.5M17.5 6.5L19 5"/></svg>';
    if (name === 'moon') return '<svg class="ic" viewBox="0 0 24 24"><path d="M20 14A8 8 0 0 1 10 4a8 8 0 1 0 10 10z"/></svg>';
    if (name === 'compass') return IC.compass;
    if (name === 'pic') return IC.pic;
    if (name === 'calendar') return IC.cal;
    if (name === 'clock') return '<svg class="ic" viewBox="0 0 24 24"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3.5 2"/></svg>';
    if (name === 'star') return IC.star;
    if (name === 'note') return IC.note;
    return IC.plane;
  }
  function openAchievements() {
    var list = achievements(), done = list.filter(function (a) { return a.done; }).length;
    $('#achKickerCount').textContent = done + ' / ' + list.length;
    $('#achievementList').innerHTML = list.map(function (a) {
      var pct = Math.round(a.value / a.target * 100);
      return '<div class="achievement' + (a.done ? ' done' : '') + '"><span class="ach-icon">' + achievementIcon(a.icon) + '</span><b>' + a.name + '</b><span class="ach-num">' + a.value + ' / ' + a.target + '</span><i><em style="width:' + pct + '%"></em></i></div>';
    }).join('');
    openOv('ovAchievements');
  }
  function beatPercent(dur) {
    var n = DB.entries.length, st = streakDays();
    var p1 = 1 - Math.exp(-(dur || 0) / 22), p2 = 1 - Math.exp(-n / 14), p3 = 1 - Math.exp(-st / 5);
    var v = Math.round((0.35 * p1 + 0.35 * p2 + 0.30 * p3) * 100);
    return Math.max(1, Math.min(99, v));
  }
  function beatText(dur) {
    var p = beatPercent(dur), age = DB.profile.age || 0;
    return age > 0 ? ('打败了 ' + p + '% 的 ' + age + ' 岁同龄人') : ('打败了 ' + p + '% 的人');
  }
  function compressImage(file) {
    return new Promise(function (resolve, reject) {
      var fr = new FileReader();
      fr.onload = function () {
        var img = new Image();
        img.onload = function () {
          var max = 480, iw = img.naturalWidth || img.width, ih = img.naturalHeight || img.height;
          var s = Math.min(1, max / Math.max(iw, ih));
          var w = Math.max(1, Math.round(iw * s)), h = Math.max(1, Math.round(ih * s));
          var cv = document.createElement('canvas'); cv.width = w; cv.height = h;
          var cx = cv.getContext('2d'); cx.fillStyle = '#000'; cx.fillRect(0, 0, w, h);
          cx.drawImage(img, 0, 0, w, h);
          var out = cv.toDataURL('image/jpeg', 0.72);
          if (out.length > 110000) out = cv.toDataURL('image/jpeg', 0.55);
          resolve(out);
        };
        img.onerror = reject;
        img.src = fr.result;
      };
      fr.onerror = reject;
      fr.readAsDataURL(file);
    });
  }
  function renderImgPick() {
    var box = $('#imgPick'); if (!box) return;
    if (rec.img) {
      box.innerHTML = '<span class="img-thumb"><img src="' + rec.img + '" alt=""><button class="img-del" id="btnImgDel" type="button" aria-label="移除图片">×</button></span>';
    } else {
      box.innerHTML = '<button class="img-add" id="btnImgAdd" type="button">' + IC.pic + '</button>';
    }
  }
  function openRecord() {
    rec = { dur: 30, mood: 4, tags: [], note: '', img: '' };
    var now = new Date();
    $('#recNo').textContent = 'NO.' + flightNum(DB.entries.length);
    $('#recTime').textContent = (now.getMonth() + 1) + '.' + pad(now.getDate()) + ' ' + WD[now.getDay()] + ' · ' + pad(now.getHours()) + ':' + pad(now.getMinutes());
    $$('#recDur .chip').forEach(function (c) { c.classList.toggle('on', +c.getAttribute('data-dur') === 30); });
    $$('#recMood i').forEach(function (d) { d.classList.toggle('on', +d.getAttribute('data-m') === 4); });
    $('#recMoodName').textContent = MOODS[4];
    $('#recNote').value = '';
    $('#recSite').value = '';
    renderQuickSites();
    var fi = $('#recImgFile'); if (fi) fi.value = '';
    renderImgPick();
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
      site: normSite($('#recSite').value), img: rec.img || '',
      dest: pick(DEST), gate: pick(GATES), seat: pick(SEATS), hideTime: false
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

  function rr(ctx, x, y, w, h, r) {
    ctx.beginPath();
    ctx.moveTo(x + r, y);
    ctx.arcTo(x + w, y, x + w, y + h, r);
    ctx.arcTo(x + w, y + h, x, y + h, r);
    ctx.arcTo(x, y + h, x, y, r);
    ctx.arcTo(x, y, x + w, y, r);
    ctx.closePath();
  }
  function drawCover(ctx, img, x, y, w, h, r) {
    ctx.save(); rr(ctx, x, y, w, h, r); ctx.clip();
    var iw = img.naturalWidth || img.width || 1, ih = img.naturalHeight || img.height || 1;
    var s = Math.max(w / iw, h / ih), dw = iw * s, dh = ih * s;
    ctx.drawImage(img, x + (w - dw) / 2, y + (h - dh) / 2, dw, dh);
    ctx.restore();
  }
  function drawPass(entry, num) {
    var cv = $('#passCanvas'), ctx = cv.getContext('2d');
    var W = 720, H = entry.img ? 650 : 440;
    var ink = '#1A2A21', muted = '#6C7B6A', accent = '#B5522A', paper = '#F7F1E1';
    if (cv.width !== W) cv.width = W;
    if (cv.height !== H) cv.height = H;
    ctx.clearRect(0, 0, W, H);

    rr(ctx, 18, 16, 684, H - 34, 24); ctx.fillStyle = paper; ctx.fill();
    ctx.save(); rr(ctx, 18, 16, 684, H - 34, 24); ctx.clip();
    var pg = ctx.createLinearGradient(0, 16, 0, H - 16);
    pg.addColorStop(0, 'rgba(255,255,255,.6)'); pg.addColorStop(.45, 'rgba(255,255,255,0)');
    ctx.fillStyle = pg; ctx.fillRect(18, 16, 684, H - 34);
    ctx.restore();
    rr(ctx, 32, 30, 656, H - 66, 16); ctx.strokeStyle = 'rgba(26,42,33,.16)'; ctx.lineWidth = 1.5; ctx.stroke();

    ctx.save(); ctx.globalCompositeOperation = 'destination-out'; ctx.fillStyle = '#000';
    ctx.beginPath(); ctx.arc(18, 218, 15, 0, Math.PI * 2); ctx.fill();
    ctx.beginPath(); ctx.arc(702, 218, 15, 0, Math.PI * 2); ctx.fill();
    ctx.restore();

    ctx.strokeStyle = 'rgba(26,42,33,.4)'; ctx.lineWidth = 2; ctx.setLineDash([8, 8]);
    ctx.beginPath(); ctx.moveTo(50, 218); ctx.lineTo(670, 218); ctx.stroke(); ctx.setLineDash([]);

    ctx.textBaseline = 'alphabetic';
    ctx.fillStyle = ink; ctx.font = '800 25px sans-serif'; ctx.textAlign = 'left';
    ctx.fillText('DEERLY AIR', 52, 72);
    ctx.font = '600 15px sans-serif'; var pill = 'ECONOMY · 经济舱';
    var pw = ctx.measureText(pill).width + 30;
    rr(ctx, 668 - pw, 50, pw, 30, 15); ctx.strokeStyle = 'rgba(26,42,33,.5)'; ctx.lineWidth = 1.5; ctx.stroke();
    ctx.fillStyle = muted; ctx.textAlign = 'center'; ctx.fillText(pill, 668 - pw / 2, 71);

    ctx.font = '600 13px sans-serif'; ctx.fillStyle = muted;
    ctx.textAlign = 'left'; ctx.fillText('FROM · 起点', 52, 126);
    ctx.textAlign = 'right'; ctx.fillText('TO · 目的地', 668, 126);
    ctx.fillStyle = ink; ctx.font = '900 58px sans-serif'; ctx.textAlign = 'left'; ctx.fillText('此刻', 50, 190);
    ctx.fillStyle = accent; ctx.textAlign = 'right'; ctx.fillText(entry.dest, 668, 190);
    ctx.font = '700 40px sans-serif'; ctx.textAlign = 'center'; ctx.fillStyle = accent; ctx.fillText('→', 356, 178);

    function meta(x, y, label, value, mono) {
      ctx.textAlign = 'left'; ctx.fillStyle = muted; ctx.font = '600 12px sans-serif'; ctx.fillText(label, x, y);
      ctx.fillStyle = ink; ctx.font = (mono ? '800 25px monospace' : '800 25px sans-serif'); ctx.fillText(value, x, y + 32);
    }
    var fn = 'DEER-' + num;
    meta(52, 252, '航班 FLIGHT', fn, true);
    meta(392, 252, '登机 BOARDING', entry.hideTime ? '--:--' : fmtHM(entry.ts), true);
    meta(52, 306, '登机口 GATE', entry.gate, false);
    meta(392, 306, '座位 SEAT', entry.seat, true);

    if (entry.img) {
      if (passImg.src !== entry.img) {
        passImg.src = entry.img; passImg.el = new Image();
        passImg.el.onload = function () { if (passCtx && DB.entries[passCtx.idx] && DB.entries[passCtx.idx].img === passImg.src) drawPass(DB.entries[passCtx.idx], passCtx.num); };
        passImg.el.src = entry.img;
      } else if (passImg.el && passImg.el.complete && passImg.el.naturalWidth) {
        drawCover(ctx, passImg.el, 52, 350, 616, 170, 16);
      }
    }

    var barY = entry.img ? 536 : 352;
    var seed = 0, str = entry.id + entry.dest + num;
    for (var i = 0; i < str.length; i++) seed = (seed * 31 + str.charCodeAt(i)) >>> 0;
    var bx = 52;
    ctx.fillStyle = ink;
    while (bx < 352) {
      seed = (seed * 1103515245 + 12345) >>> 0;
      var wbar = 2 + (seed % 4);
      if ((seed >>> 8) % 3 !== 0) ctx.fillRect(bx, barY, wbar, 42);
      bx += wbar + 2 + ((seed >>> 12) % 3);
    }
    ctx.textAlign = 'right'; ctx.fillStyle = muted; ctx.font = '600 12px sans-serif'; ctx.fillText('登机牌 NO.', 668, barY + 16);
    ctx.fillStyle = ink; ctx.font = '800 28px monospace'; ctx.fillText(String(num), 668, barY + 44);

  }

  function showResult(idx, lit, dust, review) {
    var entry = DB.entries[idx], num = flightNum(idx);
    passCtx = { idx: idx, num: num };
    if (review) {
      $('#resTitle').textContent = '登机牌';
      $('#resStar').textContent = 'DEER-' + num + ' · ' + fmtWhen(entry.ts) + ' ' + WD[new Date(entry.ts).getDay()];
      $('#resDust').textContent = '';
    } else {
      $('#resTitle').textContent = '登机牌已生成';
      $('#resStar').innerHTML = IC.star + '<b>' + starsLit() + '</b>';
      $('#resDust').textContent = '✦ +' + dust;
      beep(lit ? 'star' : 'ding');
      vibrate(lit ? [18, 40, 24] : 18);
    }
    $('#btnToggleTime').textContent = entry.hideTime ? '显示时间' : '隐藏时间';
    $('#resBeat').textContent = beatText(entry.dur || 0);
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
    } catch (e) { toast('保存失败'); }
  }

  function renderLog() {
    renderCalendar();
    var kw = ($('#logSearch').value || '').trim().toLowerCase();
    $('#logCount').textContent = String(DB.entries.length);
    var list = DB.entries.slice().reverse().filter(function (e) {
      if (!kw) return true;
      var hay = (e.note + ' ' + (e.tags || []).join(' ') + ' ' + e.dest + ' ' + (e.site || '') + ' ' + MOODS[e.mood]).toLowerCase();
      return hay.indexOf(kw) >= 0;
    });
    var box = $('#logList');
    if (!DB.entries.length) {
      box.innerHTML = '<div class="empty-state">' + IC.note + '</div>';
      return;
    }
    if (!list.length) {
      box.innerHTML = '<div class="empty-state">' + IC.search + '</div>';
      return;
    }
    box.innerHTML = list.map(function (e) { return logItemHtml(e, true); }).join('');
  }
  function logItemHtml(e, withDel) {
    var d = new Date(e.ts);
    var artIdx = 0, dk = String(e.dest || '鹿'); for (var ci = 0; ci < dk.length; ci++) artIdx = (artIdx * 31 + dk.charCodeAt(ci)) % 4;
    var tags = (e.tags || []).map(function (t) { return '<span>#' + t + '</span>'; }).join('');
    return '<div class="log-item" data-id="' + e.id + '">' +
      (e.img ? '<img class="log-art log-img" src="' + e.img + '" alt="">' : '<span class="log-art la-' + artIdx + '">' + escapeHtml(dk.slice(0, 1)) + '</span>') +
      '<div class="log-main">' +
      '<span class="log-meta">' + (d.getMonth() + 1) + '.' + pad(d.getDate()) + ' ' + WD[d.getDay()] + ' ' + fmtHM(e.ts) + ' · ' + MOODS[e.mood] + (e.dur ? ' · ' + fmtDur(e.dur) : '') + '</span>' +
      (e.note ? '<p class="log-note">' + escapeHtml(e.note) + '</p>' : '') +
      '<div class="log-tags"><span class="dest">→ ' + escapeHtml(e.dest) + '</span>' + (e.site ? '<span class="site">' + escapeHtml(e.site) + '</span>' : '') + tags + '</div>' +
      '</div>' +
      (withDel ? '<button class="log-del" data-del="' + e.id + '" aria-label="删除">×</button>' : '') +
      '</div>';
  }
  function escapeHtml(s) { return String(s).replace(/[&<>"']/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]; }); }

  function buildStarSvg(lit) {
    var now = new Date(), m = now.getMonth() + 1;
    var cur = (m === 12 || m <= 2) ? 'winter' : (m <= 5 ? 'spring' : (m <= 8 ? 'summer' : 'autumn'));
    var seasons = [
      { k: 'winter', name: '冬', cx: 80, cy: 54 },
      { k: 'spring', name: '春', cx: 240, cy: 50 },
      { k: 'summer', name: '夏', cx: 78, cy: 138 },
      { k: 'autumn', name: '秋', cx: 242, cy: 138 }
    ];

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

    for (var b = 0; b < 26; b++) {
      svg += '<circle cx="' + (rnd() * 320).toFixed(1) + '" cy="' + (rnd() * 190).toFixed(1) + '" r="' + (0.5 + rnd() * 0.5).toFixed(2) + '" fill="#FFFFFF" opacity="' + (0.10 + rnd() * 0.16).toFixed(2) + '"/>';
    }

    clusters.forEach(function (c) {
      svg += '<polyline points="' + c.pts.map(function (p) { return p.x.toFixed(1) + ',' + p.y.toFixed(1); }).join(' ') + '" fill="none" stroke="rgba(255,255,255,.10)" stroke-width="0.8"/>';
      svg += '<line x1="' + c.pts[2].x.toFixed(1) + '" y1="' + c.pts[2].y.toFixed(1) + '" x2="' + c.pts[8].x.toFixed(1) + '" y2="' + c.pts[8].y.toFixed(1) + '" stroke="rgba(255,255,255,.06)" stroke-width="0.8"/>';
    });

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

    clusters.forEach(function (c) {
      svg += '<text x="' + c.s.cx + '" y="' + (c.s.cy + 42) + '" text-anchor="middle" font-size="10" fill="rgba(255,255,255,.34)" font-family="sans-serif">' + c.s.name + '</text>';
    });
    svg += '</svg>';
    return { svg: svg, clusters: clusters, order: order };
  }
  function renderStars() {
    var lit = starsLit();
    var built = buildStarSvg(lit);
    document.body.setAttribute('data-skin', DB.skin || 'moss');
    $('#starTitle').textContent = '星图';
    $('#starDustPill').textContent = '✦ ' + DB.stardust;
    $('#starNum').textContent = lit;
    $('#starMonth').innerHTML = IC.cal + '<b>' + monthCount() + '</b>';
    $('#starMap').innerHTML = built.svg;

    var html = '';
    built.clusters.forEach(function (c) {
      var cnt = seasonLit(built, c.s.k, lit);
      html += '<div class="season' + (cnt >= 22 ? ' done' : '') + '" data-k="' + c.s.k + '"><b>' + c.s.name + '季</b><span>' + cnt + ' / 22</span></div>';
    });
    $('#seasonRow').innerHTML = html;
  }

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
    var lead = (new Date(y, m, 1).getDay() + 6) % 7;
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
    $('#calInfo').innerHTML = total > 0 ? (IC.plane + '<b>' + total + '</b>' + IC.cal + '<b>' + litDays + '</b>') : '';
  }
  function onCalDayClick(k) {
    var list = DB.entries.filter(function (e) { return dayKey(e.ts) === k; });
    var p = k.split('-'), dt = new Date(+p[0], +p[1] - 1, +p[2]);
    $('#dayKicker').textContent = list.length ? ('DAY LOG · ' + list.length + ' 次') : 'DAY LOG';
    $('#dayTitle').textContent = (+p[1]) + ' 月 ' + (+p[2]) + ' 日 · ' + WD[dt.getDay()];
    $('#dayList').innerHTML = list.length
      ? list.map(function (e) { return logItemHtml(e, false); }).join('')
      : '<div class="empty-state">' + IC.note + '</div>';
    openOv('ovDay');
  }
  function renderSkins() {
    var sk = '';
    SKINS.forEach(function (s) {
      var owned = DB.owned.indexOf(s.id) >= 0;
      var cur = DB.skin === s.id;
      sk += '<button class="skin' + (cur ? ' cur' : '') + '" data-skin-id="' + s.id + '">' +
        '<div class="art"></div>' +
        (cur ? '<span class="cur-tag">' + IC.check + '</span>' : (owned ? '' : '<span class="lock">✦ ' + s.price + '</span>')) +
        '<b>' + s.name + '</b></button>';
    });
    $('#skins').innerHTML = sk;
    var d = $('#skinDust'); if (d) d.textContent = '✦ ' + DB.stardust;
  }
  function openSkins() {
    renderSkins();
    openOv('ovSkins');
  }
  function seasonLit(built, k, lit) {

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
      askConfirm('换上 ' + s.name + '？', '', '兑换并换上', function () {
        DB.stardust -= s.price; DB.owned.push(id); DB.skin = id; save(); renderSkins(); renderHome(); beep('star'); toast('已换上 ' + s.name);
      });
    } else {
      toast('星尘不足，还差 ' + (s.price - DB.stardust) + ' ✦');
    }
  }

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
    $('#repNote').textContent = w.total > 0 ? ('+' + w.dust) : '0';
    openOv('ovReport');
  }

  function openSites() {
    var st = siteStats();
    var html;
    if (!st.length) {
      html = '<div class="empty-state">' + IC.compass + '</div>';
    } else {
      html = '<div class="site-list">' + st.map(function (x, i) {
        return '<div class="site-row"><span class="site-rank">' + (i + 1) + '</span><div class="site-main"><b>' + escapeHtml(x.site) + '</b><span>' + x.count + ' 次 · 最近 ' + fmtWhen(x.last) + ' ' + fmtHM(x.last) + '</span></div></div>';
      }).join('') + '</div>';
    }
    openText({ kicker: 'SITES', title: '起飞网址', html: html, actions: [{ label: '知道了', cls: 'btn-amber', fn: null }] });
  }
  function openExport() {
    var json = JSON.stringify(DB, null, 2);
    openText({
      kicker: 'EXPORT', title: '导出数据',
      html: '<textarea class="textarea" id="exportBox" readonly>___EXP___</textarea>'.replace('___EXP___', function () { return escapeHtml(json); }),
      actions: [
        { label: '关闭', cls: 'btn-ghost', fn: null },
        { label: '复制全部', cls: 'btn-amber', fn: function () {
            var box = $('#exportBox'); if (!box) return;
            box.focus(); box.select();
            var ok = false; try { ok = document.execCommand('copy'); } catch (e) {}
            if (!ok) { try { navigator.clipboard.writeText(json); ok = true; } catch (e2) {} }
            toast(ok ? '已复制' : '复制失败，请长按全选复制');
          } }
      ]
    });
  }
  function openDisclaimer() {
    openText({ kicker: '18+ · NOT MEDICAL', title: '免责声明', html: '<div>' + escapeHtml(DISCLAIMER).replace(/\n/g, '<br>') + '</div>', actions: [{ label: '我知道了', cls: 'btn-amber', fn: null }] });
  }
  function renderMe() {
    var p = DB.profile, ch = (p.name || '机').slice(0, 1);
    var a2 = $('#meAva2'); if (a2) a2.textContent = ch;
    var n2 = $('#meName2'); if (n2) n2.textContent = p.name || '机长';
    var a1 = $('#meAva'); if (a1) a1.textContent = ch;
    $('#meNameText').textContent = p.name || '机长';
    var at = $('#meAgeText'); if (at) at.textContent = p.age ? (p.age + ' 岁') : '未填';
    $('#swShell').checked = !!p.shell;
    $('#swSound').checked = !!p.sound;
    var list = achievements();
    $('#achCount').textContent = list.filter(function (a) { return a.done; }).length + ' / ' + list.length;
  }

  function changePass() {
    askInput('输入当前口令', '', '', { kicker: 'PASSCODE', max: 4, mode: 'numeric' }, function (oldv) {
      if (hash(oldv) !== DB.profile.pass) { toast('当前口令不对'); return; }
      askInput('设一个新口令', '', '', { kicker: 'PASSCODE', max: 4, mode: 'numeric' }, function (n1) {
        if (!/^\d{4}$/.test(n1)) { toast('口令须为 4 位数字'); return; }
        askInput('再输一次', '', '', { kicker: 'PASSCODE', max: 4, mode: 'numeric' }, function (n2) {
          if (n2 !== n1) { toast('两次不一致'); return; }
          DB.profile.pass = hash(n1); save(); toast('口令已修改');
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

  function bindEvents() {

    $('#btnAgeOk').addEventListener('click', function () { vibrate(14); obShow(2); });
    $('#btnFinishOb').addEventListener('click', function () {
      var nm = ($('#obName').value || '').trim().slice(0, 8) || '机长';
      DB.profile.name = nm; DB.onboarded = true; save();
      ob.first = ''; ob.second = ''; ob.buf = ''; ob.name = '';
      beep('star');
      unlock();
    });

    $('#calcPad').addEventListener('click', function (e) {
      var b = e.target.closest('button'); if (!b) return;
      calcPress(b.getAttribute('data-k'));
    });

    $('#tabbar').addEventListener('click', function (e) {
      var b = e.target.closest('.tab'); if (!b) return;
      vibrate(10); switchTab(b.getAttribute('data-tab'));
    });

    $('#btnLaunch').addEventListener('click', openRecord);
    $('#btnReport').addEventListener('click', openReport);
    $('#btnSites').addEventListener('click', openSites);
    $('#btnSkins').addEventListener('click', function () { vibrate(10); openSkins(); });
    $('#btnPass').addEventListener('click', function () {
      vibrate(10);
      if (!DB.entries.length) { openOv('ovRecord'); return; }
      showResult(DB.entries.length - 1, false, 0, true);
    });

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

    $('#logSearch').addEventListener('input', renderLog);
    $('#dayList').addEventListener('click', function (e) {
      var item = e.target.closest('.log-item'); if (!item) return;
      var lid = item.getAttribute('data-id');
      for (var i = 0; i < DB.entries.length; i++) {
        if (DB.entries[i].id === lid) { closeOv('ovDay'); vibrate(10); showResult(i, false, 0, true); break; }
      }
    });
    $('#logList').addEventListener('click', function (e) {
      var b = e.target.closest('.log-del');
      if (b) {
        var id = b.getAttribute('data-del');
        askConfirm('删除这条记录？', '', '删除', function () {
          DB.entries = DB.entries.filter(function (x) { return x.id !== id; });
          save(); renderAll(); toast('已删除');
        });
        return;
      }

      var item = e.target.closest('.log-item'); if (!item) return;
      var lid = item.getAttribute('data-id');
      for (var i = 0; i < DB.entries.length; i++) {
        if (DB.entries[i].id === lid) { vibrate(10); showResult(i, false, 0, true); break; }
      }
    });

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
    $('#rowName').addEventListener('click', function () {
      askInput('怎么称呼你？', '', DB.profile.name, { kicker: 'CALLSIGN', max: 8 }, function (v) {
        DB.profile.name = v || '机长'; save(); renderMe(); renderHome(); toast('已更新昵称');
      });
    });
    $('#rowAge').addEventListener('click', function () {
      askInput('年龄', '', DB.profile.age ? String(DB.profile.age) : '', { kicker: 'AGE', max: 3, mode: 'numeric' }, function (v) {
        if (!v) { DB.profile.age = 0; save(); renderMe(); toast('已清除年龄'); return; }
        var n = parseInt(v, 10);
        if (!(n >= 18 && n <= 99)) { toast('请输入 18–99 的年龄'); return; }
        DB.profile.age = n; save(); renderMe(); toast('已更新年龄');
      });
    });
    $('#rowPass').addEventListener('click', changePass);
    $('#imgPick').addEventListener('click', function (e) {
      if (e.target.closest('#btnImgAdd')) { var f = $('#recImgFile'); if (f) f.click(); return; }
      if (e.target.closest('#btnImgDel')) { rec.img = ''; var fi = $('#recImgFile'); if (fi) fi.value = ''; renderImgPick(); vibrate(8); }
    });
    $('#recImgFile').addEventListener('change', function () {
      var f = this.files && this.files[0]; if (!f) return;
      compressImage(f).then(function (url) { rec.img = url; renderImgPick(); vibrate(10); }).catch(function () { toast('图片读取失败'); });
    });
    $('#swShell').addEventListener('change', function () {
      DB.profile.shell = this.checked; save();
    });
    $('#swSound').addEventListener('change', function () {
      DB.profile.sound = this.checked; save(); if (this.checked) beep('ding');
    });
    $('#btnAchievements').addEventListener('click', openAchievements);
    $('#btnExport').addEventListener('click', openExport);
    $('#btnDisclaimer').addEventListener('click', openDisclaimer);
    $('#btnWipe').addEventListener('click', function () {
      askConfirm('清空全部记录？', '', '全部清空', function () {
        DB.entries = []; DB.stardust = 0; DB.fortuneDate = ''; DB.fortuneIdx = -1;
        save(); renderAll(); toast('已清空');
      });
    });
  }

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

  function seedDemo() {
    var d = defaultDB();
    d.onboarded = true; d.profile.name = '阿哲'; d.profile.age = 26; d.profile.pass = hash('1234'); d.profile.shell = true;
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
      d.entries.push({ id: 'demo' + i, ts: s.ts, dur: s.dur, mood: s.mood, tags: s.tags, note: s.note, site: s.site || '', dest: s.dest, gate: s.gate, seat: s.seat, hideTime: false });
    });

    for (var k = 0; k < 12; k++) {
      var ts2 = now - (14 + k * 2) * D;
      d.entries.unshift({ id: 'demox' + k, ts: ts2, dur: 30, mood: 4, tags: [], note: '', site: '', dest: DEST[k % DEST.length], gate: GATES[k % GATES.length], seat: SEATS[k % SEATS.length], hideTime: false });
    }
    d.entries.sort(function (a, b) { return a.ts - b.ts; });
    DB = d; save();
  }

  function init() {
    DB = load(); if (!DB) { DB = defaultDB(); save(); }
    buildCalcPad();
    buildPinPad($('#lockPad'), onLockPinKey);
    bindEvents();

    var h = (location.hash || '').replace('#', '');
    if (h.indexOf('demo') === 0) {
      seedDemo();
      if (h === 'demo-owner') {  }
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
