// Round 3. Shared by all drawings: new icons and one calendar, so every page shows the same week.
const R3 = {};
Object.assign(paths, {
  up: 'M8 13V3M3.500 7.500L8 3l4.500 4.500', clip: 'M12.500 7.500l-5 5a3 3 0 0 1-4.200-4.200l5.500-5.500a2 2 0 0 1 2.800 2.800l-5.400 5.400a.9.9 0 0 1-1.300-1.300l4.600-4.600',
  spark: 'M8 2l1.400 4.600L14 8l-4.600 1.400L8 14l-1.400-4.600L2 8l4.600-1.400z', more: 'M3.500 8h.01M8 8h.01M12.500 8h.01', retry: 'M13 8a5 5 0 1 1-1.600-3.700M13 2.500v3h-3',
  open: 'M9 3h4v4M13 3L7.500 8.500M7 4H3v9h9V9', slide: 'M2 5h7M13 5h1M11 3.200v3.600M2 11h2M8 11h6M6 9.200v3.600', stop: 'M4.500 4.500h7v7h-7z', quote: 'M3 9h3.500v3.500H3zM3 9c0-3 1-4.500 3-5.500M9.500 9H13v3.500H9.500zM9.500 9c0-3 1-4.500 3-5.500'
});
// Thursday 10 December 2026, 13:35, is now. Weeks start on Monday. Week 50 is 7 to 13 December.
// day = day of December (30 = 30 November is written as 0), at = start in hours, len = minutes, rec = recorded, else it is still to come.
const CAL = [
  { day: 1, at: 13, len: 30, t: 'Quillet weekly sync', p: ['SO', 'JV', 'AQ'], rec: 1 },
  { day: 3, at: 11, len: 50, t: 'Silparth hiring loop', p: ['JV'], rec: 1 },
  { day: 4, at: 15.25, len: 45, t: 'Fen-Karu launch retro', p: ['AQ', 'JV', 'SO'], rec: 1 },
  { day: 7, at: 16.75, len: 40, t: 'Telodo roadmap sync', p: ['AQ', 'SO'], rec: 1 },
  { day: 8, at: 10.5, len: 35, t: 'Brennix Labs onboarding', p: ['JV', 'SO'], rec: 1 },
  { day: 9, at: 9.883, len: 30, t: 'Quillet design review', p: ['SO', 'JV'], rec: 1 },
  { day: 9, at: 14, len: 41, t: 'Vantor budget review', p: ['AQ'], rec: 1 },
  { day: 10, at: 9.883, len: 25, t: 'Zorvane quarterly planning', p: ['AQ', 'JV', 'SO'], rec: 1 },
  { day: 10, at: 11.05, len: 24, t: 'Halvik launch standup', p: ['AQ', 'JV'], rec: 1 },
  { day: 10, at: 14, len: 30, t: 'Quillet weekly sync', p: ['SO', 'JV', 'AQ'] },
  { day: 10, at: 16, len: 45, t: 'Silparth hiring loop', p: ['JV'] },
  { day: 10, at: 17, len: 45, t: 'Telodo roadmap sync', p: ['AQ', 'SO'] },
  { day: 11, at: 10, len: 60, t: 'Brennix Labs training', p: ['JV', 'SO'] },
  { day: 11, at: 15, len: 30, t: 'Beta release check', p: ['AQ', 'JV'] },
  { day: 14, at: 11, len: 30, t: 'Halvik launch standup', p: ['AQ', 'JV'] },
  { day: 15, at: 10, len: 60, t: 'Brennix Labs training', p: ['JV', 'SO'] },
  { day: 15, at: 13, len: 30, t: 'Quillet weekly sync', p: ['SO', 'JV', 'AQ'] },
  { day: 17, at: 14, len: 45, t: 'Vantor budget review', p: ['AQ'] },
  { day: 18, at: 15, len: 30, t: 'Beta feedback round', p: ['AQ', 'SO'] },
  { day: 21, at: 16.75, len: 40, t: 'Telodo roadmap sync', p: ['AQ', 'SO'] },
  { day: 22, at: 10, len: 45, t: 'Year in review', p: ['AQ', 'JV', 'SO'] }
];
const clk = h => Math.floor(h) + ':' + String(Math.round(h % 1 * 60)).padStart(2, '0');
{
  const NOW = 13 + 35 / 60, T0 = 9, SPAN = 9;
  const pc = h => ((h - T0) / SPAN * 100).toFixed(3) + '%';
  const TODAY = CAL.filter(m => m.day === 10);
  // The one meeting of last week that M lacks, so counts agree with CAL.
  const QW = { t: 'Quillet weekly sync', d: '01.12.2026', h: '13:00', l: '30m', f: 'Unfiled', p: ['SO', 'JV', 'AQ'], x: 'The beta list is complete, one bug moves to next week.', n: 0 };
  const ALL = [...M, QW];
  const hours = [9, 10, 11, 12, 13, 14, 15, 16, 17, 18];
  const chev = up => `<span class="mt-fold${up ? ' mt-flip' : ''}">${I('down', 12)}</span>`;
  const head = (right, up) => d('mt-head', s('h2', 'Today') + s('t3', 'Thursday, 10 December') + s('t2 mt-count', '2 recorded · 3 to come') + G + right + chev(up));

  // The day timeline: every meeting at its true start and length, its name under it.
  const band = () => d('mt-band', head(s('t3', 'Press a meeting to read it below'), 1) + d('mt-track',
    each(hours, h => `<i class="mt-grid" style="left:${pc(h)}"></i><span class="mt-hour num${h === 18 ? ' mt-last' : ''}" style="left:${pc(h)}">${h}:00</span>`) +
    each(TODAY, (m, i) => {
      const next = TODAY[i + 1] ? TODAY[i + 1].at : 18, on = i === 0, up = m.at > NOW, nx = up && i === 2;
      return d('mt-ev' + (on ? ' on' : '') + (up ? ' mt-soon' : '') + (nx ? ' nx' : ''),
        d('mt-slot', `<i class="mt-blk" style="width:${(m.len / 60 / (next - m.at) * 100).toFixed(2)}%"></i>` + (nx ? btn('Join', 'mic', 'pri mt-join') : '')) +
        d('mt-name', m.t) + d('mt-time num', clk(m.at) + ' · ' + (nx ? 'in 25 min' : m.len + 'm')),
        `left:${pc(m.at)};width:${((next - m.at) / SPAN * 100).toFixed(3)}%`);
    }) +
    `<i class="mt-now" style="left:${pc(NOW)}"></i><span class="mt-nowt num" style="left:${pc(NOW)}">13:35</span>`));
  const folded = () => d('mt-band folded', head(s('t3', 'Next') + s('b', 'Quillet weekly sync') + s('t2 num', '14:00, in 25 min') + btn('Join', 'mic', 'pri'), 0));

  const bar3 = (a, three) => d('r mt-bar', gf(field('Search meetings and folders…')) + s('t3', '37 meetings') + seg([['Desk', 'list'], ['Cards', 'grid']].concat(three ? [['Timeline', 'clock']] : []), a));
  const lrow = (m, on) => d('row' + (on ? ' on' : ''), d('g two', s('b', m.t) + s('t3 num', m.d + ' ' + m.h + ' · ' + m.l)) + (m.n ? tag(m.n) : ''));
  const reading = () => pane(0, d('r', d('g two', s('h1', M[1].t) + s('t3', '10.12.2026 9:53 · 25 min · Client projects')) + faces(M[1].p), 'margin-bottom:12px') +
    d('read', M[1].x + ' The export path stays until the migration is over and the partner list gets one last check.') + d('h2', 'Decisions', 'margin-top:16px') +
    '<ul class="read"><li>Ship to the design partners first.</li><li>Keep the old export path until the migration finishes.</li></ul>' + d('h2', 'Action items', 'margin:16px 0 4px') +
    d('rule', task('Draft the release note', 'SO', 0, '11.12.2026') + task('Check the dictionary import', 'JV', 1) + task('Final check of the partner list', 'AQ', 0)), 'pad');
  const desk = (top, three) => app('Meetings', 'All meetings', std, d('main', top + bar3('Desk', three) +
    d('body', pane(292, each(ALL, (m, i) => (i === 0 ? sec('Today') : i === 2 ? sec('Earlier') : '') + lrow(m, i === 1))) + reading())));
  const wk = (m, on) => d('card' + (on ? ' on' : ''), d('r t3 num', m.d + ' ' + m.h + G + m.l) + d('h2 cut', m.t, 'margin:4px 0') + d('t2 mt-sum', m.x) + d('r', faces(m.p) + G + (m.n ? tag(m.n + ' open') : s('t3', 'All done')), 'margin-top:8px'));
  const cards = top => app('Meetings', 'All meetings', std, d('main', top + bar3('Cards') + d('mt-cards',
    H('This week', s('t3', '6 meetings · 3h 15m')) + d('cards', each(M.slice(0, 6), (m, i) => wk(m, i === 1))) +
    d('mt-wk', H('Last week', s('t3', '3 meetings · 2h 5m'))) + d('cards', each(ALL.slice(6), m => wk(m))))));

  // Timeline view: a day per row, the same hours across every row.
  const W = 610, x = h => (h - T0) / SPAN * W;
  const WIDE = { 'Zorvane quarterly planning': 148, 'Halvik launch standup': 122, 'Quillet weekly sync': 108, 'Silparth hiring loop': 106, 'Telodo roadmap sync': 114, 'Brennix Labs training': 118, 'Beta release check': 104, 'Quillet design review': 116, 'Vantor budget review': 112, 'Brennix Labs onboarding': 138, 'Fen-Karu launch retro': 120 };
  // Each title stands right of its block, or left of it near the end of the day. A day that is full gets a second line.
  const place = evs => {
    const lanes = [];
    const out = evs.map(m => {
      const a = x(m.at), b = x(m.at + m.len / 60), nx = m.day === 10 && m.at === 14, t = WIDE[m.t] + (nx ? 50 : 0);
      const tries = [['r', a, b + 6 + t], ['l', a - 6 - t, b]];
      for (let l = 0; ; l++) {
        lanes[l] = lanes[l] || [];
        const f = tries.find(c => c[1] >= 0 && c[2] <= W + 4 && lanes[l].every(o => c[2] + 6 <= o[0] || c[1] >= o[1] + 6));
        if (f) { lanes[l].push([f[1], f[2]]); return { m, l, side: f[0], a, b, nx }; }
      }
    });
    return [out, lanes.length];
  };
  const DOW = d0 => ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][((d0 - 7) % 7 + 7) % 7];
  const date = n => n === 0 ? '30.11.' : String(n).padStart(2, '0') + '.12.';
  const grid = each(hours, h => `<i class="mt-grid" style="left:${x(h).toFixed(1)}px"></i>`);
  const dayRow = (n, sel) => {
    const evs = CAL.filter(m => m.day === n), name = n === 10 ? 'Today' : DOW(n);
    if (!evs.length) return d('mt-empty', s('mt-day num', name + ' ' + date(n)) + '<i></i>');
    const [ev, k] = place(evs);
    return d('mt-row' + (n === 10 ? ' today' : ''), s('mt-day num', s(n === 10 ? 'b' : 't2', name) + s('t3', date(n))) +
      d('mt-lane', (sel && sel[4] ? `<i class="mt-col" style="left:${x(sel[2]).toFixed(1)}px;width:${(x(sel[2] + sel[3] / 60) - x(sel[2])).toFixed(1)}px"></i>` : '') + grid + each(ev, e => {
        const on = sel && sel[0] === n && sel[1] === e.m.t, up = n > 10 || (n === 10 && e.m.at > NOW);
        const c = (on ? ' on' : '') + (up ? ' mt-soon' : '') + (e.nx ? ' nx' : ''), top = 6 + e.l * 22;
        return `<i class="mt-b${c}" style="left:${e.a.toFixed(1)}px;width:${(e.b - e.a).toFixed(1)}px;top:${top}px"></i>` +
          `<span class="mt-t${c}" style="top:${top}px;${e.side === 'r' ? `left:${(e.b + 6).toFixed(1)}px` : `right:${(W - e.a + 6).toFixed(1)}px`}">${e.m.t}${e.nx ? btn('Join', '', 'pri mt-join') : ''}</span>`;
      }) + (n === 10 ? `<i class="mt-now" style="left:${x(NOW).toFixed(1)}px"></i>` : ''), `height:${k * 22 + 12}px`));
  };
  const axis = sel => d('mt-row mt-axis', s('mt-day t3', 'Hours') + d('mt-lane', each(hours, h => `<span class="mt-hour num${h === 18 ? ' mt-last' : ''}" style="left:${x(h).toFixed(1)}px">${h}:00</span>`) +
    (sel ? `<span class="mt-range num" style="left:${x(sel[2]).toFixed(1)}px;width:${(x(sel[2] + sel[3] / 60) - x(sel[2])).toFixed(1)}px"><b>${clk(sel[2])} to ${clk(sel[2] + sel[3] / 60)}</b></span>` : '') +
    `<span class="mt-nowt num" style="left:${x(NOW).toFixed(1)}px">13:35</span>`));
  const week = (name, meta) => d('mt-week', s('b', name) + s('t3', meta));
  const view = (sel, preview) => app('Meetings', 'All meetings', std, d('main', d('mt-top', bar3('Timeline', 1)) + d('body mt-body', pane(0, axis(sel[4] ? sel : 0) +
    week('This week', 'Week 50 · 6 recorded, 3h 15m · 5 to come') + each([13, 12, 11, 10, 9, 8, 7], n => dayRow(n, sel)) +
    week('Last week', 'Week 49 · 3 recorded, 2h 5m') + each([6, 5, 4, 3, 2, 1, 0], n => dayRow(n, sel)), 'mt-tl') + preview)));
  const side = (m, date, decisions, tasks) => pane(224, d('h1', m.t) + d('t3 num', date, 'margin:4px 0 2px') + d('t3', m.f, 'margin-bottom:10px') + faces(m.p) +
    d('read', m.x, 'margin-top:12px') + d('h2', 'Decisions', 'margin-top:16px') + '<ul class="mt-ul">' + each(decisions, t => `<li>${t}</li>`) + '</ul>' +
    d('h2', 'Action items', 'margin:16px 0 2px') + tasks + G + d('r', btn('Open meeting', 'open', 'pri')), 'deep mt-side');

  R3['meetings'] = [
    { n: 'The day timeline over both views', rec: 1,
      w: 'It brings the timeline back where you look first and both views stay as you know them.',
      c: 'A real timeline of today stands over Desk and over Cards, with hours 9:00 to 18:00 and each meeting at its true start and length with its name. Press a block and that meeting is chosen below, the next one has Join and the now line stands at 13:35. The caret folds it to one line that still names the next meeting with its time and Join.',
      l: 'The open timeline takes about 135 points of height, so the list and the cards show less before you scroll. The short meetings are narrow blocks, so their names stand under them.',
      r: [['Airtable timeline', mb('286aa805-8d70-4bcf-b636-7acd6387a630')], ['Untitled UI calendars', 'https://www.untitledui.com/react/components/calendars']],
      s: [
        ['Desk: the chosen block and the chosen row are the same meeting', () => desk(band())],
        ['Cards: the same timeline and the same chosen meeting', () => cards(band())],
        ['Folded to one line, with the next meeting and Join', () => desk(folded())]
      ] },
    { n: 'Timeline as a third view',
      w: 'It suits you if you think in days and want to see two weeks of time at once.',
      c: 'The toggle reads Desk, Cards, Timeline. Timeline shows this week and last week, newest day first, each meeting a named block at its hour and a preview of the chosen one at the right. The day timeline of the first proposal also stands in Desk and Cards here.',
      l: 'In Timeline you see only names until you choose a meeting. The preview is also narrower than the reading area of Desk. A full day needs two or three lines and some names stand left of their block.',
      r: [['Airtable timeline', mb('286aa805-8d70-4bcf-b636-7acd6387a630')], ['Untitled UI calendars', 'https://www.untitledui.com/react/components/calendars'], ['Notion Mail', mb('9d8e58ec-3d37-432d-9af9-76ad8a83fe47')]],
      s: [
        ['Timeline: two weeks, a meeting of today chosen', () => view([10, 'Zorvane quarterly planning'], side(M[1], '10.12.2026 9:53 · 25 min', ['Ship to the design partners first.', 'Keep the old export path for now.'],
          task('Draft the release note', 'SO', 0) + task('Final check of the partner list', 'AQ', 0)))],
        ['An older meeting chosen, its hours marked on the axis', () => view([4, 'Fen-Karu launch retro', 15.25, 45, 1], side(M[6], '04.12.2026 15:15 · 45 min', ['Hand over one week before a launch.'],
          task('Write the handover list', 'JV', 1) + task('Name one owner per page', 'AQ', 1)))]
      ] }
  ];
}
// Today: one header, three views (day, week, month). Recorded = filled, coming = outlined, everywhere.
{
const HR = 54, NOW = 13 + 35 / 60;
const on = day => CAL.filter(e => e.day === day);
const ev = (day, t) => CAL.find(e => e.day === day && e.t === t);
const isNext = e => e.day === 10 && e.at === 14;
const kind = e => (e.rec ? 'td-rec' : 'td-come') + (isNext(e) ? ' td-next' : '');
const k = t => s('td-k', t);

// The header. It has the same height and the same controls in the same places in every view.
const head = (num, title, week, sub, view, away, pick) => d('td-head',
  d('td-tile', s('', 'DEC') + s('num', num)) +
  d('td-titles', d('td-t1', s('td-title' + (pick ? ' open' : ''), title + I('down', 12)) + (week ? tag(week) : '')) + d('td-sub num', sub)) + G +
  s('td-hint', k('←') + k('→')) + d('td-group', s('', I('left', 12)) + s('td-today' + (away ? ' away' : ''), 'Today' + k('T')) + s('', I('right', 12))) +
  d('td-group td-views', each([['Day', 'D'], ['Week', 'W'], ['Month', 'M']], x => s(x[0] === view ? 'on' : '', x[0] + k(x[1])))));

// Day view
const line = (day, now) => d('td-line', on(day).map(e => `<i class="${e.rec ? 'r' : 'c'}" style="left:${(e.at - 8) * 10}%;width:${e.len / 6}%"></i>`).join('') + (now ? `<b style="left:${(now - 8) * 10}%"></b>` : ''));
const grid = (day, chosen, now, sub) => pane(400, d('td-hours', [9, 10, 11, 12, 13, 14, 15, 16, 17, 18].map((h, i) => d('td-hr num', h + ':00', `top:${i * HR}px`)).join('') +
  on(day).map(e => d('td-ev td-dayev ' + kind(e) + (e.t === chosen ? ' on' : ''), d('cut b', e.t) + d('cut t3 num', clk(e.at) + ' · ' + sub(e)), `top:${(e.at - 9) * HR + 1}px;height:${Math.max(36, e.len / 60 * HR - 2)}px`)).join('') +
  (now ? d('td-now', s('num', '13:35'), `top:${(now - 9) * HR}px`) : '')));

const prep = (time, t, p, tasks, last, sel, r = '') => d('card' + (sel ? ' on' : ''), d('r', s('h2 num', time, 'width:44px') + s('h2 g', t) + faces(p) + r, 'margin-bottom:4px') + d('', each(tasks, x => task(x, '')) + d('t3', 'Last time: ' + last, 'padding-top:4px'), 'padding-left:54px'));

const day10 = () => app('Meetings', 'Calendar', [['Join', '⌘T'], ['Actions', '⌘K']], d('main',
  head('10', 'Thursday, 10 December', 'Week 50', '2 recorded · 3 to come · Next at 14:00', 'Day') + line(10, NOW) +
  d('body td-top', grid(10, 'Quillet weekly sync', NOW, e => isNext(e) ? 'in 25 minutes' : e.rec ? e.len + ' min' : e.p.length > 1 ? 'Avery and Sam' : 'Jordan Vale') +
    pane(0, H('Prepare', s('t3', '3 to come · 5 open')) + d('c',
      prep('14:00', 'Quillet weekly sync', ['SO', 'JV', 'AQ'], ['Send the second layout to Jordan', 'Cut one line from the header'], 'The second layout wins.', 1, btn('Join', 'mic', 'pri')) +
      prep('16:00', 'Silparth hiring loop', ['JV'], ['Agree on the questions for round two'], 'Two people go on to the next round.') +
      prep('17:00', 'Telodo roadmap sync', ['AQ', 'SO'], ['Write down why search comes first', 'Ask for the export numbers'], 'Search comes before sharing.')) +
      d('row t3', I('right', 12) + 'Finished today, 2 meetings', 'margin-top:4px')))));

// Week view. Weekend columns are half as wide.
const WD = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const week = sel => d('td-week',
  d('td-wh', s('', '') + [7, 8, 9, 10, 11, 12, 13].map((n, i) => d('td-wd' + (i > 4 ? ' we' : ''), s('t3', WD[i]) + s('td-n num' + (n === 10 ? ' td-disc' : ''), n))).join('')) +
  d('td-wb', d('td-gut', [9, 10, 11, 12, 13, 14, 15, 16, 17, 18].map((h, i) => d('num', h + ':00', `top:${i * HR}px`)).join('') + d('td-nowt num', '13:35', `top:${(NOW - 9) * HR}px`)) +
    [7, 8, 9, 10, 11, 12, 13].map((n, i) => d('td-col' + (i > 4 ? ' we' : '') + (n === 10 ? ' today' : ''), on(n).map(e => {
      const h = Math.max(e.t.length > 24 ? 46 : 32, e.len / 60 * HR - 2);
      return d('td-ev td-wev ' + kind(e) + (e === sel ? ' on' : ''), d('td-two' + (h >= 46 ? ' three' : ''), e.t), `top:${(e.at - 9) * HR + 1}px;height:${h}px`);
    }).join('') + (n === 10 ? d('td-now', '', `top:${(NOW - 9) * HR}px`) : ''))).join('')));
const panel = h => d('td-side', h);
const recSide = () => panel(d('td-when t3 num', 'Wednesday 09.12.2026<br>9:53 · 30 min · Recorded') + d('h1', 'Quillet design review') + faces(['SO', 'JV']) +
  d('td-lab', 'Summary') + d('read', 'The second layout wins, the header gets one line less.') +
  d('td-lab', '3 open') + task('Send the second layout to Jordan', '') + task('Cut one line from the header', '') + task('Check the header in a small window', '') +
  G + d('td-acts', btn('Open meeting', 'open', 'pri') + btn('Play', 'play')));
const comeSide = () => panel(d('td-when t3 num', 'Today, Thursday 10.12.2026<br>14:00 · 30 min · in 25 minutes') + d('h1', 'Quillet weekly sync') + faces(['SO', 'JV', 'AQ']) +
  d('td-lab', 'Still open') + task('Send the second layout to Jordan', '') + task('Cut one line from the header', '') +
  d('td-lab', 'Last time') + d('read', 'The second layout wins.') + G + d('td-acts', btn('Join', 'mic', 'pri')));
const weekHead = pick => head('10', 'December 2026', 'Week 50', '07.12.2026 to 13.12.2026 · 6 recorded · 5 to come', 'Week', 0, pick);
const week50 = () => app('Meetings', 'Calendar', std, d('main', weekHead() + d('body td-top', week(ev(9, 'Quillet design review')) + recSide())));

// Month view: 30 November to 3 January. Day 0 is 30 November, 32 is 1 January.
const dn = n => n === 0 ? 30 : n > 31 ? n - 31 : n;
const month = () => app('Meetings', 'Calendar', [['Open day', '↵'], ['Join', '⌘T'], ['Actions', '⌘K']], d('main',
  head('10', 'December 2026', '', '01.12.2026 to 31.12.2026 · 9 recorded · 12 to come', 'Month') +
  d('body td-top', d('td-month', d('td-mh', WD.map((x, i) => s(i > 4 ? 'we' : '', x)).join('')) +
    [0, 1, 2, 3, 4].map(w => d('td-mr', [0, 1, 2, 3, 4, 5, 6].map(i => {
      const n = w * 7 + i, l = on(n).filter(() => n >= 1 && n <= 31).sort((a, b) => n === 10 ? (a.rec || 0) - (b.rec || 0) : 0), max = 2;
      return d('td-cell' + (i > 4 ? ' we' : '') + (n < 1 || n > 31 ? ' out' : '') + (n === 10 ? ' sel' : ''),
        d('td-cn', s('num' + (n === 10 ? ' td-disc' : ''), dn(n)) + (n === 32 ? s('t4', 'Jan') : '')) +
        each(l.slice(0, max), e => d('td-me ' + kind(e), d('td-two', s('num', clk(e.at)) + ' ' + e.t))) +
        (l.length > max ? d('td-more', (l.length - max) + ' more') : ''));
    }).join(''))).join('')) +
    d('td-side td-list', d('h2', 'Thursday, 10 December') + d('t3 num', '2 recorded · 3 to come', 'margin:2px 0 8px') +
      each(on(10), e => d('td-li ' + kind(e), d('td-lt num', s('', clk(e.at)) + s('t4', e.len + ' min')) + d('g', d('td-two b', e.t) + d('r', faces(e.p) + G + (isNext(e) ? btn('Join', 'mic', 'pri') : ''), 'margin-top:4px'))))))));

// Another day
const day9 = () => app('Meetings', 'Calendar', [['Open meeting', '↵'], ['Back to today', 'T'], ['Actions', '⌘K']], d('main',
  head('9', 'Wednesday, 9 December', 'Week 50', '2 recorded · 1h 11m · Yesterday', 'Day', 1) + line(9) +
  d('body td-top', grid(9, 'Quillet design review', 0, e => e.len + ' min') +
    pane(0, H('Left open', s('t3', '3 tasks from 2 meetings')) + d('c',
      d('card on', d('r', s('h2 num', '9:53', 'width:44px') + s('h2 g', 'Quillet design review') + faces(['SO', 'JV']) + btn('Open', 'open', 'pri'), 'margin-bottom:4px') +
        d('', task('Send the second layout to Jordan', 'SO', 0, '11.12.2026') + task('Cut one line from the header', 'JV') + task('Check the header in a small window', 'SO') + d('t3', 'The second layout wins, the header gets one line less.', 'padding-top:4px'), 'padding-left:54px')) +
      d('card', d('r', s('h2 num', '14:00', 'width:44px') + s('h2 g', 'Vantor budget review') + faces(['AQ']), 'margin-bottom:6px') +
        d('', d('t2', 'Nothing left open.') + d('t3', 'Travel stays under the limit, the tool budget moves to January.', 'padding-top:4px'), 'padding-left:54px')))))));

// The date title is pressed: a small month over the week.
const picker = () => d('td-pick', d('r', s('h2 g', 'December 2026') + s('td-sq', I('left', 12)) + s('td-sq', I('right', 12))) +
  d('td-pr td-ph', s('', 'Wk') + each(['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'], x => s('', x))) +
  [49, 50, 51, 52, 53].map((wk, w) => d('td-pr' + (wk === 50 ? ' cur' : ''), s('t4 num', wk) + [0, 1, 2, 3, 4, 5, 6].map(i => {
    const n = w * 7 + i, out = n < 1 || n > 31, l = out ? [] : on(n);
    return s('td-pd num' + (out ? ' out' : '') + (n === 10 ? ' td-is' : ''), dn(n) + (l.length ? `<i class="${l.some(e => !e.rec) ? 'c' : 'r'}"></i>` : ''));
  }).join(''))).join('') +
  d('td-pf', s('t3', 'Pick a day or week') + G + btn('Today ' + k('T'), '')));
const jump = () => app('Meetings', 'Calendar', [['Go to date', '↵'], ['Close', 'esc']], d('main', weekHead(1) + d('body td-top', week(ev(10, 'Quillet weekly sync')) + comeSide()) + picker()));

R3.today = [{ n: 'Day, week and month', rec: 1,
  c: 'One header stays in place with the date, the arrows, Today and the switch Day, Week, Month. Keys are D, W, M, T and the arrows, and a press on the date title opens a small month to jump anywhere. Recorded meetings are filled and coming ones outlined in all views, and after the last meeting Day still shows what was left open and tomorrow.',
  l: 'The header is taller than the Today band, so the page has a little less height. The title in the action bar reads Calendar instead of Today. Month shows two meetings per day and counts the rest, today the coming ones first, and Week draws very short meetings a bit longer than they are.',
  r: [['Untitled UI calendars', 'https://www.untitledui.com/react/components/calendars'], ['Superhuman calendar', mb('c9d59860-7fb1-4eea-950d-fa98f5b40803')], ['Cron', rf('73dce20e-c1af-4a8b-badb-298e730af21f')], ['ClickUp planner', mb('98725157-dec0-46de-a5d8-3e929a80e05e')]],
  s: [['Day, today: the hours with the prep list beside them', day10], ['Week 50: the chosen meeting has its summary at the right', week50], ['Month December: the chosen day opens a list at the right', month], ['Another day, 9 December: what it left open, Today leads back', day9], ['The date title pressed: jump to any date', jump]] }];
}
{
  // Round 3: only the left panel is new. Editor and example come from the round 2 drawing, untouched.
  const HOV = 3, TOP = 88, STEP = 38; // hovered block, top of the first block, block height plus gap
  const blk = (b, c = '') => d('tp-blk' + c, I('drag', 12) + I(b[1], 12) + s('cut', b[0]));
  const left = (drag, hov) => pane(170,
    d('tp-head', 'Blocks') +
    d('tp-list', each(TB, (b, i) => blk(b, drag && i === 1 ? ' tp-gone' : hov && i === HOV ? ' tp-hov' : ''))) +
    d('tp-lab', 'Filled by the app') + d('tp-tags', tag('title') + tag('date') + tag('people')), 'deep');
  const over = (h, x) => h.replace(/<\/div>$/, x + '</div>');
  // Same sidebar counts as round 2 showed.
  const counts = h => cnt(cnt(cnt(h, 'Meetings', 8, 37), 'Client projects', 4, 14), 'Dictionary', 6, 7);
  const page = (drag, hov) => counts(tpl(drag)).replace(/<div class="pane deep"[\s\S]*?(?=<div class="pane ")/, left(drag, hov));
  const cursor = '<svg class="tp-cur" width="15" height="19" viewBox="0 0 15 19" aria-hidden="true"><path d="M1.5 1.5v13.5l3.600-3.300 2.300 5.600 2.700-1.100-2.300-5.500h5z"/></svg>';
  R3.templates = [{
    n: 'Blocks, editor and live example, tighter blocks', rec: 1,
    c: 'The blocks at the left are now 28 points high instead of 35, with 10 points between them instead of 6. Grip, icon and text are smaller and stand on one centre line. The editor and the example stay as they were.',
    l: 'Nothing is taken away. Each block is a slightly smaller target to press and drag.',
    r: [['Gamma themes', mb('5e75c38f-7b64-45d7-9472-9faeb155a73d')], ['Craft', mb('9f9c1e8e-3d03-4e2f-8292-e7983e6dda4f')]],
    s: [
      ['Editing a template', () => page(0)],
      ['A block is dragged in, and the example shows it', () => over(page(1), d('tp-blk tp-drag', I('drag', 12) + I('check', 12) + s('cut', 'Decisions')))],
      ['The pointer on a block: a short hint says what it writes', () => over(page(0, 1), d('tp-hint', 'Writes the lines worth keeping, word for word, with who said them.', `top:${TOP + HOV * STEP + 14}px`) + cursor)]
    ]
  }];
}
// chat-a: the round 2 chat layout, rebuilt with the parts of Untitled UI in the dark look of the app.
{
  paths.caSlash = 'M4 2.500h8A1.500 1.500 0 0 1 13.500 4v8a1.500 1.500 0 0 1-1.500 1.500H4A1.500 1.500 0 0 1 2.500 12V4A1.500 1.500 0 0 1 4 2.500zM9.500 5.500l-3 5';
  const ic = n => I(n, 14);
  const win = (...a) => cnt(cnt(cnt(app(...a), 'Meetings', 8, 37), 'Client projects', 4, 14), 'Dictionary', 6, 7);
  const chatPage = body => win('Chat', 'Chat', [['New chat', '⌘N'], ['Actions', '⌘K']], body);
  const b = (t, i, c = '') => s('ca-btn ' + c, (i ? ic(i) : '') + (t ? s('', t) : ''));
  const ib = i => s('ca-btn ca-ib', ic(i));
  const group = l => s('ca-group', each(l, x => s('', ic(x[1]) + x[0])));
  const badge = t => s('ca-badge', s('', t) + ic('x'));
  const mark = (n, on) => s('ca-mark num' + (on ? ' on' : ''), n);
  const tie = (word, m) => s('ca-tie', word + m);
  const file = () => s('ca-file', `<svg width="28" height="32" viewBox="0 0 28 32" aria-hidden="true"><path d="M5 1.500h12L26 10.500V27a3.500 3.500 0 0 1-3.500 3.500H5A3.500 3.500 0 0 1 1.500 27V5A3.500 3.500 0 0 1 5 1.500z"/><path d="M17 1.500V7a3.500 3.500 0 0 0 3.500 3.500H26"/><path d="M8 20v3M11 17.500v8M14 19.500v4M17 16.500v10M20 20v3"/></svg>`);
  const att = (title, sub, end = '', c = '') => d('ca-att ' + c, file() + d('two g', s('ca-name', title) + s('ca-sub num', sub)) + end);

  // Composer: a tall box with the scope and the text on top, a lower bar joined to it.
  const composer = (chips, count, text, o = {}) => d('ca-comp', d('ca-top', d('ca-scope', each(chips, badge) + ib('plus') + G + s('ca-sub num', count)) +
    d('ca-write', s('ca-ph g', text) + (o.busy ? b('Stop', 'stop', 'pri ca-stop') : s('ca-btn pri ca-ib', ic('up'))))) +
    d('ca-bar', s('ca-tool', ic('spark') + 'Apple Intelligence' + ic('down')) + G + s('ca-tool', ic('clip') + 'Attach') + s('ca-tool', ic('caSlash') + 'Shortcuts')));

  const TODAY = [['Export path', '13:34'], ['Tasks for Jordan', '9:20']];
  const past = on => d('ca-past', d('ca-search', ic('search') + s('', 'Search chats')) + b('New chat', 'plus', 'ca-wide') +
    each([['Today', on === 'new' ? TODAY.slice(1) : TODAY], ['Yesterday', [['Budget for tools', '16:10'], ['Header options', '11:02']]], ['Monday 07.12.2026', [['Hiring round two', '17:30']]]], g =>
      d('ca-day', g[0]) + each(g[1], x => d('ca-chat' + (x[0] === on ? ' on' : ''), s('g cut', x[0]) + s('ca-sub num', x[1])))));

  const you = (text, time) => d('ca-msg ca-me', d('ca-col', d('ca-who', s('ca-name', 'You') + s('ca-sub num', time)) + d('ca-bubble', text)));
  const bot = (time, inner) => d('ca-msg', s('ca-avatar', ic('spark')) + d('ca-col g', d('ca-who', s('ca-name', 'Transcriber') + s('ca-sub num', time)) + inner));
  const divider = d('ca-divider', '<i></i><span>Today</span><i></i>');
  const Q = 'What did we decide about the export path?';
  const talk = (msgs, comp) => d('ca-talk', d('ca-thread', divider + msgs) + comp);
  const pane3 = (head, body) => d('ca-src', d('ca-tabs', head) + body);
  const scope6 = ['Client projects', 'Last 30 days'];

  const state1 = () => {
    const inScope = [[M[1], 'Today 9:53'], [M[3], '09.12.2026 14:00'], [M[4], '08.12.2026 10:30'], [M[6], '04.12.2026 15:15']];
    return chatPage(past('new') + d('ca-new', d('ca-mid', d('ca-h', 'What do you want to know?') +
      composer(scope6, '6 meetings', 'Ask about these 6 meetings…') +
      d('ca-sugs', each(['What did we decide about export?', 'What is still open with Jordan?', 'Which decisions have no owner?', 'Write an update for the client'], x => s('ca-btn ca-sug', s('g', x) + ic('right')))) +
      d('ca-label', 'In this scope') +
      d('ca-list', each(inScope, x => att(x[0].t, x[1] + ' · ' + x[0].l.replace('m', ' min')))) +
      d('ca-rest', '2 more from November' + G + b('Show all', 'down')))));
  };

  const state2 = () => {
    const step = (state, title, sub) => d('ca-step ' + state, s('ca-dot', state === 'did' ? ic('check') : '<i></i>') + d('two g', s('ca-name', title) + (sub ? s('ca-sub', sub) : '')));
    const reading = [['Zorvane quarterly planning', '10.12.2026'], ['Brennix Labs onboarding', '08.12.2026'], ['Fen-Karu launch retro', '04.12.2026']];
    return chatPage(past('Export path') + talk(you(Q, '13:34') + bot('13:35',
      d('ca-steps', step('did', 'Searched 6 meetings', 'Client projects, last 30 days') + step('did', 'Read 3 meetings', '3 of the 6 talk about export') + step('run', 'Writing the answer', '')) +
      d('ca-bubble', 'The old export path stays until the migration is finished. Two partners depend<i class="ca-caret"></i>')),
      composer(scope6, '6 meetings', 'Ask a follow-up…', { busy: 1 })) +
      pane3(s('on', 'Sources') + s('', 'Settings'), each(reading, x => att(x[0], x[1], s('ca-ok', ic('check')), 'ca-framed')) + d('ca-note', 'Numbers appear when the answer is ready.')));
  };

  const state3 = () => chatPage(past('Export path') + talk(you(Q, '13:34') + bot('13:35',
    d('ca-bubble', d('', 'The old export path stays until the migration is ' + tie('finished.', mark(1, 1)) + ' Two partners depend on its weekly ' + tie('file.', mark(2))) +
      d('ca-next', 'Next steps:') + '<ul class="ca-ul"><li>Sam writes in the release note that both ways ' + tie('work.', mark(1, 1)) + '</li><li>Jordan checks the import on a clean ' + tie('machine.', mark(1, 1)) + '</li><li>The new path comes in ' + tie('spring.', mark(3)) + '</li></ul>') +
    d('ca-acts', group([['Copy', 'copy'], ['Into a note', 'doc'], ['Try again', 'retry']])) +
    d('ca-follow', b('Which partners are they?') + b('When does it end?'))),
    composer(scope6, '6 meetings', 'Ask a follow-up…')) +
    pane3(s('on', 'Sources <em class="num">3</em>') + s('', 'Settings'),
      d('ca-open', d('ca-ohead', file() + d('two g', s('ca-name', M[1].t) + s('ca-sub num', '10.12.2026 9:53 · 25 min')) + mark(1, 1)) +
        d('ca-quote', d('ca-who', av('AQ', 20) + s('ca-name', 'Avery Quinn') + G + s('ca-sub num', 'at 00:31')) + d('ca-said', 'Then we keep it until the migration finishes.')) +
        d('ca-oacts', b('Play', 'play') + b('Open', 'open'))) +
      att('Brennix Labs onboarding', '08.12.2026 · at 12:07', mark(2), 'ca-framed') +
      att('Fen-Karu launch retro', '04.12.2026 · at 18:40', mark(3), 'ca-framed')));

  const state4 = () => win('Meetings', 'Notes', pageActs, d('main', mhead() + d('body',
    d('ca-notes', tabs('Notes') + s('h2', 'Summary') + d('ca-read', 'The beta ships on Friday and feedback is collected for two weeks.') +
      s('h2', 'Decisions') + '<ul class="ca-ul ca-dec"><li>Ship to the design partners first.</li><li>Keep the old export path until the migration finishes.</li></ul>' +
      d('ca-suggest', d('ca-shead', s('ca-blue', ic('spark') + 'From chat') + s('ca-sub', 'Waits for you')) +
        d('ca-read', 'Risk: two partners lose their weekly file if the old path ends early.' + s('ca-mark ca-time num', '06:52')) +
        d('ca-oacts', b('Keep', 'check', 'pri') + b('Discard', 'x')))) +
    d('ca-dock', d('ca-dhead', s('h2 g', 'Ask') + b('Open in Chat', 'open') + ib('x')) +
      d('ca-thread', you('Which risk did we name?', '13:34') + bot('13:35',
        d('ca-bubble', 'Two partners lose their weekly file if the old path ends early.' + s('ca-mark ca-time num on', '06:52')) +
        d('ca-quote ca-said4', d('ca-who', av('JV', 20) + s('ca-name', 'Jordan Vale') + s('ca-sub num', 'at 06:52') + G + ib('play')) + d('ca-said', 'It has to stay until the migration is through, otherwise two partners lose their weekly file.')) +
        d('ca-acts', group([['Add to the note', 'plus'], ['Copy', 'copy'], ['Try again', 'retry']])))) +
      d('ca-follow ca-dfollow', b('Write a follow-up') + b('Open questions')) +
      composer(['This meeting'], '1 meeting', 'Ask about this meeting…')))));

  R3['chat-a'] = [{
    n: 'Untitled UI parts', rec: 1,
    c: 'The layout stays and every part is rebuilt after Untitled UI: named messages with a time, square-cornered bubbles, meetings as file cards and one tall composer with a joined lower bar. There is one quiet button and one white main button, and the answer is 14 on 22 in normal weight. While it answers you see the steps on a joined line and a Stop button.',
    l: 'Sources 2 and 3 show their quote only after a press, round 2 showed all three at once. The word Reads before the chips and the folder name on each meeting in scope are gone, and framed parts take more height.',
    r: [['Untitled UI messaging', 'https://www.untitledui.com/react/components/messaging'], ['ChatGPT', mb('88d5e839-cf2b-447b-887c-a4beeead8040')]],
    s: [['New chat: the scope, four suggestions and the meetings it reads', state1], ['While it answers: the steps, the text as it comes and Stop', state2], ['Finished: numbered sources with the first one opened', state3], ['Beside a meeting: the docked chat and its suggestion in the note', state4]]
  }];
}
{
const acts = [['New chat', '⌘N'], ['Actions', '⌘K']];
const ic = n => I(n, 14);
const gh = (t, i, c = '') => s('cb-gh' + (t ? '' : ' cb-ico') + (c ? ' ' + c : ''), (i ? ic(i) : '') + t);
const main = (t, i, c = '') => s('cb-main ' + c, (i ? ic(i) : '') + t);
const mark = (n, c = '') => s('cb-mark num ' + c, n);
const chips = l => each(l, x => s('cb-chip', x + ic('x')));
const sugg = l => d('cb-sugg', each(l, x => s('cb-pill', x)));

// Past chats: search, New chat, groups by day, a title and a time each.
const past = on => {
  const it = ([t, at]) => d('cb-chat' + (t === on ? ' on' : ''), s('cb-g cut', t) + s('cb-t num', at));
  const grp = (h, l) => d('cb-day', h) + each(l, it);
  return d('cb-past', d('cb-search', ic('search') + s('', 'Search chats')) + d('cb-new', ic('plus') + 'New chat') +
    grp('Today', [['Export path', '13:31'], ['Tasks for Jordan', '9:12']]) +
    grp('Yesterday', [['Budget for tools', '16:05'], ['Header options', '11:20']]) +
    grp('Monday 07.12.2026', [['Hiring round two', '14:48']]));
};

// One rounded input group: scope chips, text, attach, model menu, send.
const box = (l, n, text, o = {}) => d('cb-box' + (o.narrow ? ' cb-narrow' : ''),
  d('cb-bt', chips(l) + gh('', 'plus', 'cb-sm') + G + s('cb-t', n)) +
  d('cb-in' + (o.typed ? ' cb-typed' : ''), text) +
  d('cb-bb', gh('', 'clip') + gh('Apple Intelligence' + ic('down'), '') + G + (o.stop ? main('Stop', 'stop', 'cb-stop') : main('', 'up', 'cb-send'))));
const scope = ['Client projects', 'Last 30 days'];
const q = t => d('cb-q', t);
const trace = (t, open) => d('cb-trace', ic('spark') + s('', t) + ic(open ? 'down' : 'right'));
const page = (on, inner) => app('Chat', 'Chat', acts, d('cb-root', past(on) + d('cb-talk', inner)));

const scoped = [['Zorvane quarterly planning', 'Today 9:53'], ['Vantor budget review', '09.12.2026'], ['Brennix Labs onboarding', '08.12.2026'],
  ['Fen-Karu launch retro', '04.12.2026'], ['Vantor kickoff', '24.11.2026'], ['Halvik pricing call', '17.11.2026']];

const s1 = () => page('', d('cb-col cb-start',
  d('cb-h', 'What do you want to know?') +
  box(scope, '6 meetings', 'Ask about these 6 meetings…') +
  sugg(['What is still open with Jordan?', 'What changed since the last sync?']) +
  sugg(['Write an update for the client', 'Which decisions have no owner?']) +
  d('cb-lab', 'In this scope') +
  d('cb-grid', each(scoped, m => d('cb-item', s('cb-tile', ic('wave')) + d('cb-g two', s('cb-n', m[0]) + s('cb-t num', m[1])))))));

const step = (state, t, sub) => d('cb-step ' + state, s('cb-dot', state === 'ok' ? ic('check') : '<b></b>') + s('', t) + (sub ? s('cb-t cut cb-g', sub) : ''));
const s2 = () => page('Export path', d('cb-col',
  q('What did we decide about the export path?') +
  trace('Working, 3 seconds', 1) +
  d('cb-steps', step('ok', 'Searched 6 meetings') + step('ok', 'Read 3 of them', 'Zorvane, Brennix Labs, Fen-Karu') + step('run', 'Writing the answer')) +
  d('cb-ans', d('', 'The old export path stays until the migration is finished.' + mark(1) + ' Two partners depend on<i class="cb-caret"></i>')) +
  G + box(scope, '6 meetings', 'Ask a follow-up…', { stop: 1 })));

const card = d('cb-hover',
  d('cb-hh', s('cb-tile', ic('wave')) + d('cb-g two', s('cb-n', 'Zorvane quarterly planning') + s('cb-t num', '10.12.2026, at 00:31'))) +
  d('cb-quote', 'Then we keep it until the migration finishes.') +
  d('cb-who', av('AQ', 18) + s('', 'Avery Quinn') + G + gh('Play', 'play', 'cb-sm') + gh('Open', 'open', 'cb-sm')));
const src = [[1, 'Zorvane quarterly planning', 'Today, at 00:31'], [2, 'Brennix Labs onboarding', '08.12.2026, at 12:07'], [3, 'Fen-Karu launch retro', '04.12.2026, at 18:40']];
const s3 = () => page('Export path', d('cb-col',
  q('What did we decide about the export path?') +
  trace('Read 3 of 6 meetings, 4 seconds') +
  d('cb-ans', d('', 'The old export path stays until the migration is finished.' + mark(1) + ' Two partners depend on its weekly file.' + mark(2)) +
    d('cb-gap', 'There are three next steps:') + '<ul><li>Sam writes in the release note that both ways work.' + mark(1) + '</li><li>Jordan checks the import on a clean machine.' + s('cb-anchor', mark(1, 'on') + card) + '</li><li>The new path comes in spring.' + mark(3) + '</li></ul>') +
  d('cb-acts', gh('', 'copy') + gh('', 'doc') + gh('', 'retry') + G + gh('3 sources', 'quote')) +
  d('cb-srcs', each(src, x => d('cb-src' + (x[0] === 1 ? ' on' : ''), mark(x[0]) + s('cb-n cut', x[1]) + G + s('cb-t num', x[2])))) +
  G + sugg(['Which partners are they?', 'When does the old path end?']) + box(scope, '6 meetings', 'Ask a follow-up…')));

const s4 = () => app('Meetings', 'Notes', pageActs, d('main', mhead() + d('body', d('cb-root',
  d('cb-note', tabs('Notes') +
    d('cb-nh', 'Summary') + d('cb-np', 'The team ships the beta on Friday and collects feedback for two weeks.') +
    d('cb-nh', 'Decisions') + '<ul><li>Ship to the design partners first.</li><li>Keep the old export path until the migration finishes.</li></ul>' +
    d('cb-wait', d('cb-wh', tag('From chat', 'bl') + s('cb-t', 'Not in the note yet') + G + gh('Discard', 'x') + main('Keep', 'check')) +
      d('cb-wt', 'Risk: two partners lose their weekly file if the old path ends early.' + mark(1)))) +
  d('cb-dock', d('cb-dh', s('cb-dt', 'Ask') + G + gh('Open in Chat', 'open') + gh('', 'x')) +
    q('Which risk did we name?') +
    trace('Read this meeting, 2 seconds') +
    d('cb-ans', 'Two partners lose their weekly file if the old path ends early.' + mark(1)) +
    d('cb-acts', gh('', 'copy') + gh('', 'doc', 'cb-used') + gh('', 'retry') + G + s('cb-t', 'Waiting in the note')) +
    d('cb-srcs', d('cb-said', d('cb-src', mark(1) + s('cb-n', 'Jordan Vale') + s('cb-t num', 'at 06:52') + G + gh('', 'play', 'cb-sm') + gh('', 'open', 'cb-sm')) +
      d('cb-quote', 'It has to stay until the migration is through, otherwise two partners lose their weekly file.'))) +
    G + sugg(['Write a follow-up', 'Open questions']) + box(['This meeting'], '1 meeting', 'Ask about this meeting…', { narrow: 1 }))))));

R3['chat-b'] = [{ n: 'shadcn/ui parts', rec: 0,
  c: 'The question sits in a soft round bubble and the answer is open text with small round source marks. A mark opens a card with the quote on the spot and the sources stand as small items under the answer. One rounded input group holds scope, attach, model and send.',
  l: 'The sources pane at the right is closed at first and "3 sources" opens it. Copy, Into a note and Try again show only an icon, and the Settings tab of round 2 is only there once it is open.',
  r: [['shadcn/ui Message', 'https://ui.shadcn.com/docs/components/message'], ['shadcn/ui AI Elements', 'https://ui.shadcn.com/docs/ai-elements'], ['Dropbox Dash', mb('fc54be30-29ff-430c-9554-7858c47373e8')]],
  s: [
    ['New chat: the scope, four suggestions and the 6 meetings it reads', s1],
    ['While it answers: the steps, the text as it comes, Stop', s2],
    ['The answer: a source mark opens its quote on the spot', s3],
    ['Beside a meeting: the chat at the right, its line waits in the note', s4]
  ] }];
}
// The rounds put together. ask = the note of the owner on round 2, word for word.
const R2PICK = { notes: 'A', transcript: 'A', folders: 'A', people: 'A', dictionary: 'A', insights: 'A', models: 'A', search: 'now', today: 'A', templates: 'A', chat: 'A' };
const NEW = {
  meetings: { ask: 'Where is the timeline tho', p: R3.meetings },
  today: { ask: 'Its nice but i want to be able to also switch to week and month view and be able to pwgibste days, weeks, months, similar to calendar apps', p: R3.today },
  templates: { ask: 'Blocks on keft panek needs to be bit more compact, less height and gave done more spacing between them', p: R3.templates },
  chat: { ask: 'Godd but used components and design could be better check untitled ui design system or otger open source design systems', p: [...R3['chat-a'], ...R3['chat-b']] }
};
for (const id in NEW) for (const x of NEW[id].p) { x.r = x.r || []; for (const q of x.s) { const f = q[1]; q[1] = () => cnt(cnt(cnt(f(), 'Meetings', 8, 37), 'Client projects', 4, 14), 'Dictionary', 6, 7); } }
