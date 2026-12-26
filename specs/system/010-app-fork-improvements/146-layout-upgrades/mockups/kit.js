// Drawing parts for the mock-ups: the app frame, its rows and its small controls.
const paths = {
  mic:'M8 2a2 2 0 0 1 2 2v4a2 2 0 0 1-4 0V4a2 2 0 0 1 2-2zM4 8a4 4 0 0 0 8 0M8 12v2', search:'M7 12A5 5 0 1 0 7 2a5 5 0 0 0 0 10zM11 11l3 3',
  people:'M6 8a2.5 2.5 0 1 0 0-5 2.5 2.5 0 0 0 0 5zM2 13c0-2 2-3.5 4-3.5S10 11 10 13M11 4a2 2 0 0 1 0 4M12 10c1.300 .4 2 1.500 2 3', folder:'M2 4h4l1.500 2H14v7H2z',
  doc:'M4 2h6l2.500 2.500V14H4zM6 7h4M6 10h4', book:'M3 3h9v10H4.500A1.500 1.500 0 0 1 3 11.500zM5 3v8', wave:'M2 7v2M5 4v8M8 6v4M11 3v10M14 7v2', chart:'M2 14h12M4 14V9M8 14V4M12 14V7',
  chat:'M2 3h12v8H7l-3 3v-3H2z', term:'M2 3h12v10H2zM4.500 6l2 2-2 2M8.500 10h3', gear:'M8 10.500a2.500 2.500 0 1 0 0-5 2.500 2.500 0 0 0 0 5zM8 2v2M8 12v2M2 8h2M12 8h2M3.800 3.800l1.400 1.400M10.800 10.800l1.400 1.400M12.200 3.800l-1.400 1.400M5.200 10.800l-1.400 1.400',
  right:'M6 3l5 5-5 5', down:'M3 6l5 5 5-5', left:'M10 3L5 8l5 5', plus:'M8 3v10M3 8h10', check:'M3 8.500l3 3 7-7', cal:'M2.500 4h11v9.500h-11zM2.500 7h11M5 2.500v3M11 2.500v3', clock:'M8 14A6 6 0 1 0 8 2a6 6 0 0 0 0 12zM8 5v3l2 1.500',
  play:'M5 3l8 5-8 5z', pause:'M5 3v10M11 3v10', copy:'M5 5h8v8H5zM3 11V3h8', pin:'M8 14s4-4 4-7.500a4 4 0 0 0-8 0C4 10 8 14 8 14z', grid:'M3 3h4v4H3zM9 3h4v4H9zM3 9h4v4H3zM9 9h4v4H9z', list:'M3 4h10M3 8h10M3 12h10', drag:'M6 4h.01M10 4h.01M6 8h.01M10 8h.01M6 12h.01M10 12h.01', x:'M4 4l8 8M12 4l-8 8', pen:'M3 13l1-3 7-7 2 2-7 7z', lock:'M4 7h8v6H4zM5.500 7V5a2.500 2.500 0 0 1 5 0v2', star:'M8 2l1.800 3.900 4.200.5-3.100 2.900.8 4.200L8 11.400 4.300 13.500l.8-4.200L2 6.400l4.200-.5z', bell:'M4 11V7a4 4 0 0 1 8 0v4l1 1H3zM7 14h2', back:'M13 8H3M7 4L3 8l4 4'
};
const I = (n, s = 14) => `<svg class="i" width="${s}" height="${s}" viewBox="0 0 16 16" aria-hidden="true"><path d="${paths[n] || paths.doc}"/></svg>`;
const d = (c, h = '', s = '') => `<div class="${c}"${s ? ` style="${s}"` : ''}>${h}</div>`;
const s = (c, h, st = '') => `<span class="${c}"${st ? ` style="${st}"` : ''}>${h}</span>`;
const each = (a, f) => a.map(f).join('');
const G = '<i class="g"></i>';
const key = t => s('key', t);
const btn = (t, i, c = '') => s('btn ' + c, (i ? I(i, 13) : '') + t);
const tag = (t, c = '') => s('tag ' + c, t);
const chip = (t, on) => s('chip' + (on ? ' on' : ''), t);
const av = (n, z = 20) => s('av', n, `width:${z}px;height:${z}px;font-size:${Math.max(8, z * .4)}px`);
const faces = l => s('faces', l.map(n => av(n)).join(''));
const bar = (p, c = '') => `<i class="bar ${c}"><b style="width:${p}%"></b></i>`;
const pane = (w, h, c = '') => d('pane ' + c, h, w ? `width:${w}px;flex:none` : 'flex:1');
const H = (t, r = '') => d('hd', s('', t) + G + r);
const sec = (t, r = '') => d('sec', s('', t) + G + r);
const box = (on) => s('box' + (on ? ' on' : ''), on ? I('check', 10) : '');
const task = (t, who, on, due = '') => d('row task', box(on) + s('g' + (on ? ' done' : ''), t) + (due ? s('t3', due) : '') + (who ? av(who, 18) : ''));
const sw = on => s('sw' + (on ? ' on' : ''), '<b></b>');
const field = (t, i = 'search') => d('field', I(i, 13) + s('g t3', t));
const wave = (n, w = 3, played = 0, seed = 3) => s('wv', Array.from({ length: n }, (_, k) => `<b class="${k < played ? 'p' : ''}" style="width:${w}px;height:${20 + Math.abs(Math.sin(k * 1.700 + seed) * Math.cos(k * .43 + seed)) * 80}%"></b>`).join(''));
const nav = [['Library'], ['Meetings', 'people', '8'], ['Client projects', 'folder', '4', 1], ['Templates', 'doc'], ['People', 'people'], ['Dictionary', 'book', '6'], ['Capture'], ['Dictations', 'wave', '8'], ['Insights', 'chart'], ['App'], ['Chat', 'chat'], ['Terminal', 'term']];
const side = a => d('side', d('logo', '<i></i>Transcriber') + d('start', I('mic', 13) + 'Start meeting' + G + key('⌘N')) + d('nv', I('search', 13) + 'Search' + G + key('⌘F')) +
  each(nav, n => n.length < 2 ? d('ns', n[0]) : d('nv' + (n[0] === a ? ' on' : ''), I(n[1], 13) + n[0] + G + s('t4', n[2] || ''), n[3] ? 'padding-left:26px' : '')) + G + d('nv foot' + (a === 'Settings' ? ' on' : ''), I('gear', 13) + 'Settings'));
// The whole window: sidebar, action bar and the body of one page.
const app = (active, title, actions, body) => d('m', side(active) + d('main', d('abar', s('b', title) + G + actions.map(a => s('act', a[0] + (a[1] ? key(a[1]) : ''))).join('<i class="vr"></i>')) + d('body', body)));
const std = [['Open meeting', '↵'], ['Actions', '⌘K']], pageActs = [['Copy notes', '⇧⌘C'], ['Ask', '⌘J'], ['Actions', '⌘K']];
// Invented meetings. Thursday 10 December 2026 is today.
const M = [
  { t: 'Halvik launch standup', d: 'Today', h: '11:03', l: '24m', f: 'Unfiled', p: ['AQ', 'JV'], x: 'The store page copy is ready, the screenshots follow tomorrow.', n: 2 },
  { t: 'Zorvane quarterly planning', d: 'Today', h: '9:53', l: '25m', f: 'Client projects', p: ['AQ', 'JV', 'SO'], x: 'The team ships the beta on Friday and collects feedback for two weeks.', n: 1 },
  { t: 'Quillet design review', d: '09.12.2026', h: '9:53', l: '30m', f: 'Unfiled', p: ['SO', 'JV'], x: 'The second layout wins, the header gets one line less.', n: 3 },
  { t: 'Vantor budget review', d: '09.12.2026', h: '14:00', l: '41m', f: 'Client projects', p: ['AQ'], x: 'Travel stays under the limit, the tool budget moves to January.', n: 0 },
  { t: 'Brennix Labs onboarding', d: '08.12.2026', h: '10:30', l: '35m', f: 'Client projects', p: ['JV', 'SO'], x: 'Accounts are ready, the first training is next Tuesday.', n: 2 },
  { t: 'Telodo roadmap sync', d: '07.12.2026', h: '16:45', l: '40m', f: 'Unfiled', p: ['AQ', 'SO'], x: 'Search comes before sharing, export waits for spring.', n: 1 },
  { t: 'Fen-Karu launch retro', d: '04.12.2026', h: '15:15', l: '45m', f: 'Client projects', p: ['AQ', 'JV', 'SO'], x: 'The launch was calm, the handover came too late.', n: 0 },
  { t: 'Silparth hiring loop', d: '03.12.2026', h: '11:00', l: '50m', f: 'Unfiled', p: ['JV'], x: 'Two people go on to the next round.', n: 1 }
];
const row = (m, on, x = '') => d('row mt' + (on ? ' on' : ''), I('wave', 14) + d('g two', s('b', m.t) + s('t3', m.f)) + x);
const lines = [['00:05', 'AQ', 'Avery', 'Thanks for joining. The goal today is to agree on the beta date.'], ['00:14', 'JV', 'Jordan', 'Friday works if the export path stays as it is.'], ['00:31', 'AQ', 'Avery', 'Then we keep it until the migration finishes.'], ['00:48', 'SO', 'Sam', 'I will draft the release note and send it around.'], ['01:02', 'AQ', 'Avery', 'Great. Who checks the dictionary import on a clean install?'], ['01:15', 'JV', 'Jordan', 'I can take that one, I still have a clean machine from last week.'], ['01:29', 'AQ', 'Avery', 'Perfect. Anything else before we close?'], ['01:36', 'SO', 'Sam', 'Only that the partner list needs a final check.']];
const mhead = (r = '') => d('mhead', d('g two', s('h1', 'Zorvane quarterly planning') + s('t3', '10.12.2026 9:53 &nbsp;·&nbsp; 25 min &nbsp;·&nbsp; Client projects')) + (r || faces(['AQ', 'JV', 'SO'])));
const tabs = (a, l = ['Notes', 'Transcript'], r = '') => d('tabs', each(l, x => s(x === a ? 'on' : '', x)) + G + r);
