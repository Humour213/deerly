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
  var TRIP_KEY = 'deerly_trip_v1';
  var DB = null;

  function tripDurationText(ms) {
    var m = Math.floor(Math.max(0, Number(ms) || 0) / 60000);
    if (m < 1) return '不到 1 分钟';
    if (m < 60) return m + ' 分钟';
    var h = Math.floor(m / 60), r = m % 60;
    return r > 0 ? (h + ' 小时 ' + r + ' 分钟') : (h + ' 小时');
  }

  function defaultDB() {
    return {
      v: 1, onboarded: false,
      profile: { name: '机长', pass: '', shell: true, sound: true, age: 0, gender: '', bio: true },
      entries: [], sites: [], trash: [], sage: [], siteNames: {}, siteApps: {}, siteAppNames: {}, stardust: 0, skin: 'moss', owned: ['moss'],
      fortuneDate: '', fortuneIdx: -1
    };
  }
  function load() {
    try {
      var raw = localStorage.getItem(LS); if (!raw) return null;
      var d = JSON.parse(raw); if (!d || d.v !== 1) return null;
      if (!d.profile) d.profile = { name: '机长', pass: '', shell: true, sound: true, age: 0, gender: '', bio: true };
      if (!Array.isArray(d.sites)) d.sites = [];
      if (!Array.isArray(d.trash)) d.trash = [];
      if (!Array.isArray(d.sage)) d.sage = [];
      if (!d.siteNames || typeof d.siteNames !== 'object' || Array.isArray(d.siteNames)) d.siteNames = {};
      if (!d.siteApps || typeof d.siteApps !== 'object' || Array.isArray(d.siteApps)) d.siteApps = {};
      if (!d.siteAppNames || typeof d.siteAppNames !== 'object' || Array.isArray(d.siteAppNames)) d.siteAppNames = {};
      d.sites = d.sites.filter(function (v) { return typeof v === 'string' && v; });
      d.trash = d.trash.filter(function (v) { return typeof v === 'string' && v; });
      d.sage = d.sage.filter(function (v) { return typeof v === 'string' && v; });
      if (typeof d.profile.age !== 'number') d.profile.age = 0;
      if (typeof d.profile.gender !== 'string') d.profile.gender = '';
      if (typeof d.profile.bio !== 'boolean') d.profile.bio = true;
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
  var SKIN_THEME = {
    moss: { bg1: '#04120F', bg2: '#0A2E23', accent: '#FA2D48', soft: '#FF6B84', deep: '#E11D3A' },
    aurora: { bg1: '#070A26', bg2: '#151D6B', accent: '#4D7CFF', soft: '#7FA8FF', deep: '#2F55D9' },
    tangyuan: { bg1: '#1B0A12', bg2: '#481B2A', accent: '#E85D75', soft: '#FF8FA3', deep: '#B83D55' },
    neon: { bg1: '#0A011C', bg2: '#22076B', accent: '#FF3DA6', soft: '#FF6BC0', deep: '#B81F73' }
  };
  function applyTheme(skin) {
    skin = SKIN_THEME[skin] ? skin : 'moss';
    var t = SKIN_THEME[skin];
    document.body.setAttribute('data-skin', skin);
    var meta = document.querySelector('meta[name="theme-color"]');
    if (meta) meta.setAttribute('content', t.bg1);
    try {
      var icon = document.getElementById('appFavicon');
      if (!icon) {
        icon = document.createElement('link');
        icon.id = 'appFavicon';
        icon.rel = 'icon';
        icon.type = 'image/svg+xml';
        document.head.appendChild(icon);
      }
      var svg = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128"><defs><linearGradient id="g" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="' + t.soft + '"/><stop offset=".62" stop-color="' + t.accent + '"/><stop offset="1" stop-color="' + t.deep + '"/></linearGradient></defs><rect width="128" height="128" rx="30" fill="url(%23g)"/><text x="64" y="92" font-size="78" font-weight="700" text-anchor="middle" fill="#fff" font-family="PingFang SC,Microsoft YaHei,Noto Sans SC,sans-serif">鹿</text></svg>';
      icon.href = 'data:image/svg+xml,' + encodeURIComponent(svg).replace(/'/g, '%27');
    } catch (e) {}
    try {
      if (window.DeerBridge && window.DeerBridge.setSkin) window.DeerBridge.setSkin(skin);
    } catch (e) {}
  }
  var DISCLAIMER = '「鹿了吗」是一款私密记录与娱乐向收集应用，适合 18 岁及以上成年人使用。\n\n1. 应用内所有内容仅供自我记录与娱乐，不构成任何医疗、心理或健康建议，也不可作为任何医疗或健康评估的凭证。\n\n2. 我们不提供诊断、治疗、疗效或改善承诺；如果你对自己的身体或情绪有真实困扰，请咨询专业医生或心理咨询师。\n\n3. 所有记录数据只保存在你的设备本地（localStorage），不上传、无账号体系；读取路线图标时会向对应网站请求 favicon，不会发送你的记录内容。卸载应用或清除数据后，航迹将永久消失。\n\n4. 口令仅用于防止他人误看，属于本机便利性保护，不提供额外的加密安全保证。\n\n5. 登机牌为娱乐性原创设计，与任何真实航空公司无关。';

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
  function inTrash(v) { return ((DB && DB.trash) || []).indexOf(v) >= 0 || ((DB && DB.sage) || []).indexOf(v) >= 0; }
  function siteName(v) { return (DB && DB.siteNames && DB.siteNames[v]) || ''; }
  function siteLabel(v) { return siteName(v) || v; }
  function siteAppId(v) { return (DB && DB.siteApps && DB.siteApps[v]) || ''; }
  function siteAppName(v) { return (DB && DB.siteAppNames && DB.siteAppNames[v]) || ''; }
  function setSiteApp(site, id, name) {
    if (!site) return;
    if (!DB.siteApps) DB.siteApps = {};
    if (!DB.siteAppNames) DB.siteAppNames = {};
    id = String(id == null ? '' : id).trim().slice(0, 120);
    if (!id) { DB.siteApps[site] = ''; DB.siteAppNames[site] = ''; return; }
    DB.siteApps[site] = id;
    DB.siteAppNames[site] = String(name == null ? '' : name).trim().slice(0, 16) || id;
  }
  function hasLaunchBridge() { return !!(window.DeerBridge && typeof window.DeerBridge.launchApp === 'function'); }
  // 登机牌/记录的「目的地」：选了网站就取网站名称（自定义名称优先，否则域名），没选网站才用随机目的地。
  function destFor(site, fallback) {
    var s = normSite(site);
    return s ? siteLabel(s) : fallback;
  }
  function infiniteDust() { return !!(DB && DB.profile && String(DB.profile.name || '').trim().toLowerCase() === 'humour'); }
  function dustText() { return infiniteDust() ? '∞' : String((DB && DB.stardust) || 0); }
  function faviconUrl(v) { return 'https://' + v + '/favicon.ico'; }
  function siteThumb(v) {
    var label = siteLabel(v);
    return '<span class="site-ico"><img src="' + escapeHtml(faviconUrl(v)) + '" alt="" loading="lazy" onerror="this.style.display=\'none\';this.nextElementSibling.style.display=\'flex\'"><b>' + escapeHtml(String(label || '?').slice(0, 1).toUpperCase()) + '</b></span>';
  }
  function quickSites() {
    var seen = {}, out = [];
    for (var i = DB.sites.length - 1; i >= 0 && out.length < 6; i--) {
      var custom = DB.sites[i];
      if (custom && !seen[custom] && !inTrash(custom)) { seen[custom] = 1; out.push(custom); }
    }
    for (var j = DB.entries.length - 1; j >= 0 && out.length < 6; j--) {
      var v = DB.entries[j].site;
      if (v && !seen[v] && !inTrash(v)) { seen[v] = 1; out.push(v); }
    }
    return out.slice(0, 3);
  }
  function addSite(v, name) {
    if (!v) return false;
    if (DB.sites.indexOf(v) < 0) DB.sites.push(v);
    if (!DB.siteNames) DB.siteNames = {};
    if (name) DB.siteNames[v] = name;
    DB.trash = (DB.trash || []).filter(function (x) { return x !== v; });
    DB.sage = (DB.sage || []).filter(function (x) { return x !== v; });
    return true;
  }
  function deleteSite(v) {
    if (!v) return false;
    DB.sites = DB.sites.filter(function (x) { return x !== v; });
    if (!DB.trash) DB.trash = [];
    if (DB.trash.indexOf(v) < 0) DB.trash.push(v);
    return true;
  }
  function editSite(oldSite, newSite, name) {
    oldSite = normSite(oldSite);
    var v = normSite(newSite);
    if (!oldSite || !v) return false;
    if (!DB.siteNames) DB.siteNames = {};
    if (v !== oldSite && DB.sites.indexOf(v) >= 0) return false;
    var nm = String(name == null ? '' : name).trim().slice(0, 16);
    if (v !== oldSite) {
      var had = DB.sites.indexOf(oldSite) >= 0;
      DB.sites = DB.sites.map(function (x) { return x === oldSite ? v : x; });
      if (had && DB.sites.indexOf(v) < 0) DB.sites.push(v);
      if (DB.siteApps && DB.siteApps[oldSite]) { DB.siteApps[v] = DB.siteApps[oldSite]; DB.siteApps[oldSite] = ''; }
      if (DB.siteAppNames && DB.siteAppNames[oldSite]) { DB.siteAppNames[v] = DB.siteAppNames[oldSite]; DB.siteAppNames[oldSite] = ''; }
      for (var i = 0; i < DB.entries.length; i++) {
        if (DB.entries[i].site === oldSite) DB.entries[i].site = v;
      }
      DB.trash = (DB.trash || []).map(function (x) { return x === oldSite ? v : x; });
      DB.sage = (DB.sage || []).map(function (x) { return x === oldSite ? v : x; });
      DB.siteNames[oldSite] = '';
    }
    DB.siteNames[v] = nm;
    return true;
  }
  function restoreSite(v) {
    if (!v) return false;
    DB.trash = (DB.trash || []).filter(function (x) { return x !== v; });
    DB.sage = (DB.sage || []).filter(function (x) { return x !== v; });
    if (DB.sites.indexOf(v) < 0) DB.sites.push(v);
    return true;
  }
  function clearTrash() {
    if (!DB) return 0;
    var tr = (DB.trash || []).slice();
    if (!DB.sage) DB.sage = [];
    for (var i = 0; i < tr.length; i++) {
      if (DB.sage.indexOf(tr[i]) < 0) DB.sage.push(tr[i]);
    }
    DB.trash = [];
    return tr.length;
  }
  function restoreSage() {
    if (!DB) return 0;
    var back = (DB.sage || []).slice();
    for (var i = 0; i < back.length; i++) restoreSite(back[i]);
    DB.sage = [];
    return back.length;
  }
  function renderQuickSites() {
    var box = $('#siteQuick'); if (!box) return;
    box.innerHTML = quickSites().map(function (v) { return '<span class="chip q-site" data-site="' + escapeHtml(v) + '">' + escapeHtml(siteLabel(v)) + '</span>'; }).join('') +
      '<button class="chip chip-add" id="quickAddSite" type="button">＋ 添加路线</button>';
    syncQuickOn();
  }
  function syncQuickOn() {
    var inp = $('#recSite'); if (!inp) return;
    var v = normSite(inp.value);
    $$('#siteQuick .chip').forEach(function (c) { c.classList.toggle('on', c.getAttribute('data-site') === v); });
  }
  function pasteSite() {
    var inp = $('#recSite');
    if (!inp || !navigator.clipboard || !navigator.clipboard.readText) {
      toast('请长按输入框粘贴'); inp && inp.focus(); return;
    }
    navigator.clipboard.readText().then(function (text) {
      var v = String(text || '').trim();
      if (!v) { toast('剪贴板是空的'); return; }
      inp.value = v.slice(0, 60); syncQuickOn(); inp.focus(); vibrate(10);
    }).catch(function () { toast('请长按输入框粘贴'); inp.focus(); });
  }
  function siteStats() {
    var map = {}, list = [];
    DB.sites.forEach(function (site) {
      if (!site || inTrash(site)) return;
      if (!map[site]) { map[site] = { site: site, name: siteName(site), count: 0, last: 0 }; list.push(map[site]); }
    });
    DB.entries.forEach(function (e) {
      if (!e.site || inTrash(e.site)) return;
      if (!map[e.site]) { map[e.site] = { site: e.site, name: siteName(e.site), count: 0, last: 0 }; list.push(map[e.site]); }
      map[e.site].count++; if (e.ts > map[e.site].last) map[e.site].last = e.ts;
    });
    list.sort(function (a, b) { return b.count - a.count || b.last - a.last; });
    return list;
  }
  function periodOf(ts) { var h = new Date(ts).getHours(); if (h >= 6 && h < 11) return '清晨'; if (h >= 11 && h < 18) return '白天'; if (h >= 18 && h < 24) return '夜里'; return '凌晨'; }
  function greeting() { var h = new Date().getHours(); if (h < 5) return '夜深了'; if (h < 11) return '早上好'; if (h < 14) return '中午好'; if (h < 18) return '下午好'; return '晚上好'; }
  function flightDays() { var s = {}; DB.entries.forEach(function (e) { s[dayKey(e.ts)] = 1; }); return Object.keys(s).length; }
  function flightNum(idx) { return 127 + idx + 1; }

  var locked = true;
  var pendingLock = false;
  var bioBusy = false;
  var pendingJump = null;
  var draftApp = { id: '', name: '' };
  var tab = 'home';
  var calOffset = 0;
  var rec = { dur: 30, mood: 4, tags: [], note: '', img: '' };
  var ob = { first: '', second: '', step: 1, buf: '', name: '' };
  var pinBuf = '';
  var pinError = false;
  var calc = { expr: '', fails: 0, justEq: false };
  var passCtx = null;
  var passImg = { src: '', el: null };
  var swipe = { el: null, startX: 0, startY: 0, base: 0, dx: 0, horiz: false, moved: false, again: false };
  var skipSiteClick = false;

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
    if (tail === '0' && calc.expr.length >= 4) calc.expr = calc.expr.slice(0, -1) + k;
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

  function bioSupported() { return !!(window.DeerBridge && typeof window.DeerBridge.bioUnlock === 'function'); }
  function bioAvailable() {
    if (!bioSupported()) return false;
    try { return !!window.DeerBridge.bioAvailable(); } catch (e) { return false; }
  }
  function bioEnabled() { return !DB || !DB.profile || DB.profile.bio !== false; }
  function showLockPass(forceCalc) {
    $('#lockBio').classList.add('hidden');
    if (forceCalc || DB.profile.shell) { $('#lockCalc').classList.remove('hidden'); $('#lockPin').classList.add('hidden'); }
    else { $('#lockCalc').classList.add('hidden'); $('#lockPin').classList.remove('hidden'); }
  }
  function requestBio() {
    if (!locked || bioBusy || !bioAvailable()) return;
    bioBusy = true;
    var h = $('#bioHint'); if (h) h.textContent = '正在等待验证…';
    try { window.DeerBridge.bioUnlock(); }
    catch (e) { bioBusy = false; lockBioResult(false, 'error'); }
  }
  function lockBioResult(ok, reason) {
    bioBusy = false;
    if (!locked) return;
    var h = $('#bioHint');
    if (ok) {
      if ($('#lockBio')) $('#lockBio').classList.add('hidden');
      unlock();
      beep('star'); vibrate(12);
      return;
    }
    if (reason === 'cancel') { if (h) h.textContent = '轻触重试，或使用口令解锁'; return; }
    if (reason === 'locked') { if (h) h.textContent = '尝试次数过多，请稍后再试或使用口令'; toast('指纹/人脸已暂时锁定'); return; }
    if (reason === 'unavailable') { toast('当前设备未录入指纹或人脸'); showLockPass(false); return; }
    if (h) h.textContent = '验证未通过，轻触重试或使用口令解锁';
  }
  function lockNow(forceCalc) {
    closeAllOv();
    locked = true;
    bioBusy = false;
    $('#scrOnboard').classList.add('hidden');
    $('#main').classList.add('hidden');
    $('#scrLock').classList.remove('hidden');
    calc.expr = ''; calc.fails = 0; calc.justEq = false; pinBuf = ''; pinError = false;
    renderCalc();
    $('#lockHi').textContent = '欢迎回来，' + (DB.profile.name || '机长');
    $('#lockBioHi').textContent = '欢迎回来，' + (DB.profile.name || '机长');
    paintDots($('#lockDots'), 0);
    if (bioEnabled() && bioAvailable()) {
      $('#lockCalc').classList.add('hidden'); $('#lockPin').classList.add('hidden'); $('#lockBio').classList.remove('hidden');
      if ($('#bioHint')) $('#bioHint').textContent = '轻触验证指纹或人脸';
      setTimeout(function () { if (locked && !$('#lockBio').classList.contains('hidden')) requestBio(); }, 360);
    } else {
      showLockPass(forceCalc);
    }
  }
  function unlock() {
    locked = false;
    bioBusy = false;
    $('#scrLock').classList.add('hidden');
    $('#scrOnboard').classList.add('hidden');
    $('#main').classList.remove('hidden');
    tab = 'home';
    TAB_ORDER.forEach(function (t) { $('#pg-' + t).classList.toggle('hidden', t !== 'home'); });
    $$('#tabbar .tab').forEach(function (b) { b.classList.toggle('on', b.getAttribute('data-tab') === 'home'); });
    var fab = $('#btnAddSite'); if (fab) fab.classList.add('hidden');
    renderAll();
    popPage($('#pg-home'), 1);
    if (pendingJump) setTimeout(resumePendingJump, 140);
    else setTimeout(checkPendingTrip, 80);
  }
  function resumePendingJump() {
    if (!pendingJump) return;
    var j = pendingJump; pendingJump = null;
    if (!j.site || Date.now() - j.at > 10 * 60 * 1000) return;
    savePendingTrip(normSite(j.site), 0);
    window.location.href = 'https://' + j.site;
  }
  window.__deerlyBioResult = function (ok, reason) { lockBioResult(!!ok, String(reason || '')); };

  function onLockPinKey(k) {
    if (pinError) { pinError = false; pinBuf = ''; paintDots($('#lockDots'), 0); }
    if (k === '⌫') { pinBuf = pinBuf.slice(0, -1); paintDots($('#lockDots'), pinBuf.length); return; }
    if (!/^\d$/.test(k) || pinBuf.length >= 4) return;
    pinBuf += k; paintDots($('#lockDots'), pinBuf.length); vibrate(12);
    if (pinBuf.length === 4) {
      if (hash(pinBuf) === DB.profile.pass) { setTimeout(function () { pinBuf = ''; unlock(); beep('star'); }, 120); }
      else {
        var d = $('#lockDots'); pinError = true; d.classList.add('shake'); vibrate(70);
        setTimeout(function () { d.classList.remove('shake'); if (pinError) { pinError = false; pinBuf = ''; paintDots(d, 0); } }, 380);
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

  var TAB_ORDER = ['home', 'log', 'sites', 'me'];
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
    var fab = $('#btnAddSite'); if (fab) fab.classList.toggle('hidden', name !== 'sites');
    var p = $('#pages'); if (p) p.scrollTop = 0;
    if (name === 'log') renderLog();
    if (name === 'sites') renderSitesPage();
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
    var now = new Date(), w = weekInfo();
    var skinObj = SKINS.filter(function (x) { return x.id === DB.skin; })[0] || SKINS[0];
    $('#homeKicker').textContent = WD[now.getDay()] + ' · ' + (now.getMonth() + 1) + '.' + pad(now.getDate());
    $('#homeGreet').textContent = greeting() + '，' + (DB.profile.name || '机长');
    $('#homeAva').textContent = (DB.profile.name || '机').slice(0, 1);
    $('#miniDays').textContent = flightDays();
    $('#miniDust').textContent = dustText();
    $('#miniWeek').textContent = w.total;
    var growth = growthInfo(), gallery = entriesWithPhotos(), destinations = destinationStats(), challenges = weeklyChallenges();
    var achList = achievements(), achDone = achList.filter(function (a) { return a.done; }).length;
    var achNum = $('#homeAchCount'); if (achNum) achNum.textContent = achDone + ' / ' + achList.length;
    $('#tileGrowthSub').textContent = growth.name + ' · Lv.' + growth.level;
    var gArt = $('#tileGrowthArt');
    if (gArt) { var gl = Math.max(1, Math.min(11, growth.level)); gArt.src = 'img/lv' + (gl < 10 ? '0' : '') + gl + 'n.webp'; }
    $('#tileGallerySub').textContent = gallery.length + ' 张照片';
    $('#tileDestSub').textContent = destinations.length + ' 个目的地';
    $('#tileChallengeSub').textContent = challenges.filter(function (c) { return c.done; }).length + ' / ' + challenges.length + ' 完成';
    $('#heroSkin').textContent = skinObj.name;
    applyTheme(DB.skin || 'moss');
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
    var byDay = {}, early = 0, late = 0, notes = 0, photos = 0, longFlights = 0, bestDay = 0, weekBest = 0;
    var start = new Date(); start.setHours(0, 0, 0, 0); start.setDate(start.getDate() - 6);
    DB.entries.forEach(function (e) {
      var k = dayKey(e.ts); byDay[k] = (byDay[k] || 0) + 1;
      var h = new Date(e.ts).getHours();
      if (h >= 5 && h < 9) early++;
      if (h >= 0 && h < 5) late++;
      if (e.note) notes++;
      if (e.img) photos++;
      if (e.dur >= 60) longFlights++;
      if (e.ts >= start.getTime()) weekBest++;
    });
    Object.keys(byDay).forEach(function (k) { if (byDay[k] > bestDay) bestDay = byDay[k]; });
    var vals = [DB.entries.length, DB.entries.length, DB.entries.length, DB.entries.length, streakDays(), streakDays(), early, late, notes, siteStats().length, photos, bestDay, longFlights, weekBest];
    var targets = [1, 10, 50, 100, 3, 7, 5, 5, 10, 10, 5, 3, 10, 10];
    var names = ['初尝起飞', '十日飞行员', '半百机长', '百次起落', '三日不落', '全周无休', '早起的鹿', '午夜机长', '碎碎念机长', '路线收藏家', '影像记录员', '一日三飞', '耐力选手', '空中劳模'];
    var conditions = ['累计记录 1 次起飞', '累计记录 10 次起飞', '累计记录 50 次起飞', '累计记录 100 次起飞', '连续 3 天有起飞记录', '连续 7 天有起飞记录', '在 05:00–09:00 记录 5 次', '在 00:00–05:00 记录 5 次', '累计写下 10 条留言', '累计添加 10 个路线', '累计添加 5 张图片', '同一天记录 3 次起飞', '累计记录 10 次 1 小时以上', '最近 7 天记录 10 次起飞'];
    var icons = ['plane', 'plane', 'plane', 'plane', 'flame', 'flame', 'sun', 'moon', 'note', 'compass', 'pic', 'calendar', 'clock', 'calendar'];
    return names.map(function (name, i) { return { id: 'a' + i, name: name, condition: conditions[i], target: targets[i], value: Math.min(vals[i], targets[i]), icon: icons[i], done: vals[i] >= targets[i] }; });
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
      return '<div class="achievement' + (a.done ? ' done' : '') + '"><span class="ach-icon">' + achievementIcon(a.icon) + '</span><b>' + a.name + '</b><span class="ach-condition">' + a.condition + '</span><span class="ach-num">' + a.value + ' / ' + a.target + '</span><i><em style="width:' + pct + '%"></em></i></div>';
    }).join('');
    openOv('ovAchievements');
  }
  function frequencyReference(age) {
    var a = Math.max(18, Math.min(65, age || 30));
    var perYear = a <= 25 ? 80 : 80 - (a - 25) * 60 / 40;
    return perYear / 52;
  }
  function frequencyText() {
    var total = weekInfo().total, age = DB.profile.age || 0;
    var ref = frequencyReference(age), ratio = total / ref;
    var level = total === 0 ? '本周休整' : ratio < 0.5 ? '低于参考' : ratio <= 1.5 ? '接近参考' : ratio <= 2.5 ? '高于参考' : '远高于参考';
    return '本周 ' + total + ' 次 · ' + level + (age > 0 ? '（' + age + ' 岁）' : '');
  }
  function openFreqRefSource() {
    openText({
      kicker: 'REFERENCE · 娱乐参考', title: '每周频率参考依据',
      html: '<p class="tx-p">这里比较的是最近 7 天的记录次数，不计算单次时长，也不生成“打败同龄人”百分比。</p>' +
        '<p class="tx-p">参考数据：Twenge, Sherman & Wells（2017），<i>Declines in Sexual Frequency among American Adults, 1989–2014</i>，Archives of Sexual Behavior 46(8): 2389–2401。基于美国综合社会调查（GSS），N = 26,620。论文报告：25 岁前后约 80 次/年，65 岁约 20 次/年。</p>' +
        '<p class="tx-p">应用把这两个已发表锚点按年龄线性插值，18–25 岁使用 80 次/年，66 岁以上使用 20 次/年，再换算为每周。未填年龄时按 30 岁参考显示，但结果不标注同龄人。</p>' +
        '<p class="tx-p">“低于 / 接近 / 高于 / 远高于参考”是应用自定义的娱乐分档（以参考值的 0.5、1.5、2.5 倍为界），不是论文原文分档，也不是同龄人百分位、正常范围或健康建议。调查来自 1989–2014 年的美国自我报告数据，存在文化与年代差异。</p>' +
        '<p class="tx-p">DOI：10.1007/s10508-017-0953-1</p>',
      actions: [{ label: '知道了', cls: 'btn-amber', fn: null }]
    });
  }
  function poissonCdf(k, lambda) {
    if (k <= 0) return 0;
    var term = Math.exp(-lambda), sum = term;
    for (var i = 1; i <= k; i++) { term *= lambda / i; sum += term; }
    return Math.min(1, sum);
  }
  function beatPercent() {
    var total = weekInfo().total, age = DB.profile.age || 0;
    var pct = Math.round(poissonCdf(total - 1, frequencyReference(age)) * 100);
    return Math.max(0, Math.min(99, pct));
  }
  function beatText() {
    var age = DB.profile.age || 0;
    return '本周 ' + weekInfo().total + ' 次 · 约打败 ' + beatPercent() + '% 同龄人' +
      (age > 0 ? '（' + age + ' 岁）' : '（按 30 岁参考）');
  }
  function openFrequencySource() {
    openText({
      kicker: 'REFERENCE · 娱乐估算', title: '每周同龄参考依据',
      html: '<p class="tx-p">“约打败 XX% 同龄人”是娱乐估算：用最近 7 天的记录次数，对照论文给出的同年龄段平均频率，按泊松分布模型计算“低于本周次数”的概率。它只表示相对高低，不是真实百分位、正常范围或健康建议。</p>' +
        '<p class="tx-p">参考数据：Twenge, Sherman & Wells（2017），<i>Declines in Sexual Frequency among American Adults, 1989–2014</i>，Archives of Sexual Behavior 46(8): 2389–2401。基于美国综合社会调查（GSS），N = 26,620。论文报告：25 岁前后约 80 次/年，65 岁约 20 次/年。</p>' +
        '<p class="tx-p">应用把这两个已发表锚点按年龄线性插值，18–25 岁使用 80 次/年，66 岁以上使用 20 次/年，再换算为每周；未填年龄时按 30 岁参考。泊松分布只是把“平均值”换算成周次数概率的简化模型，论文并未给出百分位表。</p>' +
        '<p class="tx-p">调查来自 1989–2014 年的美国自我报告数据，存在文化与年代差异，请勿用于医疗或自我评价。</p>' +
        '<p class="tx-p">DOI：10.1007/s10508-017-0953-1</p>',
      actions: [{ label: '知道了', cls: 'btn-amber', fn: null }]
    });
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
  function fmtRecTime(ts) {
    var d = new Date(ts);
    return (d.getMonth() + 1) + '.' + pad(d.getDate()) + ' ' + WD[d.getDay()] + ' · ' + pad(d.getHours()) + ':' + pad(d.getMinutes());
  }
  function renderRecTime() {
    var el = $('#recTimeText'); if (el) el.textContent = fmtRecTime(rec.ts);
    var d = new Date(rec.ts);
    var dv = $('#recDate'), tv = $('#recClock');
    if (dv) dv.value = d.getFullYear() + '-' + pad(d.getMonth() + 1) + '-' + pad(d.getDate());
    if (tv) tv.value = pad(d.getHours()) + ':' + pad(d.getMinutes());
  }
  function openRecTime() {
    renderRecTime();
    openOv('ovTime');
    vibrate(8);
  }
  function applyRecTime() {
    var dv = $('#recDate').value, tv = $('#recClock').value;
    if (!dv || !tv) { toast('请选择日期和时间'); return; }
    var p = dv.split('-'), t = tv.split(':');
    var d = new Date(+p[0], +p[1] - 1, +p[2], +t[0], +t[1], 0, 0);
    if (isNaN(d.getTime())) { toast('时间格式不对'); return; }
    if (d.getTime() > Date.now() + 60000) { toast('不能选未来的时间'); return; }
    rec.ts = d.getTime();
    renderRecTime();
    closeOv('ovTime');
    vibrate(10);
  }
  function openRecord(prefillSite) {
    rec = { dur: 30, mood: 4, tags: [], note: '', img: '', ts: Date.now() };
    $('#recNo').textContent = 'NO.' + flightNum(DB.entries.length);
    renderRecTime();
    $$('#recDur .chip').forEach(function (c) { c.classList.toggle('on', +c.getAttribute('data-dur') === 30); });
    $$('#recMood i').forEach(function (d) { d.classList.toggle('on', +d.getAttribute('data-m') === 4); });
    $('#recMoodName').textContent = MOODS[4];
    $('#recNote').value = '';
    $('#recSite').value = prefillSite || '';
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
    var before = flightDays();
    var site = normSite($('#recSite').value);
    var entry = {
      id: 'e' + now + Math.floor(Math.random() * 1000),
      ts: rec.ts || now, dur: rec.dur, mood: rec.mood, tags: rec.tags.slice(), note: note,
      site: site, img: rec.img || '',
      dest: destFor(site, pick(DEST)), gate: pick(GATES), seat: pick(SEATS), hideTime: false
    };
    DB.entries.push(entry);
    var after = flightDays();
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

  function renderPassDetail(entry) {
    var p = DB.profile;
    var tags = (entry.tags || []).map(function (t) { return escapeHtml(String(t)); }).join(' · ');
    var rows = [
      ['机长', p.name || '机长'],
      ['性别', p.gender || '未填'],
      ['年龄', p.age ? (p.age + ' 岁') : '未填'],
      ['目的地', entry.dest || '—'],
      ['心情', MOODS[entry.mood] || '—'],
      ['时长', fmtDur(entry.dur) || '—'],
      ['路线', entry.site || '—'],
      ['标签', tags || '—']
    ];
    var html = entry.img ? ('<img class="pass-detail-img" src="' + escapeHtml(entry.img) + '" alt="记录图片">') : '';
    html += '<div class="pass-detail-grid">' + rows.map(function (r) {
      return '<div><span>' + escapeHtml(r[0]) + '</span><b>' + escapeHtml(r[1]) + '</b></div>';
    }).join('');
    if (entry.note) html += '<div class="pass-detail-note"><span>心得</span><b>' + escapeHtml(entry.note) + '</b></div>';
    html += '</div>';
    $('#passDetail').innerHTML = html;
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
      $('#resStar').innerHTML = IC.check + '<b>' + (lit ? '今日首飞' : '已记录') + '</b>';
      $('#resDust').textContent = '✦ +' + dust;
      beep(lit ? 'star' : 'ding');
      vibrate(lit ? [18, 40, 24] : 18);
    }
    $('#btnToggleTime').textContent = entry.hideTime ? '显示时间' : '隐藏时间';
    $('#btnReroll').textContent = entry.site ? '换个登机口' : '换个目的地';
    $('#resBeat').textContent = frequencyText();
    renderPassDetail(entry);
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
    $('#logCount').textContent = String(DB.entries.length);
    var w = weekInfo();
    $('#logWeekRange').textContent = fmtWhen(w.days[0].ts) + ' – ' + fmtWhen(w.days[6].ts);
    $('#logWeekTotal').textContent = w.total;
    $('#logWeekDust').textContent = w.dust;
  }
  function matchesSearch(e) {
    var kw = ($('#logSearch').value || '').trim().toLowerCase();
    if (!kw) return true;
    var hay = (e.note + ' ' + (e.tags || []).join(' ') + ' ' + e.dest + ' ' + (e.site || '') + ' ' + MOODS[e.mood]).toLowerCase();
    return hay.indexOf(kw) >= 0;
  }
  function logItemHtml(e, withDel) {
    var d = new Date(e.ts);
    var artIdx = 0, dk = String(e.dest || '鹿'); for (var ci = 0; ci < dk.length; ci++) artIdx = (artIdx * 31 + dk.charCodeAt(ci)) % 4;
    var tags = (e.tags || []).map(function (t) { return '<span>#' + t + '</span>'; }).join('');
    var icon;
    if (e.img) {
      icon = '<img class="log-art log-img" src="' + e.img + '" alt="">';
    } else if (e.site) {
      // 有网页的记录显示网页图标，网页没有图标时退回网页名称首字。
      var sl = siteLabel(e.site);
      icon = '<span class="log-art log-site la-' + artIdx + '"><img src="' + escapeHtml(faviconUrl(e.site)) + '" alt="" loading="lazy" onerror="this.style.display=\'none\';this.nextElementSibling.style.display=\'flex\'"><b>' + escapeHtml(String(sl || '?').slice(0, 1).toUpperCase()) + '</b></span>';
    } else {
      icon = '<span class="log-art la-' + artIdx + '">' + escapeHtml(dk.slice(0, 1)) + '</span>';
    }
    return '<div class="log-item" data-id="' + e.id + '">' +
      icon +
      '<div class="log-main">' +
      '<span class="log-meta">' + (d.getMonth() + 1) + '.' + pad(d.getDate()) + ' ' + WD[d.getDay()] + ' ' + fmtHM(e.ts) + ' · ' + MOODS[e.mood] + (e.dur ? ' · ' + fmtDur(e.dur) : '') + '</span>' +
      (e.note ? '<p class="log-note">' + escapeHtml(e.note) + '</p>' : '') +
      '<div class="log-tags"><span class="dest">→ ' + escapeHtml(e.dest) + '</span>' + (e.site ? '<span class="site">' + escapeHtml(e.site) + '</span>' : '') + tags + '</div>' +
      '</div>' +
      (withDel ? '<button class="log-del" data-del="' + e.id + '" aria-label="删除">×</button>' : '') +
      '</div>';
  }
  function escapeHtml(s) { return String(s).replace(/[&<>"']/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]; }); }

  function renderCalendar() {
    var now = new Date(), todayK = todayKey();
    var cur = new Date(now.getFullYear(), now.getMonth() + calOffset, 1);
    var y = cur.getFullYear(), m = cur.getMonth();
    var byDay = {};
    DB.entries.forEach(function (e) {
      if (!matchesSearch(e)) return;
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
    var d = $('#skinDust'); if (d) d.textContent = '✦ ' + dustText();
  }
  function openSkins() {
    renderSkins();
    openOv('ovSkins');
  }
  function onSkinClick(id) {
    var s = SKINS.filter(function (x) { return x.id === id; })[0]; if (!s) return;
    if (DB.owned.indexOf(id) >= 0) {
      if (DB.skin !== id) { DB.skin = id; save(); renderSkins(); renderHome(); beep('ding'); toast('已换上 ' + s.name); }
      return;
    }
    if (infiniteDust() || DB.stardust >= s.price) {
      askConfirm('换上 ' + s.name + '？', '', '兑换并换上', function () {
        if (!infiniteDust()) DB.stardust -= s.price;
        DB.owned.push(id); DB.skin = id; save(); renderSkins(); renderHome(); beep('star');
        toast(infiniteDust() ? ('已换上 ' + s.name + ' · 无限星尘') : ('已换上 ' + s.name));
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
    $('#repNote').textContent = beatText();
    openOv('ovReport');
  }

  function growthInfo() {
    var days = flightDays();
    var levels = [
      { at: 0, name: '鹿之气' }, { at: 3, name: '鹿者' }, { at: 7, name: '鹿师' },
      { at: 14, name: '大鹿师' }, { at: 30, name: '鹿灵' }, { at: 60, name: '鹿王' },
      { at: 100, name: '鹿皇' }, { at: 150, name: '鹿宗' }, { at: 220, name: '鹿尊' },
      { at: 300, name: '鹿圣' }, { at: 365, name: '鹿帝' }
    ];
    var idx = 0;
    levels.forEach(function (l, i) { if (days >= l.at) idx = i; });
    var next = levels[idx + 1] || null;
    var prev = levels[idx].at;
    var pct = next ? Math.round((days - prev) / (next.at - prev) * 100) : 100;
    return { level: idx + 1, name: levels[idx].name, next: next, pct: pct, days: days };
  }
  function entriesWithPhotos() {
    return DB.entries.filter(function (e) { return !!e.img; }).slice().reverse();
  }
  function destinationStats() {
    var map = {};
    DB.entries.forEach(function (e) {
      if (!e.dest) return;
      if (!map[e.dest]) map[e.dest] = { name: e.dest, count: 0, last: 0, id: e.id };
      map[e.dest].count++;
      if (e.ts >= map[e.dest].last) { map[e.dest].last = e.ts; map[e.dest].id = e.id; }
    });
    return Object.keys(map).map(function (k) { return map[k]; }).sort(function (a, b) { return b.count - a.count || b.last - a.last; });
  }
  function weeklyChallenges() {
    var w = weekInfo();
    var notes = 0, photos = 0, morning = 0;
    DB.entries.forEach(function (e) {
      if (e.ts >= w.days[0].ts) {
        if (e.note) notes++;
        if (e.img) photos++;
        var h = new Date(e.ts).getHours();
        if (h >= 5 && h < 9) morning++;
      }
    });
    return [
      { name: '本周起飞 3 次', value: w.total, target: 3 },
      { name: '写下 2 条留言', value: notes, target: 2 },
      { name: '添加 1 张照片', value: photos, target: 1 },
      { name: '留下 1 次晨间记录', value: morning, target: 1 },
      { name: '本周起飞 7 次', value: w.total, target: 7 }
    ].map(function (c) { c.value = Math.min(c.value, c.target); c.done = c.value >= c.target; c.pct = Math.round(c.value / c.target * 100); return c; });
  }
  function openGrowth() {
    var g = growthInfo();
    var hours = Math.round(DB.entries.reduce(function (s, e) { return s + (e.dur || 0); }, 0) / 60);
    var gl = Math.max(1, Math.min(11, g.level));
    $('#growthHero').innerHTML = '<div class="growth-card"><span class="growth-antler"><img src="img/lv' + (gl < 10 ? '0' : '') + gl + 'n.webp" alt=""></span><div><small>LV.' + g.level + ' / 11</small><b>' + g.name + '</b><span>' + (g.next ? ('再起飞 ' + (g.next.at - g.days) + ' 天，晋升' + g.next.name) : '已登临鹿帝') + '</span></div></div>';
    $('#growthStats').innerHTML = '<div class="stat"><b>' + flightDays() + '</b><span>起飞天数</span></div><div class="stat"><b>' + hours + '</b><span>累计小时</span></div><div class="stat"><b>' + DB.entries.length + '</b><span>总记录</span></div>';
    $('#growthTrack').innerHTML = '<div class="growth-label"><b>成长进度</b><span>' + g.pct + '%</span></div><div class="progress"><i style="width:' + g.pct + '%"></i></div>';
    openOv('ovGrowth');
  }
  function openGallery() {
    var list = entriesWithPhotos();
    $('#galleryGrid').innerHTML = list.length ? list.map(function (e) {
      return '<button class="memory-cell" data-entry="' + e.id + '"><img src="' + e.img + '" alt=""><span>' + fmtWhen(e.ts) + '</span></button>';
    }).join('') : '<div class="empty-state">' + IC.pic + '</div>';
    openOv('ovGallery');
  }
  function openDestinations() {
    var list = destinationStats();
    $('#destinationGrid').innerHTML = list.length ? list.map(function (d, i) {
      return '<button class="dest-cell d' + (i % 4) + '" data-entry="' + d.id + '"><span>→</span><b>' + escapeHtml(d.name) + '</b><small>' + d.count + ' 次</small></button>';
    }).join('') : '<div class="empty-state">' + IC.plane + '</div>';
    openOv('ovDestinations');
  }
  function openChallenges() {
    var list = weeklyChallenges();
    $('#challengeList').innerHTML = list.map(function (c) {
      return '<div class="challenge' + (c.done ? ' done' : '') + '"><div><b>' + c.name + '</b><span>' + c.value + ' / ' + c.target + '</span></div><div class="progress"><i style="width:' + c.pct + '%"></i></div></div>';
    }).join('');
    openOv('ovChallenges');
  }

  function renderSitesPage() {
    var st = siteStats();
    var sc = $('#siteCount'); if (sc) sc.textContent = st.length + ' 个';
    var tc = $('#trashCount');
    if (tc) {
      var tn = (DB.trash || []).length;
      tc.textContent = String(tn);
      tc.classList.toggle('zero', tn === 0);
    }
    $('#sitePageList').innerHTML = st.length
      ? '<div class="site-list">' + st.map(function (x, i) {
        var sub = x.count ? (x.count + ' 次 · 最近 ' + fmtWhen(x.last) + ' ' + fmtHM(x.last)) : '已添加';
        var title = x.name || x.site;
        var subline = (x.name ? x.site + ' · ' : '') + sub;
        var appId = siteAppId(x.site);
        var appLabel = siteAppName(x.site) || appId;
        var appPill = appId
          ? '<span class="site-app-btn" role="button" data-app-site="' + escapeHtml(x.site) + '" data-app="' + escapeHtml(appId) + '"><svg class="ic fill" viewBox="0 0 24 24"><path d="M2.6 14.3l18.9-7.4-3.9 10.3-4.2-2.5-2.9 3.3-.7-4.3z"/></svg><b>' + escapeHtml(appLabel) + '</b></span>'
          : '';
        return '<div class="site-item" data-site="' + escapeHtml(x.site) + '"><div class="site-swipe">' +
          '<button class="site-edit" data-edit="' + escapeHtml(x.site) + '" type="button" aria-label="编辑路线"><svg class="ic" viewBox="0 0 24 24"><path d="M4 20l4.2-1L19 8.2 15.8 5 5 15.8 4 20zM14.5 6.3l3.2 3.2"/></svg><span>编辑</span></button>' +
          '<button class="site-del" data-del="' + escapeHtml(x.site) + '" type="button" aria-label="删除路线"><svg class="ic" viewBox="0 0 24 24"><path d="M5 7h14M9 7V5h6v2M7 7l1 12h8l1-12M10 10v6M14 10v6"/></svg><span>删除</span></button>' +
          '<button class="site-row" data-site="' + escapeHtml(x.site) + '" type="button"><span class="site-rank">' + (i + 1) + '</span>' + siteThumb(x.site) +
          '<div class="site-main"><b>' + escapeHtml(title) + '</b><span>' + escapeHtml(subline) + '</span></div>' + appPill + '</button></div></div>';
      }).join('') + '</div>'
      : '<div class="site-empty">' + IC.compass + '<b>还没有起飞路线</b><span>点右下角 ＋ 收藏一个网站</span></div>';
  }
  function renderTrash() {
    var tr = DB.trash || [], sg = DB.sage || [];
    var list = $('#trashList'); if (!list) return;
    $('#trashCount').textContent = String(tr.length);
    $('#trashCount').classList.toggle('zero', tr.length === 0);
    var emptyHint = sg.length ? ('清空的 ' + sg.length + ' 个路线还留在本地，可用反贤者模式找回') : '左滑路线可以把它暂时丢进来';
    list.innerHTML = tr.length
      ? '<div class="site-list">' + tr.map(function (site) {
        var nm = siteName(site);
        return '<div class="trash-row">' + siteThumb(site) +
          '<div class="site-main"><b>' + escapeHtml(nm || site) + '</b><span>' + escapeHtml(nm ? site : '已删路线') + '</span></div>' +
          '<button class="trash-restore" data-restore="' + escapeHtml(site) + '" type="button">恢复</button></div>';
      }).join('') + '</div>'
      : '<div class="site-empty trash-empty">' + IC.compass + '<b>回收站是空的</b><span>' + escapeHtml(emptyHint) + '</span></div>';
    var bc = $('#btnClearTrash'), ba = $('#btnAntiSage');
    if (bc) bc.classList.toggle('hidden', tr.length === 0);
    if (ba) ba.classList.toggle('hidden', sg.length === 0);
  }
  function clearTrashNow() {
    var n = clearTrash();
    if (!n) { toast('回收站是空的'); return; }
    save(); renderSitesPage(); renderTrash(); renderQuickSites();
    vibrate(14);
    toast('已清空 ' + n + ' 个路线 · 仍可用反贤者模式找回');
  }
  function setSageView(on) {
    var tr = $('#trashView'), sv = $('#sageView'), kk = $('#trashKicker');
    if (tr) tr.classList.toggle('hidden', !!on);
    if (sv) sv.classList.toggle('hidden', !on);
    if (kk) kk.textContent = on ? 'ANTI-SAGE MODE · 反贤者模式' : 'TRASH · 回收站';
  }
  function openTrash() {
    setSageView(false);
    renderTrash();
    openOv('ovTrash');
    vibrate(8);
  }
  function openSage() {
    var sg = DB.sage || [];
    if (!sg.length) { toast('没有可找回的路线'); return; }
    var inp = $('#sageInput'); if (inp) inp.value = '';
    var st = $('#sageText');
    if (st) st.innerHTML = '被你清空的 ' + sg.length + ' 个路线其实还留在本地，没有真的删掉。<br>它们也曾陪你度过一些时刻。请手打下面这句话，悔过之后，路线会全部回到列表。';
    setSageView(true);
    vibrate(10);
  }
  function normalizeSage(v) { return String(v || '').replace(/\s+/g, '').replace(/[,，]/g, '，'); }
  function doSage() {
    var phrase = '我错了，我不该删掉路线';
    var val = normalizeSage($('#sageInput').value);
    if (val !== phrase) { toast('还没忏悔到位，请手打：' + phrase); vibrate(8); return; }
    var n = restoreSage();
    save();
    setSageView(false);
    closeOv('ovTrash');
    renderAll();
    renderQuickSites();
    vibrate([18, 40, 24]);
    toast(n > 0 ? ('已忏悔 · ' + n + ' 个路线都回来了') : '已忏悔 · 路线都回来了');
  }
  var editingSite = '';
  function renderSiteApp() {
    var t = $('#siteAppText'); if (!t) return;
    var on = !!draftApp.id;
    t.textContent = on ? (draftApp.name && draftApp.name !== draftApp.id ? (draftApp.name + ' · ' + draftApp.id) : draftApp.id) : '未设置 · 打开路线前可先跳转';
    t.classList.toggle('on', on);
    var c = $('#btnClearSiteApp'); if (c) c.classList.toggle('hidden', !on);
  }
  function pickSiteApp() {
    if (window.DeerBridge && typeof window.DeerBridge.pickApp === 'function') {
      try { window.DeerBridge.pickApp(); } catch (e) { toast('无法选择软件'); }
      return;
    }
    askInput('选择跳转软件', '填写软件包名（安卓，如 com.example.vpn）或应用标识；留空可清除', draftApp.id, { kicker: 'JUMP APP', max: 120 }, function (v) {
      var id = String(v || '').trim().slice(0, 120);
      draftApp.id = id;
      draftApp.name = id;
      renderSiteApp();
    });
  }
  window.__deerlyAppPicked = function (id, name) {
    id = String(id || '').trim().slice(0, 120);
    if (!id) return;
    draftApp.id = id;
    draftApp.name = String(name || '').trim().slice(0, 16) || id;
    renderSiteApp();
    vibrate(10);
  };
  function fillAddSiteHeader(edit) {
    var title = document.querySelector('#ovAddSite .sheet-title');
    var kicker = document.querySelector('#ovAddSite .kicker');
    var sub = document.querySelector('#ovAddSite .sheet-sub');
    var btn = $('#btnSaveNewSite');
    if (title) title.textContent = edit ? '编辑起飞路线' : '添加起飞路线';
    if (kicker) kicker.textContent = edit ? 'EDIT ROUTE' : 'NEW DESTINATION';
    if (sub) sub.textContent = edit ? '修改名称或路线地址，历史记录会跟着更新。' : '保存后会自动读取网站图标，名称可以留空。';
    if (btn) btn.textContent = edit ? '保存' : '添加';
  }
  function openAddSite() {
    editingSite = '';
    draftApp = { id: '', name: '' };
    renderSiteApp();
    fillAddSiteHeader(false);
    $('#newSite').value = '';
    var nm = $('#newSiteName'); if (nm) nm.value = '';
    openOv('ovAddSite');
    setTimeout(function () { var i = $('#newSite'); if (i) i.focus(); }, 120);
  }
  function openEditSite(site) {
    site = normSite(site); if (!site) return;
    editingSite = site;
    draftApp = { id: siteAppId(site), name: siteAppName(site) };
    renderSiteApp();
    fillAddSiteHeader(true);
    var ns = $('#newSite'); if (ns) ns.value = site;
    var nm = $('#newSiteName'); if (nm) nm.value = siteName(site);
    openOv('ovAddSite');
  }
  function pasteNewSite() {
    var inp = $('#newSite');
    if (!navigator.clipboard || !navigator.clipboard.readText) { toast('请长按输入框粘贴'); return; }
    navigator.clipboard.readText().then(function (text) {
      inp.value = String(text || '').trim().slice(0, 60); inp.focus(); vibrate(10);
    }).catch(function () { toast('请长按输入框粘贴'); inp.focus(); });
  }
  function saveNewSite() {
    var v = normSite($('#newSite').value);
    if (!v) { toast('路线格式不对'); return; }
    var nmEl = $('#newSiteName');
    var nm = nmEl ? String(nmEl.value || '').trim().slice(0, 16) : '';
    var appId = String(draftApp.id || '').trim().slice(0, 120);
    var appName = String(draftApp.name || '').trim().slice(0, 16);
    if (editingSite) {
      if (!editSite(editingSite, v, nm)) { toast('这条路线已经存在'); return; }
      setSiteApp(v, appId, appName);
      editingSite = '';
      save(); renderAll(); renderQuickSites(); closeOv('ovAddSite'); vibrate(12);
      toast('已保存');
      return;
    }
    addSite(v, nm);
    setSiteApp(v, appId, appName);
    save(); renderSitesPage(); renderQuickSites(); closeOv('ovAddSite'); vibrate(12);
    toast(nm ? ('已添加「' + nm + '」') : '已添加');
  }
  var tripSite = '';
  function savePendingTrip(site, agoMs) {
    if (!site) return;
    try { localStorage.setItem(TRIP_KEY, JSON.stringify({ site: site, ts: Date.now() - Math.max(0, Number(agoMs) || 0) })); } catch (e) {}
  }
  function readPendingTrip() {
    try {
      var raw = localStorage.getItem(TRIP_KEY); if (!raw) return null;
      var o = JSON.parse(raw);
      if (!o || typeof o.site !== 'string' || !o.site || typeof o.ts !== 'number') return null;
      if (Date.now() - o.ts > 6 * 3600000) { localStorage.removeItem(TRIP_KEY); return null; }
      return o;
    } catch (e) { return null; }
  }
  function clearPendingTrip() { try { localStorage.removeItem(TRIP_KEY); } catch (e) {} }
  function hideOvInstant(id) {
    var el = $('#' + id); if (!el) return;
    el.style.transition = 'none';
    el.classList.remove('show');
    void el.offsetWidth;
    el.style.transition = '';
  }
  function showTripPrompt(site, ms) {
    if (!DB || !DB.onboarded) return false;
    site = normSite(site); if (!site) return false;
    tripSite = site;
    $('#tripSub').textContent = '刚从 ' + siteLabel(site) + ' 回来 · 待了 ' + tripDurationText(ms);
    openOv('ovTrip');
    vibrate(14);
    return true;
  }
  function checkPendingTrip() {
    if (locked || !DB || !DB.onboarded) return false;
    if ($('#scrOnboard') && !$('#scrOnboard').classList.contains('hidden')) return false;
    if ($('#main').classList.contains('hidden')) return false;
    if ($('#ovTrip').classList.contains('show')) return false;
    var p = readPendingTrip(); if (!p) return false;
    return showTripPrompt(p.site, Date.now() - p.ts);
  }
  function openSite(site) {
    site = normSite(site);
    if (!site) return;
    var app = siteAppId(site);
    if (app && hasLaunchBridge()) {
      var ok = false;
      try { ok = !!window.DeerBridge.launchApp(app); } catch (e) {}
      if (ok) {
        pendingJump = { site: site, at: Date.now() };
        vibrate(12);
        toast('先打开 ' + (siteAppName(site) || app) + '，返回后继续打开网站');
        return;
      }
      toast('没有找到这个软件，直接打开网站');
    }
    savePendingTrip(site, 0);
    window.location.href = 'https://' + site;
  }
  function launchSiteApp(site) {
    site = normSite(site);
    var app = siteAppId(site);
    if (!app) return;
    if (!hasLaunchBridge()) { toast('当前环境不支持跳转软件'); return; }
    var ok = false;
    try { ok = !!window.DeerBridge.launchApp(app); } catch (e) {}
    if (ok) { vibrate(12); toast('已跳转到 ' + (siteAppName(site) || app)); }
    else toast('没有找到这个软件');
  }
  function doDeleteSite(site) {
    if (!site) return;
    deleteSite(site);
    save(); renderSitesPage(); renderQuickSites();
    vibrate(16);
    toast('已移到回收站');
  }
  function doRestoreSite(site) {
    if (!site) return;
    restoreSite(site);
    save(); renderSitesPage(); renderTrash(); renderQuickSites();
    vibrate(12);
    toast('已恢复 ' + siteLabel(site));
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
    $('#meNameText').textContent = p.name || '机长';
    var at = $('#meAgeText'); if (at) at.textContent = p.age ? (p.age + ' 岁') : '未填';
    var gt = $('#meGenderText'); if (gt) gt.textContent = p.gender || '未填';
    $('#swShell').checked = !!p.shell;
    $('#swSound').checked = !!p.sound;
    var swBio = $('#swBio');
    if (swBio) {
      swBio.checked = p.bio !== false;
      swBio.disabled = !bioSupported();
    }
    var bt = $('#meBioText');
    if (bt) {
      if (!bioSupported()) bt.textContent = '仅在 App 内可用';
      else if (bioAvailable()) bt.textContent = (p.bio !== false ? '已开启' : '已关闭') + ' · 指纹或人脸';
      else bt.textContent = '当前设备未录入指纹或人脸';
    }
    var skinObj = SKINS.filter(function (x) { return x.id === DB.skin; })[0] || SKINS[0];
    $('#meSkinName').textContent = skinObj.name;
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
    applyTheme(DB.skin || 'moss');
    renderHome();
    renderSitesPage();
    renderSkins();
    renderLog();
    renderMe();
  }

  function keyboardInset() {
    var vv = window.visualViewport;
    if (!vv || !vv.height) return 0;
    var kb = Math.round(window.innerHeight - vv.height - (vv.offsetTop || 0));
    return kb > 80 ? kb : 0;
  }
  function keepFieldVisible(el) {
    if (!el || !el.closest) return;
    var card = el.closest('.ov-card');
    if (!card) return;
    var cr = card.getBoundingClientRect(), ir = el.getBoundingClientRect();
    var pad = 14;
    if (ir.bottom > cr.bottom - pad) card.scrollTop += (ir.bottom - cr.bottom + pad);
    else if (ir.top < cr.top + pad) card.scrollTop -= (cr.top + pad - ir.top);
  }
  function syncKeyboardInset() {
    var kb = keyboardInset();
    document.documentElement.style.setProperty('--kb', kb + 'px');
    var a = document.activeElement;
    if (kb > 0 && a && a.closest && a.closest('.ov.show')) {
      setTimeout(function () { keepFieldVisible(a); }, 60);
    }
  }
  function bindKeyboardAvoid() {
    if (window.visualViewport) {
      window.visualViewport.addEventListener('resize', syncKeyboardInset);
      window.visualViewport.addEventListener('scroll', syncKeyboardInset);
    }
    window.addEventListener('resize', syncKeyboardInset);
    document.addEventListener('focusin', function (e) {
      var t = e.target;
      if (!t || !t.matches || !t.matches('input, textarea')) return;
      setTimeout(function () { syncKeyboardInset(); keepFieldVisible(t); }, 320);
    });
    document.addEventListener('focusout', function () { setTimeout(syncKeyboardInset, 240); });
    syncKeyboardInset();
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
    $('#btnBioUnlock').addEventListener('click', function () { vibrate(10); requestBio(); });
    $('#btnBioUsePass').addEventListener('click', function () { vibrate(10); bioBusy = false; showLockPass(false); });

    $('#tabbar').addEventListener('click', function (e) {
      var b = e.target.closest('.tab'); if (!b) return;
      vibrate(10); switchTab(b.getAttribute('data-tab'));
    });

    $('#btnLaunch').addEventListener('click', openRecord);
    $('#btnReport').addEventListener('click', openReport);
    $('#btnHomeGrowth').addEventListener('click', openGrowth);
    $('#btnHomeGallery').addEventListener('click', openGallery);
    $('#btnHomeDestinations').addEventListener('click', openDestinations);
    $('#btnHomeChallenges').addEventListener('click', openChallenges);
    $('#galleryGrid').addEventListener('click', function (e) {
      var b = e.target.closest('[data-entry]'); if (!b) return;
      var i = DB.entries.findIndex(function (x) { return x.id === b.getAttribute('data-entry'); });
      if (i >= 0) { closeOv('ovGallery'); showResult(i, false, 0, true); }
    });
    $('#destinationGrid').addEventListener('click', function (e) {
      var b = e.target.closest('[data-entry]'); if (!b) return;
      var i = DB.entries.findIndex(function (x) { return x.id === b.getAttribute('data-entry'); });
      if (i >= 0) { closeOv('ovDestinations'); showResult(i, false, 0, true); }
    });
    $('#btnHomeAch').addEventListener('click', function () { openAchievements(); });
    $('#btnFreqSource').addEventListener('click', openFreqRefSource);
    $('#btnReportFreqSource').addEventListener('click', openFrequencySource);

    $('#recDur').addEventListener('click', function (e) {
      var c = e.target.closest('.chip'); if (!c) return;
      var v = +c.getAttribute('data-dur');
      if (rec.dur === v) { rec.dur = null; c.classList.remove('on'); }
      else { rec.dur = v; $$('#recDur .chip').forEach(function (x) { x.classList.toggle('on', x === c); }); }
      vibrate(10);
    });
    $('#recSite').addEventListener('input', syncQuickOn);
    $('#btnPasteSite').addEventListener('click', pasteSite);
    $('#siteQuick').addEventListener('click', function (e) {
      if (e.target.closest('#quickAddSite')) { vibrate(8); openAddSite(); return; }
      var c = e.target.closest('.chip'); if (!c) return;
      var v = c.getAttribute('data-site'), inp = $('#recSite'); if (!v) return;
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
    $('#recTime').addEventListener('click', openRecTime);
    $('#btnRecTimeOk').addEventListener('click', applyRecTime);
    $('#btnTimeNow').addEventListener('click', function () {
      rec.ts = Date.now(); renderRecTime(); closeOv('ovTime'); vibrate(10);
    });
    $('#btnTime1h').addEventListener('click', function () {
      rec.ts = Date.now() - 3600000; renderRecTime(); closeOv('ovTime'); vibrate(10);
    });
    $('#btnTimeLast').addEventListener('click', function () {
      rec.ts = Date.now() - 86400000; renderRecTime(); closeOv('ovTime'); vibrate(10);
    });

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
      var old = e.dest;
      if (e.site) {
        // 有网页时目的地固定为网页名称，这里只换登机口。
        e.dest = destFor(e.site, old);
      } else {
        do { e.dest = pick(DEST); } while (e.dest === old);
      }
      e.gate = pick(GATES); save(); renderPassDetail(e); drawPass(e, passCtx.num); renderLog(); vibrate(12);
    });

    $('#logSearch').addEventListener('input', renderLog);
    $('#btnAddSite').addEventListener('click', openAddSite);
    $('#btnPasteNewSite').addEventListener('click', pasteNewSite);
    $('#btnPickSiteApp').addEventListener('click', function () { vibrate(8); pickSiteApp(); });
    $('#btnClearSiteApp').addEventListener('click', function () {
      draftApp = { id: '', name: '' }; renderSiteApp(); vibrate(8);
    });
    $('#btnSaveNewSite').addEventListener('click', saveNewSite);
    $('#newSite').addEventListener('keydown', function (e) { if (e.key === 'Enter') saveNewSite(); });
    $('#newSiteName').addEventListener('keydown', function (e) { if (e.key === 'Enter') saveNewSite(); });
    $('#btnTrash').addEventListener('click', openTrash);
    $('#trashList').addEventListener('click', function (e) {
      var b = e.target.closest('[data-restore]'); if (!b) return;
      doRestoreSite(b.getAttribute('data-restore'));
    });
    $('#btnClearTrash').addEventListener('click', clearTrashNow);
    $('#btnAntiSage').addEventListener('click', openSage);
    $('#btnSageOk').addEventListener('click', doSage);
    $('#btnSageBack').addEventListener('click', function () {
      setSageView(false);
      renderTrash();
      vibrate(8);
    });
    $('#sageInput').addEventListener('keydown', function (e) { if (e.key === 'Enter') doSage(); });
    (function () {
      var listEl = $('#sitePageList');
      function baseOf(row) {
        return row.classList.contains('open') ? -76 : (row.classList.contains('open-right') ? 76 : 0);
      }
      function closeOthers(row) {
        $$('#sitePageList .site-row').forEach(function (r) {
          if (r !== row) { r.classList.remove('open'); r.classList.remove('open-right'); }
        });
      }
      listEl.addEventListener('pointerdown', function (e) {
        if (e.target.closest('.site-del') || e.target.closest('.site-edit') || e.target.closest('.site-app-btn')) return;
        var row = e.target.closest('.site-row'); if (!row) return;
        swipe.el = row; swipe.startX = e.clientX; swipe.startY = e.clientY;
        swipe.base = baseOf(row);
        swipe.dx = swipe.base; swipe.horiz = false; swipe.moved = false; swipe.again = false;
      });
      window.addEventListener('pointermove', function (e) {
        if (!swipe.el) return;
        var dx = e.clientX - swipe.startX, dy = e.clientY - swipe.startY;
        if (!swipe.horiz) {
          if (Math.abs(dx) < 8) return;
          // 方向锁：纵向位移更大时放弃这次滑动，避免和页面滚动/点击抢手势
          if (Math.abs(dy) > Math.abs(dx)) { swipe.el = null; return; }
          swipe.horiz = true; swipe.el.classList.add('dragging');
        }
        swipe.moved = true;
        if (swipe.base < 0 && dx < -26) swipe.again = true;
        var lo = swipe.base > 0 ? 0 : -98;
        var hi = swipe.base < 0 ? 0 : 98;
        swipe.dx = Math.max(lo, Math.min(hi, swipe.base + dx));
        swipe.el.style.transform = 'translateX(' + swipe.dx + 'px)';
      });
      function endSwipe(e) {
        if (!swipe.el) return;
        var row = swipe.el; var horizontal = swipe.horiz;
        row.classList.remove('dragging');
        row.style.transform = '';
        swipe.el = null;
        if (!horizontal) return;
        skipSiteClick = true;
        setTimeout(function () { skipSiteClick = false; }, 80);
        if (swipe.again) { row.classList.remove('open'); row.classList.remove('open-right'); doDeleteSite(row.getAttribute('data-site')); return; }
        if (swipe.dx <= -40) {
          closeOthers(row); row.classList.remove('open-right'); row.classList.add('open');
        } else if (swipe.dx >= 40) {
          closeOthers(row); row.classList.remove('open'); row.classList.add('open-right');
        } else {
          row.classList.remove('open'); row.classList.remove('open-right');
        }
        vibrate(8);
      }
      window.addEventListener('pointerup', endSwipe);
      window.addEventListener('pointercancel', endSwipe);
      listEl.addEventListener('click', function (e) {
        var del = e.target.closest('.site-del');
        if (del) { doDeleteSite(del.getAttribute('data-del')); return; }
        var appBtn = e.target.closest('.site-app-btn');
        if (appBtn) { launchSiteApp(appBtn.getAttribute('data-app-site')); return; }
        var ed = e.target.closest('.site-edit');
        if (ed) {
          var item = ed.closest('.site-item');
          if (item) $$('.site-row', item).forEach(function (r) { r.classList.remove('open'); r.classList.remove('open-right'); });
          openEditSite(ed.getAttribute('data-edit'));
          return;
        }
        var row = e.target.closest('.site-row'); if (!row) return;
        if (skipSiteClick) { skipSiteClick = false; return; }
        if (row.classList.contains('open') || row.classList.contains('open-right')) {
          row.classList.remove('open'); row.classList.remove('open-right');
          return;
        }
        openSite(row.getAttribute('data-site'));
      });
    })();
    $('#dayList').addEventListener('click', function (e) {
      var item = e.target.closest('.log-item'); if (!item) return;
      var lid = item.getAttribute('data-id');
      for (var i = 0; i < DB.entries.length; i++) {
        if (DB.entries[i].id === lid) { closeOv('ovDay'); vibrate(10); showResult(i, false, 0, true); break; }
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
    $('#rowGender').addEventListener('click', function () {
      askInput('性别', '男 / 女 / 其他 / 保密', DB.profile.gender || '', { kicker: 'GENDER', max: 6 }, function (v) {
        var g = (v || '').trim();
        if (g && ['男', '女', '其他', '保密'].indexOf(g) < 0) { toast('可填：男 / 女 / 其他 / 保密'); return; }
        DB.profile.gender = g; save(); renderMe(); toast(g ? '已更新性别' : '已清除性别');
      });
    });
    $('#rowPass').addEventListener('click', changePass);
    $('#rowSkins').addEventListener('click', function () { vibrate(10); openSkins(); });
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
    $('#swBio').addEventListener('change', function () {
      DB.profile.bio = this.checked; save();
      if (this.checked && !bioAvailable()) toast('当前设备未录入指纹或人脸');
      renderMe();
    });
    $('#btnExport').addEventListener('click', openExport);
    $('#btnDisclaimer').addEventListener('click', openDisclaimer);
    $('#btnTripYes').addEventListener('click', function () {
      var site = tripSite; tripSite = '';
      clearPendingTrip();
      vibrate(16);
      hideOvInstant('ovTrip');
      openRecord(site);
    });
    $('#btnTripNo').addEventListener('click', function () {
      tripSite = '';
      clearPendingTrip();
      closeOv('ovTrip');
      vibrate(10);
    });
    $('#btnTripClose').addEventListener('click', function () {
      tripSite = '';
      clearPendingTrip();
      closeOv('ovTrip');
    });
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
    if (open) {
      if (open.id === 'ovTrip') { tripSite = ''; clearPendingTrip(); }
      open.classList.remove('show');
      return 'handled';
    }
    if (locked || !$('#scrOnboard').classList.contains('hidden')) return 'exit';
    if (tab !== 'home') { switchTab('home'); return 'handled'; }
    return 'exit';
  };
  document.addEventListener('visibilitychange', function () {
    if (document.hidden) { if (DB && DB.onboarded && !locked) pendingLock = true; }
    else if (pendingLock) { pendingLock = false; if (DB && DB.onboarded) lockNow(); }
    else if (pendingJump) { resumePendingJump(); }
  });
  window.addEventListener('pageshow', function (e) {
    if (e.persisted) setTimeout(function () { if (!locked && !pendingLock) checkPendingTrip(); }, 320);
  });
  window.__deerlyReturnFromWeb = function (site, ms) {
    if (site) savePendingTrip(normSite(site), ms);
    checkPendingTrip();
    setTimeout(checkPendingTrip, 380);
  };

  function seedDemo() {
    var d = defaultDB();
    d.onboarded = true; d.profile.name = '阿哲'; d.profile.age = 26; d.profile.pass = hash('1234'); d.profile.shell = true;
    d.stardust = 320; d.owned = ['moss', 'aurora']; d.skin = 'moss';
    var now = Date.now(), H = 3600000, D = 86400000;
    var demoArt = function (i) {
      var colors = [['#FFD27A', '#0D6349', '#052E23'], ['#FF8FA1', '#9D2442', '#2B0C18'], ['#8ED8FF', '#3157B8', '#101B45'], ['#D7B7FF', '#6D3BD1', '#24113F']];
      var c = colors[i % colors.length];
      var svg = '<svg xmlns="http://www.w3.org/2000/svg" width="480" height="480" viewBox="0 0 480 480">' +
        '<defs><linearGradient id="g" x1="0" y1="0" x2="1" y2="1"><stop stop-color="' + c[0] + '"/><stop offset=".52" stop-color="' + c[1] + '"/><stop offset="1" stop-color="' + c[2] + '"/></linearGradient></defs>' +
        '<rect width="480" height="480" fill="url(#g)"/><circle cx="370" cy="104" r="54" fill="#fff" opacity=".18"/>' +
        '<path d="M0 372L152 222l112 126 84-92 132 130v94H0z" fill="#000" opacity=".18"/>' +
        '<text x="42" y="86" fill="#fff" opacity=".82" font-family="sans-serif" font-size="18" letter-spacing="5">DEERLY MEMORY</text>' +
        '<text x="42" y="420" fill="#fff" font-family="serif" font-size="72" font-weight="700">鹿</text></svg>';
      return 'data:image/svg+xml;charset=utf-8,' + encodeURIComponent(svg);
    };
    var samples = [
      { ts: now - 12 * D - 3 * H, dur: 30, mood: 3, tags: ['熬夜'], note: '加班到十一点，本来只想放松，结果又刷到两点。下次先洗澡。', site: 'night.example', dest: '梦乡', gate: '被窝', seat: '2A' },
      { ts: now - 9 * D - 2 * H, dur: 15, mood: 4, tags: ['解压'], note: '开完那个会之后只想放松一下，有用。', site: 'video.example', dest: '云层之上', gate: '沙发', seat: '3C' },
      { ts: now - 6 * D - 1.2 * H, dur: 30, mood: 5, tags: ['睡前'], note: '早睡成功的前一晚，心情意外地好。', site: 'night.example', dest: '热水澡', gate: '床尾', seat: '1A' },
      { ts: now - 4 * D - 0.4 * H, dur: 45, mood: 2, tags: ['无聊', '熬夜'], note: '有点空虚。不是身体的问题，可能是想找人说说话。', site: 'story.example', dest: '月亮背面', gate: '窗边', seat: '4A' },
      { ts: now - 2 * D - 0.2 * H, dur: 15, mood: 4, tags: ['解压'], note: '', site: '', dest: '软沙发', gate: '地毯', seat: '2F' },
      { ts: now - 1 * D - 0.9 * H, dur: 30, mood: 4, tags: ['睡前'], note: '今天很稳，记一笔就去睡。', site: 'video.example', dest: '棉花云', gate: '被窝', seat: '5B' }
    ];
    samples[0].img = demoArt(0); samples[2].img = demoArt(1); samples[4].img = demoArt(2); samples[5].img = demoArt(3);
    samples.forEach(function (s, i) {
      d.entries.push({ id: 'demo' + i, ts: s.ts, dur: s.dur, mood: s.mood, tags: s.tags, note: s.note, site: s.site || '', img: s.img || '', dest: s.dest, gate: s.gate, seat: s.seat, hideTime: false });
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
    applyTheme(DB.skin || 'moss');
    buildCalcPad();
    buildPinPad($('#lockPad'), onLockPinKey);
    bindEvents();
    bindKeyboardAvoid();

    var h = (location.hash || '').replace('#', '');
    if (h.indexOf('demo') === 0) {
      seedDemo();
      if (h === 'demo-owner') {  }
      unlock();
      var sub = h.split('-')[1] || '';
      if (sub === 'sites' || sub === 'log' || sub === 'me') switchTab(sub);
      else if (sub === 'skins') { setTimeout(openSkins, 60); }
      else if (sub === 'rec') { setTimeout(openRecord, 60); }
      else if (sub === 'report') { setTimeout(openReport, 60); }
      else if (sub === 'growth') { setTimeout(openGrowth, 60); }
      else if (sub === 'gallery') { setTimeout(openGallery, 60); }
      else if (sub === 'destinations') { setTimeout(openDestinations, 60); }
      else if (sub === 'challenges') { setTimeout(openChallenges, 60); }
      else if (sub === 'calc') { setTimeout(function () { lockNow(true); }, 60); }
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
