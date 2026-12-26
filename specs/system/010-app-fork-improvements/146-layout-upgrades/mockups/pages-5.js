const R4 = {};
// Pointer pictures of macOS. hand() is the closed hand while something is dragged, open() the open hand over something that can be dragged, pull() the arrows over the edge of a panel.
const curSvg = (h, st) => `<svg class="cursor" viewBox="0 0 24 24" style="${st}" aria-hidden="true">${h}</svg>`, curPath = p => `<path d="${p}" fill="#fff" stroke="#111" stroke-width="1.4" stroke-linejoin="round" stroke-linecap="round"/>`;
const hand = st => curSvg(curPath('M6 14V11.500a1.800 1.800 0 0 1 2-1.800V9a2 2 0 0 1 3.600-1.200A2 2 0 0 1 15 8.600a1.900 1.900 0 0 1 3.200 1.500 1.700 1.700 0 0 1 2.300 1.600V15a6.500 6.500 0 0 1-6.500 6.500h-2.500c-2.200 0-3.800-1-5-2.800L4.300 16c-.6-1.300.6-2.500 1.700-2z') + '<path d="M8 9.700V12M11.600 8V11.500M15 8.700V11.500M18.200 10.200V12" stroke="#111" stroke-width="1.200" stroke-linecap="round" fill="none"/>', st);
const openHand = st => curSvg(curPath('M7 13V6.200a1.500 1.500 0 0 1 3 0V4a1.500 1.500 0 0 1 3 0v1a1.500 1.500 0 0 1 3 .2V7a1.500 1.500 0 0 1 3 .2V15a6.500 6.500 0 0 1-6.500 6.500h-1c-2.300 0-3.800-1-5-2.900L3.300 14.500c-.7-1.300.9-2.700 2.100-1.600z') + '<path d="M10 6v5M13 5v6M16 7v4" stroke="#111" stroke-width="1.200" stroke-linecap="round" fill="none"/>', st);
const pull = st => curSvg(curPath('M10.500 4h3v16h-3zM8.500 8.500v7L3.500 12zM15.500 8.500v7l5-3.500z'), st);
const rz = on => s('rz' + (on ? ' on' : ''), '<b></b>');
{
  const NOW = 13 + 35 / 60;
  const TODAY = CAL.filter(m => m.day === 10);
  // The one meeting of last week that M lacks, so counts agree with CAL.
  const QW = { t: 'Quillet weekly sync', d: '01.12.2026', h: '13:00', l: '30m', f: 'Unfiled', p: ['SO', 'JV', 'AQ'], x: 'The beta list is complete, one bug moves to next week.', n: 0 };
  const ALL = CAL.filter(m => m.rec).sort((a,b) => b.day - a.day || b.at - a.at).map(event => {
    const m = [...M, QW].find(item => item.t === event.t);
    const summaries = {
      1: 'The beta list is complete. One bug moves to next week.',
      4: 'The launch went smoothly. The handover came too late.',
      7: 'Search comes before sharing. Export waits for spring.',
      8: 'Accounts are ready for training on Friday.',
      9: event.at === 14 ? 'Travel is under budget. The tools budget moves to January.' : 'The team chose the second layout with a shorter header.',
      10: event.at > 11 ? 'The store page copy is ready. Screenshots follow tomorrow.' : m.x
    };
    return { ...m, x: summaries[event.day] || m.x, n: m === M[1] ? 2 : m.n };
  });
  const hours = [9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19];
  const isNext = m => m === TODAY.find(e => !e.rec);
  // One event for the strip and the Timeline. The left edge is the start, the bar is the true length, the card only holds the words.
  const WIDE = { 'Zorvane quarterly planning': 172, 'Brennix Labs onboarding': 160 };
  const lanes = (evs, x) => {
    const end = [];
    const out = evs.map(m => {
      const a = x(m.at), w = isNext(m) ? 188 : WIDE[m.t] || 148;
      let l = 0; while (end[l] > a - 4) l++;
      end[l] = a + w;
      return { m, a, w, l };
    });
    return [out, end.length];
  };
  const ev = (e, step, hour, top, on) => {
    const m = e.m, nx = isNext(m);
    return d('me-ev' + (m.rec ? '' : ' me-soon') + (on ? ' on' : ''),
      d('me-tx', s('me-t', m.t) + s('me-m num', clk(m.at) + ' · ' + (nx ? s('me-in', 'in 25 min') : m.len + 'm'))) +
      (nx ? btn('Join', '', 'pri') : '') + `<i class="me-dur" style="width:${(m.len / 60 * hour).toFixed(1)}px"></i>`,
      `left:${e.a.toFixed(1)}px;top:${top + e.l * step}px;width:${e.w}px`);
  };
  const grid = x => each(hours, h => `<i class="me-grid" style="left:${x(h).toFixed(1)}px"></i>`);
  const marks = x => each(hours, h => `<span class="me-hour num" style="left:${x(h).toFixed(1)}px">${h}:00</span>`);
  const nowLine = x => `<i class="me-nowline" style="left:${x(NOW).toFixed(1)}px"></i>`;
  const nowMark = x => `<span class="me-nowt num" style="left:${x(NOW).toFixed(1)}px">13:35</span>`;

  // The day strip: the 9:00 and 19:00 labels end on the two page lines.
  const SH = 85.7, sx = h => 32 + (h - 9) * SH;
  const fold = up => s('btn ico quiet' + (up ? ' me-up' : ''), I('down', 14));
  const head = (right, up) => d('me-head', s('h2', 'Today') + s('t3', 'Thursday, 10 December') + s('t2 me-count', '2 recorded · 3 to come') + G + right + fold(up));
  // One row: every card stops short of the next start. A tight card gives up the end of its title. The start never moves.
  const single = () => each(TODAY, (m, i) => {
    const a = sx(m.at), room = (TODAY[i + 1] ? sx(TODAY[i + 1].at) - 4 : sx(19) + 15) - a, w = Math.min(room, 192);
    return d('me-ev' + (m.rec ? '' : ' me-soon') + (m.t === M[1].t ? ' on' : ''),
      d('me-tx', s('me-t', m.t) + s('me-m num', clk(m.at) + ' · ' + (isNext(m) ? s('me-in', 'in 25 min') : m.len + 'm'))) + `<i class="me-dur" style="width:${(m.len / 60 * SH).toFixed(1)}px"></i>`,
      `left:${a.toFixed(1)}px;top:0;width:${w.toFixed(1)}px`);
  });
  // The lower edge is the handle. pull() of base.js turned a quarter gives the up and down pointer.
  const grip = on => d('me-grip' + (on ? ' on' : ''), '<b></b>');
  const pullUpDown = () => pull('left:446px;bottom:-16px;width:32px;height:32px;transform:rotate(90deg)');
  // rows: 2 or 1. held: the edge is in the hand, between the two stops, and already shows the row count it will snap to.
  const band = (rows = 2, held) => {
    const [evs] = lanes(TODAY, sx);
    const right = rows === 2 ? s('t3', 'Select a meeting to see it below') : s('t3', 'Next') + s('b', 'Quillet weekly sync') + s('t2 num', 'in 25 min') + btn('Join', 'mic', 'pri');
    return d('me-band' + (held ? ' me-held' : ''), head(right, 1) +
      d('me-axis', marks(sx) + nowMark(sx)) +
      d('me-strip' + (rows === 1 ? held ? ' me-mid' : ' me-low' : ''), grid(sx) + nowLine(sx) + (rows === 2 ? each(evs, e => ev(e, 48, SH, 0, e.m.t === M[1].t)) : single())) +
      grip(held) + (held ? s('me-plate', rows === 1 ? '1 row' : '2 rows') + pullUpDown() : ''));
  };
  const folded = () => d('me-band me-shut', head(s('t3', 'Next') + s('b', 'Quillet weekly sync') + s('t2 num', '14:00, in 25 min') + btn('Join', 'mic', 'pri'), 0));

  const bar3 = a => d('phead', field('Search meetings and folders…') + s('t3', '37 meetings') + seg([['Desk', 'list'], ['Cards', 'grid'], ['Timeline', 'clock']], a));
  const lrow = (m, on) => d('row two2' + (on ? ' on' : ''), d('g two', s('me-title', m.t) + s('t4 num', m.d + ' ' + m.h + ' · ' + m.l)) + (m.n ? tag(m.n + ' open') : ''));
  const part = (title, body) => d('me-part', title + body);
  const reading = () => pane(0, d('r me-top', d('g two', s('h1', M[1].t) + s('t3 num', '10.12.2026 9:53 · 25 min · Client projects')) + faces(M[1].p)) +
    d('read', M[1].x + ' The export path stays until the migration is over and the partner list gets one last check.') +
    part(d('h2', 'Decisions'), '<ul class="read me-ul"><li>Ship to the design partners first.</li><li>Keep the old export path until the migration finishes.</li></ul>') +
    part(d('r', s('h2', 'Action items') + tag('2 open')), d('rule', task('Draft the release note', 'SO', 0, '11.12.2026') + task('Check the dictionary import', 'JV', 1) + task('Final check of the partner list', 'AQ', 0))), 'pad me-read');
  const scroll = (content, c) => d('me-window ' + c, d('me-scroll', content) + d('me-thumb'));
  const desk = (top, shut) => app('Meetings', 'All meetings', std, d('main' + (shut ? ' me-closed' : ''), top + bar3('Desk') +
    d('body', scroll(each(ALL, (m, i) => ({
      0: sec('Today', '2 meetings · 49m'),
      2: sec('Earlier this week', '4 meetings · 2h 26m'),
      6: sec('Last week', '3 meetings · 2h 5m')
    }[i] || '') + lrow(m, i === 1)), 'me-list') + reading())));
  const wk = (m, on) => d('card' + (on ? ' on' : ''), d('r t4 num', m.d + ' ' + m.h + G + m.l) + d('h2 cut', m.t) + d('t2 me-sum', m.x) + d('r me-foot', faces(m.p) + G + (m.n ? tag(m.n + ' open') : s('t4', 'All done'))));
  const cards = () => app('Meetings', 'All meetings', std, d('main', band() + bar3('Cards') + scroll(
    H('This week', s('t3 num', '6 meetings · 3h 15m')) + d('cards', each(ALL.slice(0, 6), (m, i) => wk(m, i === 1))) +
    H('Last week', s('t3 num', '3 meetings · 2h 5m')) + d('cards', each(ALL.slice(6), m => wk(m))), 'me-cards')));

  // Timeline view: a day per row that has meetings, the same hours across every row.
  const TH = 47, tx = h => (h - 9) * TH;
  const DOW = n => ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][(n - 7 + 7) % 7];
  const dayRow = (n, sel) => {
    const [evs, k] = lanes(CAL.filter(m => m.day === n), tx), today = n === 10;
    const col = sel.range ? `<i class="me-col" style="left:${tx(sel.at).toFixed(1)}px;width:${tx(9 + sel.len / 60).toFixed(1)}px"></i>` : '';
    return d('me-row' + (today ? ' me-today' : ''), d('me-day num', s(today ? 'b' : 't2', today ? 'Today' : DOW(n)) + s('t4', String(n).padStart(2, '0') + '.12.')) +
      d('me-lane', col + grid(tx) + each(evs, e => ev(e, 40, TH, 4, e.m.day === sel.day && e.m.t === sel.t)), `height:${k * 40 + 4}px`));
  };
  const axis = sel => d('me-row me-hours', d('me-day t4', 'Hours') + d('me-lane', marks(tx) + nowMark(tx) +
    (sel.range ? `<span class="me-range num" style="left:${tx(sel.at).toFixed(1)}px">${clk(sel.at)} to ${clk(sel.at + sel.len / 60)}</span>` : '')));
  const week = (name, meta) => d('me-week', s('h2', name) + G + s('t3 num', meta));
  const view = (sel, detail) => app('Meetings', 'All meetings', std, d('main', bar3('Timeline') + d('body', pane(0, `<i class="me-nowline" style="left:${(92 + tx(NOW)).toFixed(1)}px;top:36px;height:214px"></i>` + axis(sel) +
    week('This week', 'Week 50 · 6 recorded, 3h 15m · 5 to come') + each([11, 10, 9, 8, 7], n => dayRow(n, sel)) +
    week('Last week', 'Week 49 · 3 recorded, 2h 5m') + each([4, 3, 1], n => dayRow(n, sel)), 'me-tl') + detail)));
  const detail = (m, date, decisions, tasks) => d('detail', d('me-part', d('', d('h2', m.t) + d('t3 num', date + ' · ' + m.f)) + d('', faces(m.p))) +
    d('dsec', s('h3', 'Summary') + d('read', m.x)) +
    d('dsec', s('h3', 'Decisions') + '<ul class="read me-ul">' + each(decisions, t => `<li>${t}</li>`) + '</ul>') +
    d('dsec', s('h3', 'Action items') + d('', tasks)) + d('dfoot', btn('Open meeting', 'open')));

  R4.meetings = [
    { n: 'Day timeline plus a Timeline view', rec: 1,
      w: 'It brings the day back where you look first and shows two weeks of time when you want them.',
      c: 'Each meeting is one card that starts at its time, with a bar for its true length. Pull the lower edge of the day strip to two rows or one row, or fold it away. Timeline shows two weeks on one clock.',
      l: 'In one row, meetings that follow close on each other lose the end of their title, and Join moves up beside the heading. Timeline leaves out days without meetings and has a narrower preview than Desk.',
      r: [['Airtable timeline', mb('286aa805-8d70-4bcf-b636-7acd6387a630')], ['Untitled UI calendars', 'https://www.untitledui.com/react/components/calendars'], ['Notion Mail', mb('9d8e58ec-3d37-432d-9af9-76ad8a83fe47')]],
      s: [
        ['Desk with the day strip at two rows', () => desk(band())],
        ['Desk with the strip pulled to one row, so the list shows more meetings', () => desk(band(1))],
        ['The lower edge being pulled from two rows to one', () => desk(band(1, 1))],
        ['Cards with the day strip', () => cards()],
        ['The strip folded to one line, with the next meeting and Join', () => desk(folded(), 1)],
        ['Timeline view with two weeks', () => view({ day: 10, t: M[1].t }, detail(M[1], '10.12.2026 9:53 · 25 min', ['Ship to the design partners first.', 'Keep the old export path until migration ends.'],
          task('Draft the release note', 'SO', 0) + task('Final check of the partner list', 'AQ', 0)))],
        ['Timeline with an older meeting chosen, its hours marked on the axis', () => view({ day: 4, t: 'Fen-Karu launch retro', at: 15.25, len: 45, range: 1 }, detail(ALL[6], '04.12.2026 15:15 · 45 min', ['Hand over one week before a launch.'],
          task('Write the handover list', 'JV', 1) + task('Name one owner per page', 'AQ', 1)))]
      ] }
  ];
}

{
  const people = [['AQ','Avery Quinn',680], ['JV','Jordan Vale',485], ['SO','Sam Ortega',339]]
  // Two lines before the chosen one and two after it.
  const turns = [
    lines[1],
    ['00:22','AQ','Avery','Then the design partners get the build first.'],
    ['00:31','AQ','Avery','We keep the old path until the migration finishes.'],
    lines[3], lines[4]
  ]
  const clockText = seconds => Math.floor(seconds/60) + ':' + String(seconds%60).padStart(2,'0')
  // The page bar and the tabs are written the same way on the transcript, so both views share one top.
  const top = () => d('phead', d('g two', s('h1','Zorvane quarterly planning') + s('t4','10.12.2026 9:53 · 25 min · Client projects')) +
    faces(M[1].p) + btn('Template','doc') + btn('Export','copy')) + d('no-tabs', tabs('Notes'))
  const outlinePane = () => pane(168, d('sec no-label','In this note') +
    each(['Summary','Beta date','Migration','Feedback','Decisions','Action items'], label =>
      d('row ' + (label === 'Migration' ? 'on' : 't2'), label)), 'no-outline')
  // A time never starts a line: it stays with the last word before it.
  const timed = (words, time, on) => {
    const cut = words.lastIndexOf(' ') + 1
    const text = words.slice(0,cut) + s('no-keep', words.slice(cut) + s('no-time' + (on ? ' on' : ''), time))
    return on ? s('no-said', text) : text
  }
  const section = (title, body) => d('no-section', d('h2', title) + body)
  const item = (words, id, time, due = '', done) => {
    const cut = words.lastIndexOf(' ') + 1, mark = t => done ? s('done', t) : t
    return d('row task', box(done) + s('g', time ? mark(words.slice(0,cut)) + s('no-keep', mark(words.slice(cut)) + s('no-time', time)) : mark(words)) +
      s('no-due t3 num', due) + av(id,18))
  }
  const documentPane = open => pane(0,
    section('Beta date', d('read', timed('Friday works if the export path stays the same.','00:14') + ' ' +
      timed('Design partners get the build first.','00:22'))) +
    section('Migration', d('read', timed('The old export path stays until migration ends.','00:31',open) + ' ' +
      timed('Jordan will test the dictionary import on a clean machine.','01:15'))) +
    section('Feedback', d('read', timed('Sam will collect feedback in one list for two weeks.','01:36'))) +
    section('Decisions', '<ul class="read"><li>' + timed('Ship to design partners first.','00:22') +
      '</li><li>' + timed('Keep the old export path during migration.','00:31') + '</li></ul>') +
    section('Action items' + s('t4 no-count','2 open'), item('Draft the release note','SO','00:48','11.12.2026') +
      item('Final check of the partner list','AQ') + item('Check the dictionary import','JV','01:15','',true)),
    'pad no-document')
  const head = (title, facts, extra = '') => d('dhead', d('g two', s('h2',title) + s('t4',facts)) + extra)
  const details = () => d('detail', head('Details','3 people · 2 open tasks') +
    d('dsec', d('r', s('h3 g','People') + s('t4','Talk time')) + d('no-people', each(people, ([id,name,seconds]) =>
      d('no-person', av(id,28) + d('g', d('r', s('g',name) + s('t3 num',clockText(seconds))) + bar(100 * seconds / 1504)))))) +
    d('dsec', s('h3','Facts') + d('no-facts', each([['Date','10.12.2026'],['Started','9:53'],['Length','25:04'],['Folder','Client projects']],
      ([key,value]) => d('r', s('t3 g',key) + s('num',value))))) +
    d('dsec', s('h3','Recording') + d('r no-player', btn('','play','ico') + d('g',wave(46,2)) + s('t4 num','25:04'))))
  const evidence = () => d('detail no-proof', head('Said at 00:31','Avery Quinn · Migration', btn('Play','play') + btn('','x','ico quiet')) +
    d('no-turns', each(turns, ([time,id,name,text]) => d('no-turn' + (time === '00:31' ? ' on' : ''),
      d('r', av(id,18) + s('b g',name) + s('t4 num',time)) + d('read',text)))) +
    d('dfoot', btn('Open the whole transcript','list')))
  const render = open => app('Meetings','Notes',pageActs,d('main', top() +
    d('body', outlinePane() + documentPane(open) + (open ? evidence() : details()))))
  R4.notes = [{
    n:'Outline with proof',
    c:'Notes and transcript now have the same title, buttons and tabs in the same place. The small times stay with their last word and the side panel is filled down to the recording. Press a time to see who said it, then press it again or Escape to go back.',
    l:'The outline leaves less room for the note and folds away in small windows. Reading the quotes hides people, facts and the recording. The link to the transcript is now a tab.',
    r:[['Craft',mb('9f9c1e8e-3d03-4e2f-8292-e7983e6dda4f')],['Fireflies meeting',mb('dda55b64-c307-48d3-a45e-8d2fe12812e7')],['Dropbox Dash',mb('fc54be30-29ff-430c-9554-7858c47373e8')]],
    s:[
      ['At rest: outline, text with times, people, facts and recording', () => render(false)],
      ['A time was pressed: the lines behind the sentence are open', () => render(true)]
    ]
  }]
}

{
  const scriptRows = [
    lines[0], lines[1],
    ['00:22','AQ','Avery','Then the design partners get the build first.'],
    ['00:31','AQ','Avery','We keep the old path until the migration finishes.'],
    lines[3], lines[4], lines[5], lines[6],
    ['01:36','SO','Sam','Feedback goes into one list for two weeks, I keep it.'],
    ['06:52','JV','Jordan','It has to stay until the migration is through, otherwise two partners lose their weekly file.'],
    ['07:20','JV','Jordan','End of January. I would not promise anything earlier.'],
    ['11:48','JV','Jordan','The import takes two minutes on a clean machine.']
  ]
  // Further lines that show only when Jordan is chosen. They fall inside Jordan's turns on the lanes.
  const jordanMore = [
    ['12:04','I ran it twice and both runs looked the same.'],
    ['12:40','Nothing else on the import from my side.'],
    ['15:31','The export screen can stay as it is for now.'],
    ['16:10','Two weeks of feedback sounds right to me.'],
    ['19:28','The design partners know the old path well.'],
    ['20:05','One list is easier to read than three threads.'],
    ['22:41','Friday still works for me.']
  ].map(([time,text]) => [time,'JV','Jordan',text])
  const names = { AQ:'Avery Quinn', JV:'Jordan Vale', SO:'Sam Ortega' }
  // Illustrative speaker changes in seconds, on one continuous meeting clock.
  const segments = [
    ['AQ',14],['JV',8],['AQ',26],['SO',14],['AQ',13],['JV',14],['AQ',7],
    ['SO',44],['AQ',97],['JV',62],['SO',36],['AQ',77],
    ['JV',74],['AQ',82],['SO',58],['AQ',80],['JV',86],
    ['SO',40],['AQ',94],['JV',87],['AQ',76],['SO',72],
    ['JV',78],['AQ',114],['JV',76],['SO',75]
  ]
  let total = 0
  const intervals = segments.map(([id,length]) => {
    const start = total
    total += length
    return {id,start,length}
  })
  const clockText = seconds => Math.floor(seconds/60) + ':' + String(seconds%60).padStart(2,'0')
  const percent = seconds => 100 * seconds / total + '%'
  const tracks = (only, elapsed) => d('tr-tracks', each(only ? [only] : Object.keys(names), id => {
    const parts = intervals.filter(part => part.id === id)
    const duration = parts.reduce((sum,part) => sum + part.length,0)
    return d('tr-track' + (id === (only || 'SO') ? ' tr-active' : ''),
      s('tr-who',av(id,18)) + d('tr-label',s('g',names[id]) + s('t3 num',clockText(duration))) + d('tr-bars',each(parts, part =>
        s('tr-bar','', 'left:' + percent(part.start) + ';width:' + percent(part.length)))))
  }) + d('tr-axis',s('tr-cursor','','left:' + percent(elapsed))))
  const player = (open,only) => {
    const elapsed = only ? 16 : 51
    return d('tr-player deep', d('r tr-controls',
      btn('','pause','pri ico') + s('tr-now b num','0' + clockText(elapsed)) +
      d('g tr-mid',open ? s('t3',only ? 'Playing only Jordan Vale' : 'Select a lane to jump to that speaker') :
        d('tr-wave',wave(84,3,Math.round(84 * elapsed / total)) + s('tr-cursor','','left:' + percent(elapsed)))) +
      s('tr-length t2 num',clockText(total)) + btn('1.25×') +
      '<span class="btn tr-skip" role="button" aria-pressed="true">' + I('check') + 'Skip silence</span>' +
      s('btn tr-fold',I(open ? 'down' : 'people') + (open ? 'Hide lanes' : 'Show lanes'))) +
      (open ? tracks(only,elapsed) : ''))
  }
  const turn = ([time,id,name,text],active) => {
    const playing = time === active
    const phrase = id === 'SO' ? 'draft the release note' : 'Friday works'
    return (time === '06:52' && active === '00:48' ? d('tr-gap','Later in the meeting') : '') +
      d('row tr-turn' + (playing ? ' on' : ''),
      s('tr-play',I(playing ? 'pause' : 'play')) + s('t3 num tr-time',time) + av(id) + s('t2',name) +
      s('read',playing ? text.replace(phrase,'<mark>' + phrase + '</mark>') : text))
  }
  // The page bar and the tabs are written the same way on the notes, so both views share one top.
  const top = () => d('phead', d('g two', s('h1','Zorvane quarterly planning') + s('t4','10.12.2026 9:53 · 25 min · Client projects')) +
    faces(M[1].p) + btn('Template','doc') + btn('Export','copy')) + d('tr-tabs', tabs('Transcript'))
  const render = (open, only) => {
    const rows = only ? scriptRows.filter(row => row[1] === only).concat(jordanMore) : scriptRows.slice(0,open ? 10 : 12)
    const filter = s('btn', only ? names[only] + I('x') : 'All speakers' + I('down'))
    return app('Meetings','Transcript',[['Copy transcript','⇧⌘C'],['Ask','⌘J'],['Actions','⌘K']],
      d('main', top() + d('r tr-tools', d('g',field('Find in transcript')) + filter) +
        d('tr-list',each(rows,row => turn(row,only ? '00:14' : '00:48'))) + player(open,only)))
  }
  R4.transcript = [{
    n:'Script with lanes in the player',
    c:'Notes and transcript now have the same title, buttons and tabs in the same place. Search and the speaker choice share one line, and the player lines up with the spoken words. Press a lane to jump to a voice or a name to hear just that person.',
    l:'Opening all three lanes leaves room for fewer lines of speech. The folded player hides who speaks next.',
    r:[['Mistral speech to text',mb('3768d985-f9d9-4a1c-a1a6-2a3c012742dd')],['Fireflies soundbite',mb('d721e6e7-65b8-46c2-a0dc-3bfeb4f7c51f')]],
    s:[
      ['Lanes open in the player', () => render(true)],
      ['Lanes closed: one line at the foot', () => render(false)],
      ['One person chosen: only their lines and their lane', () => render(true,'JV')]
    ]
  }]
}

{
const HR = 56, NOW = 13 + 35 / 60, HOURS = [9, 10, 11, 12, 13, 14, 15, 16, 17, 18];
const on = day => CAL.filter(e => e.day === day);
const ev = (day, t) => CAL.find(e => e.day === day && e.t === t);
const isNext = e => e.day === 10 && e.at === 14;
const kind = (e, sel) => (e.rec ? ' to-rec' : ' to-come') + (sel ? ' on' : '');
const y = at => (at - 9) * HR;
// Short whole names for the narrow columns of Week and Month. The full title stands in the pane at the right.
const WK = { 'Zorvane quarterly planning': 'Zorvane planning', 'Halvik launch standup': 'Halvik standup', 'Quillet weekly sync': 'Quillet sync', 'Quillet design review': 'Quillet review', 'Silparth hiring loop': 'Silparth hiring', 'Telodo roadmap sync': 'Telodo roadmap', 'Vantor budget review': 'Vantor budget', 'Brennix Labs onboarding': 'Brennix onboarding', 'Brennix Labs training': 'Brennix training', 'Fen-Karu launch retro': 'Fen-Karu retro', 'Beta release check': 'Beta check', 'Beta feedback round': 'Beta round' };
const MO = { 'Beta release check': 'Beta check', 'Beta feedback round': 'Beta round', 'Year in review': 'Review' };
const mo = t => MO[t] || t.split(' ')[0];
const k = t => s('to-k', t);

// The page bar. Same controls in the same places in every view.
const head = (title, facts, view, away, open) => d('phead',
  d('to-titles', s('h1 to-title' + (open ? ' open' : ''), title + I('down', 14)) + s('t4', facts)) + G +
  d('to-nav', btn('', 'left', 'ico quiet') + btn('Today' + k('T'), '', away ? '' : 'quiet') + btn('', 'right', 'ico quiet')) +
  d('seg to-views', each([['Day', 'D'], ['Week', 'W'], ['Month', 'M']], x => s(x[0] === view ? 'on' : '', x[0] + k(x[1])))));
const cal = (view, acts, body) => app('Meetings', 'Calendar', [['Move by ' + view, '← →'], ...acts], d('main', body));

// Day view
const grid = (day, chosen, now, meta) => pane(400, d('to-hours',
  HOURS.map(h => d('to-hr', s('t4', h + ':00'), `top:${y(h)}px`)).join('') +
  on(day).map(e => d('to-ev to-dev' + kind(e, e.t === chosen), s('to-t', clk(e.at)) + s('to-n', e.t) + s('to-m', meta(e)), `top:${y(e.at) + 1}px;height:${Math.max(30, e.len / 60 * HR - 2)}px`)).join('') +
  (now ? d('to-now', s('', '13:35'), `top:${y(now)}px`) : '')), 'to-daypane');
const card = (time, t, p, body, sel, action = '', come) => d('card to-card' + (sel ? ' on' : ''),
  d('to-ch', s('h2 to-when' + (come ? ' come' : ''), time) + s('h2 g', t) + faces(p) + action) + d('to-cb', body));
const list = (title, facts, cards) => pane(0, d('to-lh', s('h2', title) + G + s('t4', facts)) + cards, 'to-list');
const prep = (time, t, p, tasks, last, sel, action) => card(time, t, p, each(tasks, x => task(x, '')) + d('to-last t3', 'Last time: ' + last), sel, action, 1);

const day10 = () => cal('day', [['Join', '⌘T'], ['Actions', '⌘K']],
  head('Thursday, 10 December', 'Week 50 · 2 recorded · 49 min · 3 to come · Next at 14:00', 'Day') +
  d('body', grid(10, 'Quillet weekly sync', NOW, e => isNext(e) ? 'in 25 minutes' : e.rec ? e.len + ' min' : e.p.length > 1 ? 'Avery and Sam' : 'Jordan Vale') +
    list('Prepare', '3 meetings · 5 open tasks',
      prep('14:00', 'Quillet weekly sync', ['SO', 'JV', 'AQ'], ['Send the second layout to Jordan', 'Cut one line from the header', 'Check the header in a small window'], 'We chose the second layout.', 1, btn('Join', 'mic', 'pri')) +
      prep('16:00', 'Silparth hiring loop', ['JV'], ['Agree on the questions for round two'], 'Two people made it to round two.') +
      prep('17:00', 'Telodo roadmap sync', ['AQ', 'SO'], ['Ask for the export numbers'], 'Search comes before sharing.') +
      d('to-fin t3', I('right', 14) + 'Finished today, 2 meetings'))));

// Week view
const WD = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const week = sel => d('to-week',
  d('to-wh', s('', '') + [7, 8, 9, 10, 11, 12, 13].map((n, i) => d('to-wd' + (i > 4 ? ' we' : ''), s('t3', WD[i]) + s('to-num' + (n === 10 ? ' today' : ''), n))).join('')) +
  d('to-wb', d('to-gut', HOURS.map(h => d('to-hr', s('t4', h + ':00'), `top:${y(h)}px`)).join('') + d('to-now', s('', '13:35'), `top:${y(NOW)}px`)) +
    [7, 8, 9, 10, 11, 12, 13].map((n, i) => d('to-col' + (i > 4 ? ' we' : ''),
      HOURS.map(h => `<i class="to-line" style="top:${y(h)}px"></i>`).join('') +
      on(n).map(e => d('to-ev to-wev' + kind(e, e === sel), s('to-t', clk(e.at)) + s('to-n', WK[e.t] || e.t), `top:${y(e.at) + 1}px;min-height:${e.len / 60 * HR - 2}px`)).join('') +
      (n === 10 ? d('to-nowline', '', `top:${y(NOW)}px`) : ''))).join('')));

// The pane at the right has one order: title with facts, what was said, what is open, the actions.
const detail = (title, facts, who, sections, foot) => d('detail', d('dsec', s('h1', title) + d('t4', facts) + who) + sections + d('dfoot', foot));
const dsec = (t, body, c = '') => d('dsec' + c, s('h3', t) + body);
const todo = () => task('Send the second layout to Jordan', '') + task('Cut one line from the header', '') + task('Check the header in a small window', '');
const recSide = () => detail('Quillet design review', 'Wednesday 09.12.2026 · 9:53 · 30 min<br>Recorded', faces(['SO', 'JV']),
  dsec('Summary', d('read', 'We chose the second layout. Shorten the header by one line.')) + dsec('3 open', d('', todo())),
  btn('Open meeting', 'open', 'pri') + btn('Play', 'play'));
const comeSide = () => detail('Quillet weekly sync', 'Today, Thursday 10.12.2026 · 14:00 · 30 min<br>Starts in 25 minutes', faces(['SO', 'JV', 'AQ']),
  dsec('Last time', d('read', 'We chose the second layout.')) + dsec('3 still open', d('', todo())),
  btn('Join', 'mic', 'pri'));
const weekHead = open => head('December 2026', 'Week 50 · 07.12.2026 to 13.12.2026 · 6 recorded · 3h 15m · 5 to come', 'Week', 0, open);
const week50 = () => cal('week', std, weekHead() + d('body', week(ev(9, 'Quillet design review')) + recSide()));

// Month view: 30 November to 3 January. Day 0 is 30 November, 32 is 1 January.
const dn = n => n === 0 ? 30 : n > 31 ? n - 31 : n;
const li = e => d('to-ev to-li' + kind(e), s('to-t', clk(e.at)) + d('to-who', s('to-n', e.t) + d('to-sub', s('to-m' + (isNext(e) ? ' soon' : ''), e.len + ' min' + (isNext(e) ? ' · in 25 minutes' : '')) + G + faces(e.p))));
const month = () => cal('month', [['Open day', '↵'], ['Join', '⌘T'], ['Actions', '⌘K']],
  head('December 2026', '01.12.2026 to 31.12.2026 · 9 recorded · 12 to come', 'Month') +
  d('body', d('to-month', d('to-mh', WD.map((x, i) => s(i > 4 ? 'we' : '', x)).join('')) +
    [0, 1, 2, 3, 4].map(w => d('to-mr', [0, 1, 2, 3, 4, 5, 6].map(i => {
      const n = w * 7 + i, out = n < 1 || n > 31, l = out ? [] : on(n).sort((a, b) => n === 10 ? (a.rec || 0) - (b.rec || 0) : 0);
      return d('to-cell' + (i > 4 ? ' we' : '') + (out ? ' out' : '') + (n === 10 ? ' sel' : ''),
        d('to-cn', s('to-num' + (n === 10 ? ' today' : ''), dn(n)) + (n === 32 ? s('t4', 'Jan') : '')) +
        each(l.slice(0, 3), e => d('to-ev to-mev' + kind(e), s('to-t', clk(e.at)) + s('to-n', mo(e.t)))) +
        (l.length > 3 ? d('to-more t4', (l.length - 3) + ' more') : ''));
    }).join(''))).join('')) +
    detail('Thursday, 10 December', '2 recorded · 3 to come', '',
      dsec('Recorded', on(10).filter(e => e.rec).map(li).join(''), ' to-lis') + dsec('To come', on(10).filter(e => !e.rec).map(li).join(''), ' to-lis'),
      btn('Join Quillet weekly sync', 'mic', 'pri'))));

// Another day
const day9 = () => cal('day', [['Open meeting', '↵'], ['Back to today', 'T'], ['Actions', '⌘K']],
  head('Wednesday, 9 December', 'Week 50 · 2 recorded · 1h 11m · Yesterday', 'Day', 1) +
  d('body', grid(9, 'Quillet design review', 0, e => e.len + ' min') +
    list('Left open', '2 meetings · 3 open tasks',
      card('9:53', 'Quillet design review', ['SO', 'JV'], task('Send the second layout to Jordan', 'SO', 0, '11.12.2026') + task('Cut one line from the header', 'JV') + task('Check the header in a small window', 'SO') + d('to-last t3', 'Summary: We chose the second layout. Shorten the header by one line.'), 1, btn('Open', 'open', 'pri')) +
      card('14:00', 'Vantor budget review', ['AQ'], d('to-none t2', 'Nothing left open.') + d('to-last t3', 'Summary: Travel is within budget. Tools move to January.')))));

// The date title is pressed: a small month over the week.
const picker = () => d('to-pick', d('to-pt', s('h2 g', 'December 2026') + btn('', 'left', 'ico') + btn('', 'right', 'ico')) +
  d('', d('to-pr to-ph', s('', 'Wk') + each(['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'], x => s('', x))) +
  [49, 50, 51, 52, 53].map((wk, w) => d('to-pr' + (wk === 50 ? ' cur' : ''), s('t4', wk) + [0, 1, 2, 3, 4, 5, 6].map(i => {
    const n = w * 7 + i, out = n < 1 || n > 31, l = out ? [] : on(n);
    return s('to-pd' + (out ? ' out' : '') + (n === 10 ? ' is' : ''), dn(n) + s('to-dots', (l.some(e => e.rec) ? '<i></i>' : '') + (l.some(e => !e.rec) ? '<i class="up"></i>' : '')));
  }).join(''))).join('')) +
  d('to-key t4', '<i></i>Recorded<i class="up"></i>Upcoming') +
  d('to-pf', s('t3 g', 'Pick a day or week') + btn('Today' + k('T'), '')));
const jump = () => cal('week', [['Go to date', '↵'], ['Close', 'esc']], weekHead(1) + d('body', week(ev(10, 'Quillet weekly sync')) + comeSide()) + picker());

R4.today = [{ n: 'Day, week and month', rec: 1,
  c: 'One calm top bar holds the date, its facts, the arrows, Today and the choice of day, week or month. A meeting looks the same in all three views, and the pane at the right always reads in the same order. Meetings still to come carry a blue edge.',
  l: 'Week and Month use shortened meeting names, with the full name in the pane at the right. Week gives short meetings extra height and Month shows at most three meetings a day. The date tile and the small grey overview strip are gone.',
  r: [['Untitled UI calendars', 'https://www.untitledui.com/react/components/calendars'], ['Superhuman calendar', mb('c9d59860-7fb1-4eea-950d-fa98f5b40803')], ['Cron', rf('73dce20e-c1af-4a8b-badb-298e730af21f')], ['ClickUp planner', mb('98725157-dec0-46de-a5d8-3e929a80e05e')]],
  s: [['Day, today: the hours with the prep list beside them', day10], ['Week 50: the chosen meeting has its summary at the right', week50], ['Month December: the chosen day opens a list at the right', month], ['Another day, 9 December: what it left open, Today leads back', day9], ['The date title pressed: jump to any date', jump]] }];
}

{
  const standup = { ...M[0], x: 'The store page copy is ready. Screenshots follow tomorrow.' }, planning = { ...M[1], n: 2 };
  const sync = CAL.find(m => m.day === 1);
  const weekly = { t: sync.t, d: '01.12.2026', h: clk(sync.at), l: sync.len + 'm', p: sync.p };
  const date = m => (m.d === 'Today' ? '10.12.2026' : m.d);
  const stamp = m => date(m).split('.').reverse().join('') + m.h.padStart(5, '0');

  // Older recordings are represented by a count and the latest known example.
  const folder = (name, items, older = 0, last = null, children = []) => {
    const records = items.concat(children.map(f => f.latest), last || []);
    const latest = records.sort((a,b) => stamp(b).localeCompare(stamp(a)))[0];
    const count = items.length + older + children.reduce((n, f) => n + f.count, 0);
    return { name, items, older, children, latest, count };
  };
  const unfiled = folder('Unfiled', [standup, weekly], 5);
  const halvik = folder('Halvik', [], 5, {d:'27.11.2026', h:'11:00'});
  const vantor = folder('Vantor', [M[3]], 1);
  const clients = folder('Client projects', [planning, M[6]], 4, null,
    [folder('Brennix Labs', [M[4]]), halvik, vantor]);
  const product = folder('Product', [M[2], M[5]], 4);
  const roots = [unfiled, clients, product, folder('Hiring', [M[7]], 2),
    folder('Workshops', [], 7, {d:'09.11.2026', h:'13:00'})];

  const crumb = () => d('phead', btn('Meetings','left','quiet fo-back') + s('h1','All folders') +
    s('t3 num', roots.reduce((n,f) => n + f.count, 0) + ' meetings · 19h 20m') + G + btn('New folder','plus'));
  // Every level steps in by 24, with one guide line under the arrow of each folder above.
  const line = (cls, level, h) => d('row fo-line ' + cls, each([...Array(level).keys()], k => `<i class="fo-guide" style="left:${16 + 24 * k}px"></i>`) + h, `padding-left:${8 + 24 * level}px`);
  const cells = (open = '', people = '', day = '', hour = '', length = '') => s('fo-open', open) + s('fo-faces', people) +
    s('fo-date', day) + s('fo-time', hour) + s('fo-length', length);
  const head = () => d('fo-cols sec', s('g','Name') + cells('Tasks','People','Date','Time','Length'));
  const leaf = (m, level, selected, drag) => line(m === selected ? (drag ? 'fo-source' : 'on') : '', level,
    s('fo-slot','') + s('fo-icon', I('wave',14)) + s('g cut', m.t) +
    cells(m.n ? tag(m.n + ' open') : '', faces(m.p), m.d, m.h, m.l));
  const carried = () => d('fo-plate', I('wave',14) + standup.t) + hand('left:322px;top:20px');
  const branch = (f, level, open, selected, drag) => {
    const expanded = open.includes(f), target = drag && f === halvik;
    return line('fo-folder' + (target ? ' fo-target' : ''), level,
      s('fo-slot', I(expanded ? 'down' : 'right', 14)) + s('fo-icon', I('folder',14)) +
      d('g fo-name', s('b cut', f.name) + s('t4', f.count)) +
      (target ? s('fo-drop', 'Drop here to move') + carried() : cells('', '', f.latest.d, f.latest.h))) +
      (expanded ? each(f.children, child => branch(child, level + 1, open, selected, drag)) +
        each(f.items, m => leaf(m, level + 1, selected, drag)) +
        (f.older ? line('fo-more', level + 1, s('fo-slot','') + s('fo-icon', I('down',14)) +
          s('g','Show ' + f.older + ' older ' + (f.older === 1 ? 'meeting' : 'meetings'))) : '') : '');
  };
  const preview = m => d('detail',
    d('fo-title', s('h1', m.t) + s('t3 num', date(m) + ' ' + m.h + ' · ' + parseInt(m.l) + ' min · ' + m.f) + faces(m.p)) +
    d('dsec', s('h3','Summary') + d('read',m.x)) +
    d('dsec', s('h3','Decisions') + '<ul class="read fo-points">' + each(m === planning ?
      ['Ship to the design partners first.', 'Keep the old export path until the migration finishes.'] :
      ['Use the approved store page copy.', 'Add the screenshots on Friday.'], t => '<li>' + t + '</li>') + '</ul>') +
    (m === planning ? d('dsec', s('h3','Action items') + d('', task('Draft the release note','SO',0,'11.12.2026') +
      task('Final check of the partner list','AQ',0))) : '') +
    d('dfoot', btn('Open meeting','','pri')));
  const view = drag => {
    const selected = drag ? standup : planning;
    const open = drag ? [unfiled, clients] : [clients, vantor, product];
    return app('Meetings', 'Folders', drag ? [['Drop to move',''],['Cancel','esc']] : std,
      d('main', crumb() + d('body', d('g fo-tree', head() + d('fo-rows', each(roots, f => branch(f, 0, open, selected, drag)))) + preview(selected))));
  };
  R4.folders = [
  { n: 'Folders that open in place', rec: 1, w: 'You see the folder, its folders and its meetings in one list, and nothing jumps sideways.', c: 'Open several folders in one list, and tasks, people, date, time and length stand in the same columns in every folder. While you drag, the meeting stays faintly in its place the pointer is a closed hand and the folder that takes it lights up.', l: 'You lose the side by side columns. The path and meeting preview stay visible.', r: [['Superhuman Docs folders', mb('059c3eb8-0b1d-4fda-8800-9b3369ea5824')]],
      s: [
        ['Two folders open, one meeting chosen', () => view(false)],
        ['A meeting is dragged into another folder', () => view(true)]
      ] }
  ];
}

{
  const cnt2 = n => n ? n + (n > 1 ? ' matches' : ' match') : '';
  const q = t => t.replace(/Quillet/g, '<mark>Quillet</mark>');

  // The page behind the panel: Meetings, list left and the chosen meeting right. It only sets the scene.
  const behind = () => app('Meetings', 'All meetings', std, d('main',
    d('phead', gf(field('Search meetings and folders…')) + s('t3', '37 meetings')) +
    d('body', pane(320, d('rule', each(M.slice(0, 7), (m, i) => d('row two2' + (i === 1 ? ' on' : ''), d('g two', s('b', m.t) + s('t4', m.d + ' ' + m.h + ' · ' + m.l)))))) +
      pane(0, s('h1', M[1].t) + s('t3', '10.12.2026 9:53 · 25 min · Client projects') + d('read sr-gap', M[1].x), 'pad'))));

  const hit = ([icon, title, text, n, date], on) => d('row two2' + (on ? ' on' : ''),
    I(icon, 14) + d('g two', s('b', q(title)) + s('t2 sr-x', q(text))) + s('t4 sr-n', cnt2(n)) + s('t4 sr-d', date));

  const panel = (query, list, foot) => behind().replace(/<\/div>$/, '<div class="sr-scrim"></div>' + d('sr-panel',
    d('sr-head', I('search', 14) + s('g sr-q' + (query ? '' : ' t3'), query ? query + '<i class="sr-caret"></i>' : '<i class="sr-caret"></i>Search meetings and dictations…') +
      (query ? btn('', 'x', 'ico quiet') : '') + s('btn', 'All kinds · By date' + I('down', 14))) +
    d('sr-list', list) +
    d('sr-foot', foot + G + s('act', 'Open' + key('↵')) + '<i class="vr"></i>' + s('act', 'Actions' + key('⌘K')) + '<i class="vr"></i>' + s('act', 'Close' + key('esc')))) + '</div>');

  const meetings = [
    ['wave', 'Halvik launch standup', '… the store page reuses the Quillet screenshot frame.', 1, 'Today'],
    ['wave', 'Quillet design review', '… the second layout wins for Quillet, the header loses a line.', 2, '09.12.2026'],
    ['wave', 'Vantor budget review', '… the tool budget for Quillet moves to January.', 1, '09.12.2026'],
    ['wave', 'Brennix Labs onboarding', '… the first training shows the Quillet layout next Tuesday.', 1, '08.12.2026'],
    ['wave', 'Telodo roadmap sync', '… search for Quillet comes before sharing, export waits.', 1, '07.12.2026'],
    ['wave', 'Quillet weekly sync', '… the Quillet beta list is complete, one bug moves on.', 2, '01.12.2026']
  ];
  const dictation = ['mic', 'Send the Quillet review notes to Jordan before Friday.', 'Dictated in Notes', 1, '09.12.2026'];

  // Nothing is typed here, so nothing is highlighted.
  const recent = (t, date, on) => d('row' + (on ? ' on' : ''), I('clock', 14) + s('g', t) + s('t4 sr-d', date));
  const opened = m => d('row two2', I('wave', 14) + d('g two', s('b', m.t) + s('t2 sr-x', (m.t === 'Quillet design review' ? 'Product' : m.f) + ' · ' + m.l)) + s('t4 sr-d', m.d));

  R4.search = [{
    n: 'The panel of today, better made', rec: 1, w: '',
    c: 'Every result has its title above its text, so all text starts at one edge. Match counts and dates stand in their own columns. The panel, its menu and its keys work as they do today.',
    l: 'Each result is two lines high, so a long list scrolls a little sooner. The second state with last searches and last opened meetings is new, the picture of today only shows a typed search.',
    r: [],
    s: [
      ['Quillet typed, results in groups', () => panel('Quillet',
        d('sec sr-group', 'Meetings') + each(meetings, (m, i) => hit(m, i === 0)) + d('sec sr-group', 'Dictations') + hit(dictation),
        s('t2', '7 results'))],
      ['Nothing typed yet, the last searches and meetings', () => panel('',
        d('sec sr-group', 'Last searches') + recent('Quillet', 'Today', 1) + recent('export path', 'Today') + recent('release note', '09.12.2026') +
        d('sec sr-group', 'Last opened') + each([M[1], M[0], M[2], M[4]], opened),
        s('t3', 'Type to search'))]
    ]
  }];
}

{
  const recorded = CAL.filter(m => m.rec).sort((a,b) => b.day-a.day || b.at-a.at)
  const date = day => day === 10 ? 'Today' : String(day).padStart(2,'0') + '.12.2026'
  const stamp = m => date(m.day) + ' ' + Math.floor(m.at) + ':' + String(Math.round(m.at*60)%60).padStart(2,'0')
  const history = recorded.filter(m => m.p.includes('JV')).slice(0,6)
  const people = PP.map(([id,name,company,last,count],i) => {
    const meeting = recorded.find(m => m.p.includes(id))
    const day = meeting ? meeting.day : parseInt(last,10)
    return {id,name,company,count,day,at:meeting?.at || 0,source:i%3===2?'Meeting':'Contacts',
      email:name.toLowerCase().replace(' ','.')+'@example.com'}
  }).sort((a,b) => b.day-a.day || b.at-a.at || a.name.localeCompare(b.name))
  const jordan = people.find(p => p.id==='JV')
  const job = {AQ:'Design director',JV:'Product lead',SO:'Engineer',RB:'Account lead',LM:'Researcher',TK:'Finance manager'}
  const role = p => job[p.id]+' · '+p.company
  const bartop = () => d('phead',d('field',I('search',14)+s('g t3','Search people or emails…'))+s('btn','Everyone'+I('down',14)))
  const group = (title,n) => d('pe-group',s('h3',title)+s('t3',n))
  const voice = n => d('pe-voice',btn(I('play',14),'','ico quiet')+s('t3',n===1?'1 sample':'3 samples'))
  const identity = (id,name,sub) => d('pe-id',av(id,28)+d('two',s('b',name)+s('t4',sub)))
  const contact = p => {
    const label = p.count+' of 24 meetings in the last 30 days'
    return `<span class="pe-meter" tabindex="0" aria-label="${label}" data-label="${label}">${bar(p.count/24*100)}</span>`
  }
  const grid = narrow => pane(0,
    d('pe-grid pe-head',s('','Name')+(narrow?'':s('','Email'))+s('','Source')+s('','Contact · 30 days')+
      s('pe-num','Meetings')+s('pe-num pe-sort','Last met ↓')+(narrow?'':s('','Voice')))+
    group('Needs a name',1)+
    d('row pe-grid pe-unknown',identity('?','Speaker 3',M[1].t)+(narrow?'':s('t3','–'))+s('t3','–')+s('t3','–')+
      s('pe-num','1')+s('pe-num','Today')+(narrow?'':voice(1)))+
    group('People',people.length)+
    each(people,p => d('row pe-grid'+(narrow && p===jordan?' on':''),
      identity(p.id,p.name,role(p))+(narrow?'':s('t2 cut',p.email))+s('t2',p.source)+contact(p)+
      s('pe-num',p.count)+s('pe-num',date(p.day))+(narrow?'':voice(p.count>6?3:1))))+
    d('pe-foot t4','Each bar shows how many of your 24 meetings in the last 30 days included that person.'),
    'pe-table'+(narrow?' pe-small':''))
  const open = [['Cut one line from the header',''],['Book the first training','15.12.2026']]
  const sect = (title,n,body) => d('dsec',d('pe-title',s('h3',title)+(n?s('t3',n):''))+d('pe-list',body))
  const figure = (value,label) => d('card',d('h1',value)+s('t4',label))
  const card = () => d('pe-contact',d('pe-email',s('g cut',jordan.email)+s('t4','From '+jordan.source))+
      d('pe-stats',figure('34%','Talk time')+figure('4h 45m','Together, 30 days')))+
    sect('Open with Jordan',open.length,each(open,x=>task(x[0],'',0,x[1])))+
    sect('Recent meetings','',each(history.slice(0,3),m=>d('row task',I('wave',14)+s('g cut',m.t)+s('t4',stamp(m)))))+
    d('dsec',s('h3','Note')+d('read','Prefers short calls before noon.'))
  const notes = ['Two tasks still open','Checked the dictionary import','Chose the second layout',
    'Walked through the accounts','Flagged the late handover','Two candidates made the next round']
  const timeline = () => d('pe-line',each(history,(m,i)=>d('pe-event',
    d('t4',stamp(m))+d('b cut',m.t)+d('t2 cut',notes[i]))))
  const local = 'Rotterdam'+s('t3',' · 13:35 local')
  const facts = [
    ['Work',[['Job title','Product lead'],['Company',jordan.company],['Department','Product','down'],['Since','March 2024','down']]],
    ['Personal',[['Location',local],['Age','38'+s('t3',' · 14.03.1988'),'cal'],['Gender','Man','down'],['Pronouns','he/him','down'],['Languages','English, Dutch','down']]],
    ['Contact',[['Email',jordan.email],['Phone','']]]
  ]
  const menu = () => d('pe-menu',each(['Woman','Man','Non-binary','Not set'],x=>
    d('row'+(x==='Man'?' on':''),s('g',x)+(x==='Man'?I('check',14):''))))
  const details = edit => d('pe-groups'+(edit?' pe-edit':''),each(facts,([title,rows])=>
    d('pe-set',d('pe-title',s('h3',title)+(title==='Contact'?G+s('pe-add t2',I('plus',14)+'Add field'):''))+
      d('pe-box',each(rows,([label,value,icon])=>d('pe-kv'+(edit&&label==='Gender'?' pe-now':''),
        s('t3',label)+d('pe-value',s('cut'+(value?'':' t3'),value||'Add')+(edit&&icon?I(icon,14):''))+
        (edit&&label==='Gender'?menu():'')))))))
  const foot = tab => tab==='Edit details'?d('dfoot',btn('Cancel')+btn('Save','','pri')):
    tab==='Details'?d('dfoot pe-private',s('t4','Only on this Mac. You fill this in, the app never guesses it.')+s('pe-act',btn(I('pen',14)+'Edit',''))):
    d('dfoot',btn(I('pen',14)+'Edit',''))
  const panel = tab => d('detail'+(tab.includes('etails')?' pe-about':''),d('pe-top',
    d('dhead',av('JV',36)+d('g two',s('h2',jordan.name)+s('t4',role(jordan)))+
      btn(I('x',14),'','ico quiet'))+tabs(tab==='Edit details'?'Details':tab,['Card','Details','Timeline','Voice']))+
    (tab==='Card'?card():tab==='Timeline'?timeline():details(tab==='Edit details'))+foot(tab))
  const screen = tab => app('People',people.length+' people · 1 unnamed',
    [...(tab==='Edit details'?[['Save','⌘↵'],['Cancel','esc']]:tab?[['Ask about Jordan','⌘J']]:[['Open card','↵'],['Ask','⌘J']]),['Actions','⌘K']],
    d('pe-page',bartop()+d('pe-split',grid(!!tab)+(tab?panel(tab):''))))
  R4.people = [{
    n:'Your table, with a card and a timeline',
    c:'You can now add personal details to a person, such as job title, location and age. A new Details tab keeps them in three short groups, and editing happens in the same places. The table shows each job title beside the company.',
    l:'The details are only as good as what you type. As before, an open person hides email and voice samples in the table, you sort from the column headings and the small voice waves are gone.',
    s:[['The full table shows contact over the last 30 days.',()=>screen()],
      ['Jordan’s card shows open tasks and recent meetings.',()=>screen('Card')],
      ['Jordan’s details show what you typed about work, life and contact.',()=>screen('Details')],
      ['You edit every detail in place, and each one is optional.',()=>screen('Edit details')],
      ['Jordan’s timeline shows what happened at each meeting.',()=>screen('Timeline')]]
  }]
}

{
  const words = DW.map(([word,type,heard,count]) => ({
    word,type,count,forms:heard.split(', ').concat(word==='Halvik'?['hall vick']:[])
  }))
  const chosen = words.find(w=>w.word==='Halvik')
  const categories = ['Company','Person','Product','Term']
  const queue = [
    ['brannix','Brennix',2],['tell Odo','Telodo',5],['fen car','Fen-Karu',6],
    ['sil path','Silparth',7],['okay R','OKR',3]
  ]
  const all = 'All words '+words.length, review = 'To review '+queue.length
  const views = active => s('seg',each([all,review],x=>s(x===active?'on':'',x)))
  const filters = d('di-filters',chip('All '+words.length,1)+each(categories,c=>
    chip(c+' '+words.filter(w=>w.type===c).length)))
  const frame = (active,actions,bartop,body) => app('Dictionary','Dictionary',actions,
    d('di-page',d('phead',views(active)+bartop)+d('di-split',body)))
  const search = d('field',I('search',14)+s('g t3','Search words…'))
  const total = words.reduce((n,w)=>n+w.count,0)
  const table = () => pane(0,
    d('di-grid di-head',s('','Word')+s('','Category')+s('','Heard as')+s('di-num','Corrections'))+
    each(words,w=>d('row di-grid'+(w===chosen?' on':''),
      s('b',w.word)+s('t2',w.type)+s('t2 cut',w.forms.join(', '))+s('di-num',w.count)))+
    d('di-foot t4',words.length+' words · '+total+' corrections'),'di-table')
  const examples = [[0,'We ship the ',' page on Friday.'],[6,'The ',' team wrote the handover.']]
  const inspector = () => d('detail',
    d('di-title',d('dhead',s('h1',chosen.word)+tag(chosen.type))+
      s('t4',chosen.count+' corrections · Last used today'))+
    d('dsec',s('h3','Heard as')+d('di-forms',each(chosen.forms,x=>chip(x))+chip(I('plus',14))))+
    d('dsec',s('h3','In your meetings')+d('di-examples',each(examples,([index,before,after],i)=>
      d('di-example',d('di-line',s('g b cut',M[index].t)+s('t4',M[index].d))+
        d('read',before+'<mark>'+chosen.word+'</mark>'+after)+
        d('t3',before+s('done',chosen.forms[i])+after)))))+
    d('dfoot',btn(I('pen',14)+'Edit','')))
  const pending = () => pane(300,each(queue,([heard,word,index])=>{
    const saved = words.some(w=>w.word===word)
    return d('row two2 di-item'+(saved?'':' on'),d('g',
      d('di-line',s('t2',heard)+I('right',14)+s('g b',word)+
        (saved?s('t4','Add variant'):tag('New word','bl')))+
      d('di-line t4',s('g cut',M[index].t)+s('',M[index].d))))
  }),'di-queue')
  const [heard,word,index] = queue[0]
  const decision = () => pane(0,
    d('di-title',d('h2',M[index].t)+d('t4',M[index].d+' · 04:12 into meeting'))+
    d('h1 di-quote','“Then we show the <mark>'+heard+'</mark> team how the new header works.”')+
    d('di-audio',btn(I('play',14),'','ico')+wave(102,3,38)+s('t4','0:06'))+
    d('di-form',s('t3','Should be')+d('di-line',d('field',s('b',word))+s('t4','Heard 4 times'))+
      s('t3','Category')+d('di-forms',each(categories,c=>chip(c,c==='Company')))+
      s('','')+d('di-line',box(1)+'Fix all 4 matches across 3 meetings')+
      s('','')+d('di-actions',btn(I('check',14)+'Add word','','pri')+btn('Not a mistake')+btn('Later'))),'pad di-review')
  R4.dictionary = [{
    n:'All words and a review tab',
    c:'Search, filters and the two views now share one bar, so the list and the word details start on one line. Review puts the new word, its category and the three answers in one straight column.',
    l:'Edits move from the row to the side panel. Sentences stay in the review list until you decide what to do.',
    s:[['See what the app heard and where it made corrections.',()=>frame(all,[['Add word','⌘N'],['Actions','⌘K']],search+filters,table()+inspector())],
      ['Review each suggestion to accept it, dismiss it or come back later.',()=>frame(review,[['Add word','↵'],['Not a mistake','⌫'],['Play','Space']],s('g','')+s('t3','2 reviewed today'),pending()+decision())]]
  }]
}

{
  const grip = '<svg class="te-grip" width="12" height="16" aria-hidden="true">' +
    [3,8,13].map(y => [3.5,8.5].map(x => `<circle cx="${x}" cy="${y}" r="1.15"/>`).join('')).join('') + '</svg>';
  const label = ([name,icon]) => grip + I(name === 'Quotes' ? 'quote' : icon,14) + name;
  const library = (drag,hint) => pane(180,
    d('te-head', s('h3','Blocks')) + d('te-list', each(TB,(b,i) =>
      d('te-block' + (drag && i===1 ? ' te-source' : '') + (hint && i===3 ? ' te-hover' : ''), label(b) + (hint && i===3 ? openHand('left:104px;top:8px') : '')))) +
    d('te-auto t4','Filled by the app') + d('te-tags', tag('title') + tag('date') + tag('people')) + rz(), 'deep te-library');
  const bullets = (...items) => '<ul class="read">'+each(items,t=>'<li>'+t+'</li>')+'</ul>';
  const parts = [
    ['Needs','Bullets','Use the client’s words to describe each request.',bullets('Training before Christmas','One account per person')],
    ['Decisions','','',bullets('Eight people will join the first group.','Use the team list to create accounts.')],
    ['Answers','Bullets','Name the person who gave each answer.',bullets('<b>Jordan</b> offered training on Tuesday.','<b>Sam</b> said the accounts were ready.')],
    ['Next steps','Tasks','Give each task an owner and a due date. Use the date that was said in the call.',task('Book the first training','JV',0,'15.12.2026')+task('Send the account list','SO',0,'11.12.2026')]
  ];
  const insertion = d('te-insert', s('', I('plus',14) + 'Drop Decisions here') +
    d('te-block te-ghost', label(TB[1])) + hand('left:304px;top:30px'));
  const head = () => d('phead', s('h1','Client call') + s('te-caret',I('down',14)) + s('t3','3 blocks') + G +
    s('t2','Use for new meetings') + sw(1) + s('te-gap','') + seg([['Blocks','grid'],['Text','doc']],'Blocks') + btn('','copy','ico') + btn('','plus','ico'));
  const page = (drag=false,hint=false,wide=false) => {
    const sections = parts.filter((_,i)=>drag || i!==1);
    const chosen = name => !drag && name==='Next steps';
    const tall = name => name==='Next steps' ? ' te-tall' : '';
    const editor = d('te-head', s('h3','Instructions') + G + s('t4','For the whole note')) +
      d('te-intro', d('read t2','Use short sentences. Name each speaker.')) +
      each(sections,([name,format,copy])=>name==='Decisions'?insertion:
        d('card te-part'+tall(name)+(chosen(name)?' on':''), d('te-title',grip+s('h3 g',name)+s('t4',format))+d('read t2',copy)))+
      (drag?'':d('row te-add t2',I('plus',14)+'Add a block')) + rz(wide);
    const example = d('te-head', s('h3 g','Example') + btn('Brennix Labs onboarding','wave')) +
      d('te-intro', d('h2','Brennix Labs onboarding') + d('t4','08.12.2026 at 10:30 · 35 min')) +
      each(sections,([name,,,content])=>d('te-example'+tall(name)+(name==='Decisions'?' te-new':'')+(chosen(name)?' te-chosen':''),
        d('te-title',s('h3 g',name)+(name==='Decisions'?tag('New','bl'):''))+content));
    const over = hint ? d('te-tip', s('b','Quotes') + s('t2','Keeps exact wording and names the speaker.')) :
      wide ? pull('left:615px;top:476px') + d('te-widths', 'Editor 448 · Example 296') : '';
    return app('Templates','Templates',[['Save','⌘S'],['Actions','⌘K']], d('main te-body', head() +
      d('body', library(drag,hint) + pane(wide?448:0,editor,'te-editor') + pane(wide?296:344,example,'up te-preview')) + over));
  };
  R4.templates = [{
    n:'Blocks, editor and live example, tighter blocks',rec:1,
    c:'Drag blocks into a template and see the result beside it, each section level with its example. All three panels can be pulled wider or narrower. The hint for Quotes now sits right next to its block.',
    l:'The template list is now in the menu beside the name. You need to switch to Text to edit placeholders.',
    r:[['Gamma themes',mb('5e75c38f-7b64-45d7-9472-9faeb155a73d')],['Craft',mb('9f9c1e8e-3d03-4e2f-8292-e7983e6dda4f')]],
    s:[['Editing a template',()=>page()],['A block is dragged in, and the example shows it',()=>page(true)],['The pointer on a block: a short hint says what it writes',()=>page(false,true)],
      ['Every panel can be pulled wider or narrower, a double click on the edge brings back the standard width',()=>page(false,false,true)]]
  }];
}

{
  const TODAY = [
    ['13:24', 'Mail', 'Hi Sam, the old export path stays until the end of January. After that the weekly file comes from the new one. I will write to the partners on Monday.', '0:21'],
    ['12:48', 'Notes', 'Ideas for the header: one line less, the date at the left and the search field across the whole width.', '0:12'],
    ['11:56', 'Messages', 'I am five minutes late, please start with the budget.', '0:04'],
    ['11:32', 'Mail', 'Dear Rune, the accounts are ready. The first training is next Tuesday at ten.', '0:09'],
    ['9:12', 'Browser', 'How do other apps show a talk with more than ten speakers?', '0:05']
  ];
  const YESTERDAY = [
    ['13:05', 'Notes', 'Send the Quillet review notes to Jordan before Friday.', '0:04'],
    ['11:40', 'Mail', 'Hi Lena, the roadmap call moves to Monday at ten. Same link as before.', '0:07'],
    ['9:31', 'Messages', 'The Vantor numbers are in, I will look tonight.', '0:03']
  ];
  const words = t => t.trim().split(/\s+/).length;
  const sum = l => l.reduce((n, e) => n + words(e[2]), 0);
  // One grid for every entry: time, app, text, words, Play, Copy. The chosen one adds two actions under its text.
  const entry = ([time, where, text, len], on) => {
    const k = on ? '' : 'quiet';
    return d('row dc-e' + (on ? ' on' : ''), d('dc-g',
      s('dc-time', time) + s('t2', where) + d('read', text) + s('t4 dc-words', words(text) + ' words') +
      btn(len, 'play', 'dc-btn ' + k) + btn('Copy', 'copy', 'dc-btn ' + k) +
      (on ? d('dc-more', btn('Improve', 'spark') + btn('Into a note', 'doc')) : '')));
  };
  const day = (name, l, first) => d('dc-day', s('h2', name) + G + s('t3', l.length + ' dictations · ' + sum(l) + ' words')) +
    d('rule', each(l, (e, i) => entry(e, first && !i)));

  R4.dictations = [{
    n: 'Feed with full text', rec: 1, r: [['Voicenotes', mb('9c662958-7b5e-45c3-b5cc-7dd166426f05')]],
    c: 'Read each dictation in full and play it from the list. Time, app, words and the two buttons stand in the same columns on every entry. Select a dictation to improve it or turn it into a note.',
    l: 'Full text takes more room than a single line per dictation. The separate reading pane goes away.',
    s: [['Today’s five dictations with the latest one selected, yesterday below', () => app('Dictations', 'Dictations', [['Copy text', '⌘C'], ['Actions', '⌘K']], d('main',
      d('phead', gf(field('Search dictations…')) + s('btn', 'All apps' + I('down', 14))) +
      d('dc-list', day('Today', TODAY, 1) + day('Yesterday', YESTERDAY))))]]
  }];
}

{
  const sum = a=>a.reduce((n,x)=>n+x,0);
  const number = n=>n.toLocaleString('en-US');
  const duration = m=>[m>=60?Math.floor(m/60)+'h':'',m%60?m%60+'m':''].filter(Boolean).join(' ') || '0m';
  const date = i=>String(i<20?i+11:i-19).padStart(2,'0')+(i<20?'.11':'.12');
  const words = [540,780,650,0,320,890,770,630,510,960,0,0,720,810,450,620,930,0,310,560,780,0,820,0,340,319,910,730,1320,86];
  const apps = [['Notes',74],['Mail',46],['Messages',32],['Browser',21],['Other',11]];
  const types = [['Standup',9],['Design review',6],['One on one',4],['Planning',3],['Workshop',2]];
  const total = pairs=>sum(pairs.map(x=>x[1]));
  const weeks = [0,5,12,19,26];
  const weekly = values=>weeks.map((start,i)=>sum(values.slice(start,weeks[i+1])));
  // November sample followed by the shared December calendar.
  const recorded = CAL.filter(m=>m.rec);
  const december = list=>Array.from({length:10},(_,i)=>sum(list.filter(m=>m.day===i+1).map(m=>m.len)));
  const minutes = [45,30,40,0,0,30,46,25,30,24,0,0,35,20,30,35,20,0,30,0,...december(recorded)];
  const withJordan = recorded.filter(m=>m.p.includes('JV'));
  const jordan = weekly([0,30,0,0,0,0,16,...Array(13).fill(0),...december(withJordan)]);
  const people = [['AQ','Avery Quinn',370],['JV','Jordan Vale',sum(jordan)],['SO','Sam Ortega',210],['RB','Rune Brandt',80],['LM','Lena Mori',40]];
  const ranking = (count,selected=false)=>each(people.slice(0,count),([id,name,time],i)=>
    d('row in-person'+(selected?' two2':'')+(selected && i===1?' on':''),s('in-place',i+1)+av(id,selected?28:20)+
      s('in-name cut',name)+bar(100*time/people[0][2])+s('in-time',duration(time))));
  const svg = (width,height,body)=>`<svg width="${width}" height="${height}" viewBox="0 0 ${width} ${height}">${body}</svg>`;
  const line = points=>`<polyline fill="none" stroke="currentColor" stroke-width="1.8" stroke-linejoin="round" stroke-linecap="round" points="${points.join(' ')}"/>`;
  const label = (x,y,t,cls='',anchor='middle')=>`<text class="${cls}" x="${x}" y="${y}" text-anchor="${anchor}">${t}</text>`;
  const chart = (values,width,height,max,ticks,names)=>{
    const start=64, end=width-40, top=20, bottom=height-20;
    const x=i=>start+i*(end-start)/4, y=m=>bottom-m/max*(bottom-top);
    return svg(width,height,each(ticks,t=>label(0,y(t)+4,t/60+'h','','start')+
      `<path d="M24 ${y(t)}H${width}" stroke="${t?'#2f3031':'#454647'}"/>`)+
      line(values.map((v,i)=>[x(i),y(v)]))+
      each(values,(v,i)=>`<circle cx="${x(i)}" cy="${y(v)}" r="4" fill="currentColor" stroke="#14110f" stroke-width="2"/>`+
        label(x(i),y(v)-9,duration(v),'in-value')+label(x(i),height-3,names[i])));
  };
  const spark = (data,tone)=>s('in-spark '+tone,svg(68,28,line(data.map((v,i)=>[2+i*16,26-24*v/Math.max(...data)]))));
  const figures = ()=>d('card in-stats',each([
    ['Words dictated',number(sum(words)),total(apps)+' dictations',weekly(words),'in-said'],
    ['Meeting words','48,360','Transcribed',[7380,9840,10520,8150,12470],'in-met'],
    ['Meetings',total(types),duration(sum(minutes))+' recorded',[3,6,6,3,6],'in-met'],
    ['Dictation pace','138','Words per minute',[128,146,131,141,144],'in-said']
  ],([name,value,caption,data,tone])=>d('in-figure',d('two',s('t2',name)+s('in-big',value)+s('t4',caption))+spark(data,tone))));
  const peak=words.indexOf(Math.max(...words));
  const activity = ()=>d('card in-activity',H('Daily activity',seg([['Dictated'],['Meetings']],'Dictated'))+
    d('in-days',each(words,(v,i)=>`<span title="${date(i)}.2026 · ${number(v)} words" class="${i===peak?'in-peak':v?'':'in-none'}" style="height:${100*v/words[peak]}%"></span>`))+
    d('in-axis',each([0,7,14,21,28],i=>s('',date(i),'grid-column:'+(i+1))))+
    d('r in-footer',s('t2','Busiest day')+s('b',date(peak)+'.2026 · '+number(words[peak])+' words')+G+s('t2',words.filter(Boolean).length+' of 30 days active')));
  const scope = '11.11.2026 – 10.12.2026';
  const range = ()=>btn('30 days','down');
  const page = body=>app('Insights','All stats stay on this Mac.',[['Ask','⌘J'],['Actions','⌘K']],body);
  const bar1 = ()=>d('phead',d('two g',s('h1','Overview')+s('t3',scope))+range()+btn('Copy summary','copy')+btn('Save image','','pri'));
  const story = (width,height)=>d('card in-story',H('You spent 2 hours less in meetings.',btn('Fold','down'))+
    d('r in-told',s('g t2 cut','You recorded '+duration(sum(minutes))+' in the last 30 days, down from 14h 40m between 12.10 and 10.11.')+s('t3','Meeting hours per week'))+
    d('in-met',chart(weekly(minutes),width,height,240,[0,120,240],['11.11 – 15.11','16.11 – 22.11','23.11 – 29.11','30.11 – 06.12','07.12 – 10.12'])));
  const rankCard = ()=>d('card in-rank',H('Who you meet with',s('btn quiet in-open','Open'+I('right',14)))+d('in-list',ranking(5)));
  const overviewBody = width=>d('main',bar1()+d('in-page',story(width,120)+figures()+d('in-pair',activity()+rankCard())));
  const overview = ()=>page(overviewBody(858));
  const detail = ()=>page(d('main',
    d('phead',d('r in-crumb',I('left',14)+s('t2','Insights')+I('right',14)+s('h2','Who you meet with'))+G+s('t3 in-scope',scope)+seg([['People','people'],['Folders','folder'],['Templates','doc']],'People')+range())+
    d('body',pane(320,ranking(5,true))+pane(0,
      d('r in-who',av('JV',44)+d('two g',s('h1','Jordan Vale')+s('t3',(withJordan.length+2)+' meetings in 30 days'))+btn('Open in People','people'))+
      d('in-trio',each([['Together',duration(sum(jordan))],['Talk time','34%'],['Tasks closed','7 of 9']],([name,v])=>d('card two',s('t2',name)+s('in-big',v))))+
      d('card',H('Hours per week',s('t3','Week starting Monday'))+d('in-met',chart(jordan,538,152,180,[0,60,120,180],['09.11','16.11','23.11','30.11','07.12'])))+
      d('in-last',d('h2','Last meetings')+d('in-rows',each(M.filter(m=>m.p.includes('JV')).slice(0,3),m=>row(m.t==='Quillet design review'?{...m,f:'Product'}:m,0,s('t2 in-when',m.d+' '+m.h))))),'pad in-person-page'))));
  const grip = ()=>I('drag',14);
  const tile = (title,body,count='',c='')=>d('card '+c,H(title,s('t3',count)+grip())+body);
  const streak = words.length-1-words.lastIndexOf(0);
  const calendar = d('in-calendar',each(['Mon','Tue','Wed','Thu','Fri','Sat','Sun'],t=>s('in-wd',t))+
    each(Array.from({length:35},(_,i)=>i-2),i=>{
      const cls=i<0?'in-out':i>=30?'in-future':!words[i]?'in-zero':i===29?'in-today':i>=30-streak?'in-current':'in-active';
      return s(cls,i<0?'':(i<20?11+i:i-19));
    }));
  const ring = ()=> {
    let offset=0;
    return svg(128,128,each(types,([,n],i)=>{
      const part=n/total(types)*360;
      const arc=`<circle cx="64" cy="64" r="55" pathLength="360" stroke="currentColor" fill="none" stroke-width="16" stroke-dasharray="${part-2} 360" transform="rotate(${offset-89} 64 64)" class="in-key${i}"/>`;
      offset+=part;
      return arc;
    })+label(64,73,total(types),'in-total'));
  };
  const streakTile = ()=>tile('Dictation streaks',d('r in-streak',d('g',s('h2',streak+' days')+s('t2','Current streak'))+d('g',s('h2','12 days')+s('t2','All-time best')))+calendar+
    d('r in-legend','11.11 – 10.12'+G+s('in-key-box in-zero','')+'No dictation'+s('in-key-box in-future','')+'Upcoming'));
  const appsTile = ()=>tile('Dictations by app',d('in-list',each(apps,([name,n])=>d('r in-item in-app',s('in-name',name)+bar(100*n/apps[0][1])+s('b in-num',n)))),total(apps));
  const typesTile = ()=>tile('Meetings by type',d('r in-types',ring()+d('g',each(types,([name,n],i)=>d('r in-item',s('in-dot in-key'+i,'')+s('g',name)+s('b in-num',n))))),total(types));
  const wordsTile = ()=>tile('Most used words',d('r in-words',each(['review 42','launch 36','Quillet 28','brief 24','notes 21'],v=>chip(v))));
  const more = ()=>page(d('main',bar1()+d('in-page',
    d('in-grid',tile('Who you meet with',d('in-list',ranking(5)))+streakTile())+
    d('in-grid in-low',appsTile()+typesTile())+wordsTile())));
  // The whole window at another width, scaled into the frame of the picture.
  const windowAt = (size,html)=>d('m',d('in-fluid '+size,html));
  // 1000 wide: factor 0.90, so the window is laid out as 1111 by 655 and drawn at 90 percent.
  const narrow = ()=>windowAt('in-narrow',page(overviewBody(849)));
  // 1920 wide: factor 1.00. The page column stops at 1240, so no line grows without end.
  const wide = ()=>windowAt('in-wide',page(d('main',bar1()+d('in-page',
    story(1174,180)+figures()+
    d('in-three in-top',activity()+rankCard())+
    d('in-three in-mid',streakTile()+appsTile()+typesTile())+
    wordsTile()))));
  R4.insights=[{
    n:'A story on top, the ranking as a card',
    c:'See how meeting time changed and open the ranking to see who you met. Blue stands for meetings and people and green stands for dictation. The page follows the window width like the rest of the app.',
    l:'In a window 1000 wide all text and charts are a tenth smaller. In smaller windows some cards sit below the summary and need scrolling.',
    r:[['Typefully',rf('6f83ae24-59f9-4014-af2e-bfcf7697d9af')],['StackAI analytics',mb('0e6d8ddc-04bf-4e41-9398-37299d7feb26')]],
    s:[['The page: story, your four figures, then your cards with the ranking among them',overview],['The ranking opened: people, folders or templates with their details',detail],['Further down: the other cards stay and can be dragged as today',more],
      ['Window 1000 wide: text and charts at 90 percent, the four figures still fit in one line',narrow],
      ['Window 1920 wide: text at full size, three cards in a row and nothing to scroll',wide]]
  }];
}

{
const meetings = [M[1], M[3], M[4], M[6]];
const sources = [
  [M[1].t, '10.12.2026', '00:31', 'Avery Quinn', 'We keep the old path until the migration finishes.'],
  [M[4].t, M[4].d, '12:07', 'Sam', 'Two partners would lose their weekly file.'],
  [M[6].t, M[6].d, '18:40', 'Avery Quinn', 'The new export path waits for spring.']
];
const jordan = 'It has to stay until the migration is through, otherwise two partners lose their weekly file.';
const risk = 'Two partners lose their weekly file if we switch early.';
const pending = s('ch-pending', I('doc', 13) + 'Pending review');
const history = active => [
  ['Today', [...(active ? [['Export path', '13:34']] : []), ['Tasks for Jordan', '9:20']]],
  ['Yesterday', [['Budget for tools', '16:10'], ['Header options', '11:02']]],
  ['Monday 07.12.2026', [['Hiring round two', '17:30']]]
];
const decision = 'Keep the old path until migration finishes.';
const details = cite => '<ul class="ch-details">' +
  '<li>Two partners risk losing their weekly file.' + cite(2) + '</li>' +
  '<li>The new path waits for spring.' + cite(3) + '</li></ul>';
const next = '<ul class="ch-details"><li>Sam will draft the release note.</li><li>Avery will check the partner list.</li></ul>';
R4.chat = [];
{
  const ic = n => I(n, 14);
  
  const chatPage = body => app('Chat', 'Chat', [['New chat', '⌘N'], ['Actions', '⌘K']], body);
  const b = (t, i, c = '') => s('ca-btn ' + c, (i ? ic(i) : '') + (t ? s('', t) : ''));
  const ib = i => s('ca-btn ca-ib', ic(i));
  const group = l => s('ca-group', each(l, x => s('', ic(x[1]) + x[0])));
  const badge = t => s('ca-badge', s('', t) + ic('x'));
  const mark = (n, on) => s('ca-mark num' + (on ? ' on' : ''), n);
  const file = () => s('ca-file', `<svg width="28" height="32" viewBox="0 0 28 32" aria-hidden="true"><path d="M5 1.500h12L26 10.500V27a3.500 3.500 0 0 1-3.500 3.500H5A3.500 3.500 0 0 1 1.500 27V5A3.500 3.500 0 0 1 5 1.500z"/><path d="M17 1.500V7a3.500 3.500 0 0 0 3.500 3.500H26"/><path d="M8 20v3M11 17.500v8M14 19.500v4M17 16.500v10M20 20v3"/></svg>`);
  const att = (title, sub, end = '', c = '') => d('ca-att ' + c, file() + d('two g', s('ca-name', title) + s('ca-sub num', sub)) + end);

  // Composer: a tall box with the scope and the text on top, a lower bar joined to it.
  const composer = (chips, count, text, o = {}) => d('ca-comp', d('ca-top', d('ca-scope', each(chips, badge) + ib('plus') + s('ca-sub num', count)) +
    d('ca-write', s('ca-ph g', text) + (o.busy ? b('Stop', 'stop', 'pri ca-stop') : s('ca-btn pri ca-ib', ic('up'))))) +
    d('ca-bar', s('ca-tool', ic('spark') + 'Apple Intelligence' + ic('down')) + G + s('ca-tool', ic('clip') + 'Attach') + s('ca-tool', ic('caSlash') + 'Shortcuts')));

  const past = on => d('ca-past', d('ca-search', ic('search') + s('', 'Search chats')) + b('New chat', 'plus', 'ca-wide') +
    each(history(on !== 'new'), g =>
      d('ca-day', g[0]) + each(g[1], x => d('ca-chat' + (x[0] === on ? ' on' : ''), s('g cut', x[0]) + s('ca-sub num', x[1])))));

  const you = (text, time) => d('ca-msg ca-me', d('ca-col', d('ca-who', s('ca-name', 'You') + s('ca-sub num', time)) + d('ca-bubble', text)));
  const bot = (time, inner) => d('ca-msg', s('ca-avatar', ic('spark')) + d('ca-col g', d('ca-who', s('ca-name', 'Transcriber') + s('ca-sub num', time)) + inner));
  const divider = d('ca-divider', '<i></i><span>Today</span><i></i>');
  const Q = 'What did we decide about the export path?';
  const talk = (msgs, comp) => d('ca-talk', d('ca-thread', divider + msgs) + comp);
  const pane3 = (head, body) => d('ca-src', d('ca-tabs', head) + body);
  const scope6 = ['Client projects', 'Last 30 days'];

  const state1 = () => {
    return chatPage(past('new') + d('ca-new', d('ca-mid', d('ca-h', 'What do you want to know?') +
      composer(scope6, '6 meetings', 'Ask about these meetings…') +
      d('ca-sugs', each(['What did we decide about export?', 'What is still open with Jordan?', 'Which decisions have no owner?', 'Write an update for the client'], x => s('ca-btn ca-sug', s('g', x) + ic('right')))) +
      d('ca-label', 'In this scope') +
      d('ca-list', each(meetings, m => att(m.t, m.d + ' ' + m.h + ' · ' + m.l.replace('m', ' min')))) +
      d('ca-rest', '2 more from November' + G + b('Show all', 'down')))));
  };


  const rail = ready => pane3(s('on', 'Sources <em class="num">3</em>') + s('', 'Settings'),
    each(sources, ([title, date, offset], i) => att(title, date + s('ch-offset', ic('play') + offset),
      ready ? mark(i+1, !i) : s('ca-ok', ic('check')), 'ca-framed' + (ready && !i ? ' ch-selected' : ''))) +
    (ready ? d('ch-excerpt',
      d('ca-who', mark(1, true) + s('ca-name', 'Zorvane quarterly planning')) +
      d('ca-sub num', '10.12.2026 9:53 · 25 min') +
      d('ca-quote', d('ca-who', av('AQ', 20) + s('ca-name', sources[0][3]) + G + s('ca-sub num', '00:31')) +
        d('ca-said', sources[0][4])) + d('ca-oacts', b('Play', 'play') + b('Open', 'open'))) :
      d('ca-note', 'Source numbers appear when the answer is ready.')));

  const state2 = () => {
    const step = (state, title, sub) => d('ca-step ' + state, s('ca-dot', state === 'did' ? ic('check') : '<i></i>') + d('two g', s('ca-name', title) + (sub ? s('ca-sub', sub) : '')));
    return chatPage(past('Export path') + talk(you(Q, '13:34') + bot('13:35',
      d('ca-steps', step('did', 'Searched 6 meetings', 'Client projects, last 30 days') + step('did', 'Read 3 meetings', '3 of the 6 talk about export') + step('run', 'Writing the answer', '')) +
      d('ca-bubble', decision + '<ul class="ch-details"><li>Two partners risk losing<i class="ca-caret"></i></li></ul>')),
      composer(scope6, '6 meetings', 'Ask a follow-up…', { busy: 1 })) +
      rail(false));
  };

  const state3 = () => chatPage(past('Export path') + talk(you(Q, '13:34') + bot('13:35',
    d('ca-bubble', decision + mark(1, true) + details(n => mark(n)) + d('ca-next', 'Next steps') + next) +
    d('ca-acts', group([['Copy', 'copy'], ['Into a note', 'doc'], ['Try again', 'retry']])) +
    d('ca-follow', b('Which partners are they?') + b('When does the old path end?'))),
    composer(scope6, '6 meetings', 'Ask a follow-up…')) +
    rail(true));

  const state4 = () => app('Meetings', 'Notes', pageActs, d('main', mhead() + d('body',
    d('ca-notes', tabs('Notes') + s('h2', 'Summary') + d('ca-read', 'The beta ships on Friday and feedback is collected for two weeks.') +
      s('h2', 'Decisions') + '<ul class="ca-ul ca-dec"><li>Ship to the design partners first.</li><li>Keep the old export path until the migration finishes.</li></ul>' +
      d('ca-suggest', d('ca-shead', s('ca-blue', ic('spark') + 'From chat') + G + pending) +
        d('ca-read', '<strong>Risk</strong> · ' + risk + s('ca-mark ca-time num', '06:52')) +
        d('ca-oacts', b('Keep', 'check', 'pri') + b('Discard', 'x')))) +
    d('ca-dock', d('ca-dhead', s('h2 g', 'Ask') + b('Open in Chat', 'open') + ib('x')) +
      d('ca-thread', you('Which risk did we name?', '13:34') + bot('13:35',
        d('ca-bubble', risk + s('ca-mark ca-time num on', '06:52')) +
        d('ca-quote ca-said4', d('ca-who', av('JV', 20) + s('ca-name', 'Jordan Vale') + s('ca-sub num', 'at 06:52') + G + ib('play')) + d('ca-said', jordan)) +
        d('ca-acts', pending + G + group([['Copy', 'copy'], ['Try again', 'retry']])))) +
      d('ca-follow ca-dfollow', b('Write a follow-up') + b('Open questions')) +
      composer(['This meeting'], '1 meeting', 'Ask about this meeting…')))));

  R4.chat.push({
    n: 'Untitled UI parts', rec: 1,
    c: 'Each message shows who sent it and when. Meetings stay in place as checkmarks turn into source numbers. The note and chat both show when a suggestion needs review.',
    l: 'You need to open each quote separately. The meeting cards take more space and leave out folder names.',
    r: [['Untitled UI messaging', 'https://www.untitledui.com/react/components/messaging'], ['ChatGPT', mb('88d5e839-cf2b-447b-887c-a4beeead8040')]],
    s: [['New chat: the scope, four suggestions and the meetings it reads', state1], ['While it answers: the steps, the text as it comes and Stop', state2], ['Finished: numbered sources with the first one opened', state3], ['Beside a meeting: the docked chat and its suggestion in the note', state4]]
  });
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
    each(history(on), x => grp(...x)));
};

// One rounded input group: scope chips, text, attach, model menu, send.
const box = (l, n, text, o = {}) => d('cb-box' + (o.narrow ? ' cb-narrow' : ''),
  d('cb-bt', chips(l) + gh('', 'plus', 'cb-sm') + s('cb-t', n)) +
  d('cb-in' + (o.typed ? ' cb-typed' : ''), text) +
  d('cb-bb', gh('', 'clip') + gh('Apple Intelligence' + ic('down'), '') + G + (o.stop ? main('Stop', 'stop', 'cb-stop') : main('', 'up', 'cb-send'))));
const scope = ['Client projects', 'Last 30 days'];
const q = t => d('cb-q', t);
const trace = (t, open) => d('cb-trace', ic('spark') + s('', t) + ic(open ? 'down' : 'right'));
const page = (on, inner) => app('Chat', 'Chat', acts, d('cb-root', past(on) + d('cb-talk', inner)));

const scoped = [...meetings.map(m => [m.t, m.d + ' ' + m.h]), ['Vantor kickoff', '24.11.2026'], ['Halvik pricing call', '17.11.2026']];

const s1 = () => page('', d('cb-col cb-start',
  d('cb-h', 'What do you want to know?') +
  box(scope, '6 meetings', 'Ask about these meetings…') +
  sugg(['What is still open with Jordan?', 'What changed since the last sync?']) +
  sugg(['Write an update for the client', 'Which decisions have no owner?']) +
  d('cb-lab', 'In this scope') +
  d('cb-grid', each(scoped, m => d('cb-item', s('cb-tile', ic('wave')) + d('cb-g two', s('cb-n', m[0]) + s('cb-t num', m[1])))))));

const step = (state, t, sub) => d('cb-step ' + state, s('cb-dot', state === 'ok' ? ic('check') : '<b></b>') + s('', t) + (sub ? s('cb-t cut cb-g', sub) : ''));
const s2 = () => page('Export path', d('cb-col',
  q('What did we decide about the export path?') +
  trace('Working, 3 seconds', 1) +
  d('cb-steps', step('ok', 'Searched 6 meetings') + step('ok', 'Read 3 of them', 'Zorvane, Brennix Labs, Fen-Karu') + step('run', 'Writing the answer')) +
  d('cb-ans', decision + citation(false) + '<ul class="ch-details"><li>Two partners risk losing<i class="cb-caret"></i></li></ul>') +
  G + box(scope, '6 meetings', 'Ask a follow-up…', { stop: 1 })));

const citation = focused => s('cb-anchor',
  '<button type="button" class="cb-mark on ch-trigger' + (focused ? ' ch-focus' : '') + '" aria-expanded="true" aria-label="Source 1">1</button>' +
  d('cb-hover',
    d('cb-hh', s('cb-tile', ic('wave')) + d('cb-g two', s('cb-n', sources[0][0]) + s('cb-t num', sources[0][1] + s('ch-offset', ic('play') + sources[0][2])))) +
    d('cb-quote', sources[0][4]) +
    d('cb-who', av('AQ', 18) + s('', sources[0][3]) + G + gh('Play', 'play', 'cb-sm') + gh('Open', 'open', 'cb-sm'))));
const s3 = () => page('Export path', d('cb-col',
  q('What did we decide about the export path?') +
  trace('Read 3 of 6 meetings, 4 seconds') +
  d('cb-ans ch-answer', decision + citation(true) + details(n => mark(n)) + d('cb-gap', 'Next steps') + next) +
  d('cb-acts', gh('', 'copy') + gh('', 'doc') + gh('', 'retry') + G + gh('3 sources' + ic('down'), 'quote')) +
  d('cb-srcs ch-links', each(sources, ([title,date,offset], i) => d('cb-src' + (i ? '' : ' on'), mark(i+1) + s('cb-n', title) + G + s('cb-t num', date + s('ch-offset', ic('play') + offset))))) +
  G + sugg(['Which partners are they?', 'When does the old path end?']) + box(scope, '6 meetings', 'Ask a follow-up…')));

const s4 = () => app('Meetings', 'Notes', pageActs, d('main', mhead() + d('body', d('cb-root',
  d('cb-note', tabs('Notes') +
    d('cb-nh', 'Summary') + d('cb-np', 'The team ships the beta on Friday and collects feedback for two weeks.') +
    d('cb-nh', 'Decisions') + '<ul><li>Ship to the design partners first.</li><li>Keep the old export path until the migration finishes.</li></ul>' +
    d('cb-wait', d('cb-wh', tag('From chat', 'bl') + pending + G + gh('Discard', 'x') + main('Keep', 'check')) +
      d('cb-wt', '<strong>Risk</strong> · ' + risk + mark(1)))) +
  d('cb-dock', d('cb-dh', s('cb-dt', 'Ask') + G + gh('Open in Chat', 'open') + gh('', 'x')) +
    q('Which risk did we name?') +
    trace('Read this meeting, 2 seconds') +
    d('cb-ans', risk + mark(1)) +
    d('cb-acts', gh('', 'copy') + pending + gh('', 'retry')) +
    d('cb-srcs', d('cb-said', d('cb-src', mark(1) + s('cb-n', 'Jordan Vale') + s('cb-t num', 'at 06:52') + G + gh('', 'play', 'cb-sm') + gh('', 'open', 'cb-sm')) +
      d('cb-quote', jordan))) +
    G + sugg(['Write a follow-up', 'Open questions']) + box(['This meeting'], '1 meeting', 'Ask about this meeting…', { narrow: 1 }))))));

R4.chat.push({ n: 'shadcn/ui parts', rec: 0,
  c: 'The answer reads like plain text. You can check the first quote while the reply is still coming in. The quote opens beside the answer so you can still see every source date.',
  l: 'Opening the source pane and its settings takes an extra click. Copy, save to a note and retry have icons without labels.',
  r: [['shadcn/ui Message', 'https://ui.shadcn.com/docs/components/message'], ['shadcn/ui AI Elements', 'https://ui.shadcn.com/docs/ai-elements'], ['Dropbox Dash', mb('fc54be30-29ff-430c-9554-7858c47373e8')]],
  s: [
    ['New chat: the scope, four suggestions and the 6 meetings it reads', s1],
    ['While it answers: the steps, the text as it comes, Stop', s2],
    ['The answer: a source mark opens its quote on the spot', s3],
    ['Beside a meeting: the chat at the right, its line waits in the note', s4]
  ] });
}
}

{
  const ids = {
    'Halvik launch standup': 412, 'Zorvane quarterly planning': 411,
    'Quillet design review': 410, 'Vantor budget review': 409,
    'Brennix Labs onboarding': 408, 'Telodo roadmap sync': 407,
    'Fen-Karu launch retro': 406, 'Silparth hiring loop': 405,
    'Quillet weekly sync': 404
  }
  const recordings = CAL.filter(m => m.rec && m.day > 0)
    .sort((a,b) => b.day - a.day || b.at - a.at)
    .map(({t,day,at,len}) => ({
      title:t, id:ids[t], length:len + 'm', date:String(day).padStart(2,'0') + '.12.2026',
      time:Math.floor(at) + ':' + String(Math.round(at * 60) % 60).padStart(2,'0')
    }))
  const selected = recordings.find(m => m.id === 411)
  const files = d('phead', field('Find a meeting…')) + d('tm-list',
    d('sec tm-month', s('g','December 2026') + recordings.length + ' recordings') +
    each(recordings, m => d('row two2 tm-file' + (m === selected ? ' on' : ''),
      s('tm-handle', I('doc',14) + I('drag',14)) + d('two g', s('',m.title) + s('t4',m.date + ' · ' + m.time)) +
      s('mono t4','#' + m.id))) +
    d('t4 tm-hint', I('drag',14) + 'Drag into the shell to insert an ID or text.'))
  const prompt = tail => d('tm-prompt', s('tm-dollar','$') + 'transcriber-cli meetings ' + tail)
  const line = (values, head = false) => d('tm-line' + (head ? ' tm-columns' : ''), each(values, v => s('',v)))
  const shell = prompt('list --limit 3') +
    line(['ID','DATE','TIME','LENGTH','TITLE'], true) +
    each(recordings.slice(0,3), m => line([m.id,m.date,m.time,m.length,m.title])) +
    prompt('show ' + s('tm-token', '#' + selected.id + ' ' + selected.title) + '<i class="tm-caret"></i>')
  R4.terminal = [{
    n:'Split with meeting files',
    r:[['Bolt', mb('38707e43-1f98-49b6-9d21-7c607db610d3')]],
    c:'Drag a meeting into a command to insert its number or text. Search, the Shell and Agent switch and the new tab button now sit on one line. The selected meeting shows the same number in both places.',
    l:'The meeting list takes up a third of the terminal width.',
    s:[['Zorvane is ready to open in the shell.', () =>
      app('Terminal', 'Terminal', [['New tab','⌘T'],['Actions','⌘K']],
        pane(310, files, 'tm-files') + d('main deep',
          d('phead', tabs('Shell', ['Shell', 'Agent']) + G + s('btn ico', I('plus',14))) + pane(0, shell, 'mono deep pad tm-shell')))]]
  }]
}

{
  // The settings navigation and the page bar are written the same way in shortcuts.js.
  const nav = on => pane(180, field('Search settings…') + d('', each(SL, x => d('row' + (x === on ? ' on' : ' t2'), x))), 'se-nav')
  const preference = (label, help, value, enabled = true) => {
    const toggle = typeof value === 'boolean'
    const control = toggle ? sw(value)
      : `<span class="btn se-menu" aria-label="${label}, ${value}" aria-disabled="${!enabled}">${s('g', value)}${I('down', 14)}</span>`
    return d('se-pref' + (toggle ? '' : ' se-child'),
      d('two g', s(toggle && enabled ? 'b' : 't2', label) + s('t3', help)) + control)
  }
  const group = (title, items) => d('se-group', d('h2', title) + d('card', d('se-rows', items.join(''))))
  const keep = true, notices = true, summary = true
  R4.settings = [{
    n: 'Grouped cards', rec: 1,
    r: [['Devin settings', mb('8a2d7f17-56a6-4804-bbf7-6642100f95af')], ['Linear settings', rf('068eb844-e9aa-4d77-8caa-fd08bec6d252')]],
    c: 'Switches and menus now end on one line, close to their text. A setting that depends on a switch sits further in under it. Settings are still grouped by when they apply.',
    l: 'The groups take a little more space than one continuous list.',
    s: [['Meeting audio stays on this Mac for 90 days.', () =>
      app('Settings', 'Settings', [['Actions', '⌘K']], nav('Meetings') +
        d('main', d('phead', s('h1', 'Meetings')) +
          pane(0,
            group('Recording', [
              preference('Stop recording automatically', 'Stop when the call ends.', true),
              preference('Keep meeting audio', 'Save audio on this Mac for playback on the meeting page.', keep),
              preference('Delete audio after', 'You keep the notes and transcript.', '90 days', keep)
            ]) +
            group('Before a meeting', [
              preference('Show a full-screen notice', 'Get a reminder before a meeting on your calendar.', notices),
              preference('Reminder time', 'Count back from the start time on your calendar.', '1 minute', notices)
            ]) +
            group('After a meeting', [
              preference('Write a summary automatically', 'Use the folder’s template when the recording ends.', summary),
              preference('Default template', 'Use this template for meetings without a folder.', 'General meeting', summary)
            ]), 'pad se-form')))]]
  }]
}

{
  const jobs = [
    ['Meetings', 'Transcribe recorded meetings', 'Apple Speech'],
    ['Dictation', 'Type as you speak', 'Parakeet'],
    ['Summaries', 'Write notes after each meeting', 'Apple Intelligence'],
    ['Live captions', 'Show words as people speak', 'Apple Speech']
  ]
  const metric = (model, index) => {
    const score = model[index]
    const label = model[0] + ' ' + (index === 2 ? 'speed' : 'accuracy') + ' ' + score + ' out of 100'
    return `<span class="mo-score" tabindex="0" aria-label="${label}" title="${label}">` +
      s('mo-track', each([0,20,40,60,80], start =>
        `<i><b style="width:${Math.max(0, Math.min(100,(score-start)*5))}%"></b></i>`)) +
      s('mo-number',score) + '</span>'
  }
  const rating = (model, i, word) =>
    d('mo-rating', s('t2', i ? 'Accuracy' : 'Speed') + metric(model,i+2) + s('t3 mo-word', word))
  const scale = () => d('r mo-scale', s('h3 g','Model scores') + s('t4','Out of 100'))
  const models = () => d('mo-grid mo-head', s('','Model') + s('','Speed') + s('','Accuracy') + s('','For meetings')) +
    each(MD, (m,i) => d('mo-grid row two2' + (i === 1 ? ' on' : ''),
      d('two', s('b',m[0]) + s('t4', [m[1] + ' · Built in', m[1] + ' · On this Mac', m[1] + ' · ' + m[4], m[1]][i])) +
      metric(m,2) + metric(m,3) +
      (m[5] ? s('mo-current','In use') : btn(m[6] ? 'Use' : i === 3 ? 'Connect' : 'Download')))) +
    d('r mo-more',btn('Compare two on my recording','wave') + G + s('btn quiet','10 more models' + I('right',14)))
  const jobList = () =>
    each(jobs, ([name,help,assigned],i) =>
      d('card',d('r mo-title',d('two g',s('h2',name) + s('t4',help)) +
        s('mo-assigned',assigned) + I(i ? 'right' : 'down',14)) + (i ? '' : d('mo-table',models()))))
  const effect = 'Switching to Parakeet changes Meetings only. Dictation already uses Parakeet.'
  const nav = () => pane(180, field('Search settings…') + d('', each(SL, x => d('row' + (x === 'Models' ? ' on' : ' t2'), x))), 'mo-nav')
  const inspector = () => d('detail',
    d('two',s('h1','Parakeet') + s('t3','NVIDIA')) +
    d('read', 'Transcribes English as you speak on this Mac. Choose version 3 for other languages.') +
    d('mo-facts', each([['Status','Downloaded'],['Size',MD[1][4]],['Used for','Dictation'],
      ['Variant',s('btn','Unified' + I('down',14))]], ([name,value]) => d('mo-fact',s('t3',name) + s('mo-value',value)))) +
    d('dsec', scale() + rating(MD[1],0,'Very fast') + rating(MD[1],1,'High')) +
    d('mo-foot', d('mo-effect t2',effect) + d('dfoot',btn('Use for meetings','check','pri') + btn('Delete'))))
  const excerpt = (word,phrase) =>
    d('read mo-sample',
      d('', 'Then we show the <mark>' + word + '</mark> team how<br>the new header works.') +
      d('', 'The second layout has one line less<br>and the date <mark>' + phrase + '</mark> the left.') +
      d('', 'Sam sends the pictures on Monday.'))
  const comparison = (model,i) => d('card mo-result',
    d('r mo-name',s('h2',model[0]) + I('down',14) + G + (i ? '' : s('mo-current','In use for Meetings'))) +
    d('t4',model[1]) +
    (i ? excerpt('Brennix','sits at') : excerpt('brannix','is on')) +
    d('mo-scores', scale() + rating(model,0,'Faster →') + rating(model,1,'Higher →')) +
    d('r mo-evidence', I('clock',14) + s('g',(i ? '2 seconds' : '4 seconds') + ' for this minute') + s('',i ? 'All names right' : '1 name wrong')) +
    d('r mo-choose', i ? btn('Use Parakeet for meetings','check','pri') : btn('Keep Apple Speech','check')))
  const compare = () => d('main',
    d('phead', d('r mo-crumb', I('left',14) + s('t2','Models') + I('right',14) + s('h2','Compare for meetings')) + G + s('t3','Both ran on this Mac')) +
    d('mo-compare',
      d('card r mo-player', btn('','pause','ico') +
        d('two', s('b','Quillet design review') + s('t4','09.12.2026 · One minute from 04:00')) +
        d('mo-wave',wave(104,3,49)) + btn('Other minute')) +
      d('mo-pair',each(MD.slice(0,2),comparison)) + d('mo-effect t2',effect)))
  R4.models = [{
    n:'Jobs, with bars and a compare', from:['A','B','C'],
    r:[['Writer models',mb('ed39ab0b-98e1-4475-9d7e-2212af41b53c')],['Raycast models',rf('77c117fd-3d56-450a-986d-fca5502971d2')],['Chatbase compare',mb('b47a6118-b106-42ee-9e7e-7d52dfa28658')]],
    c:'See which model handles each of four jobs and compare speed and accuracy. Play the same minute through two models to spot different words side by side. You can see which job will change before you switch.',
    l:'Seeing the full list takes a click on All models. A comparison takes time and needs both models on this Mac.',
    s:[
      ['The job Meetings is open, Parakeet is chosen', () =>
        app('Settings','Settings',[['All models',''],['Actions','⌘K']],
          nav() + d('main', d('phead',s('h1','Models')) + d('mo-jobs',jobList())) + inspector())],
      ['Compare: the same minute, written by both, differences marked', () =>
        app('Settings','Settings',[['Back to models','esc'],['Actions','⌘K']],compare())]
    ]
  }]
}

{
  // The settings navigation and the page bar are written the same way in settings.js.
  const nav = on => pane(180, field('Search settings…') + d('', each(SL, x => d('row' + (x === on ? ' on' : ' t2'), x))), 'sh-nav')
  const tool = (label, icon) => `<span class="btn quiet ico" aria-label="${label}" title="${label}">${I(icon, 14)}</span>`
  // Keys fill three columns from the right, so ⌘ stands under ⌘.
  const binding = (keys, title) => keys
    ? s('sh-keys', '<i></i>'.repeat(3 - [...keys].length) + each([...keys], k => key(k))) + tool('Edit ' + title, 'pen') + tool('Clear ' + title, 'x')
    : s('sh-keys sh-none', s('btn', I('plus', 14) + 'Add shortcut')) + '<i class="sh-slot"></i><i class="sh-slot"></i>'
  const capture = s('sh-edit',
    d('field', '<i class="sh-caret"></i>' + s('g', 'Press new keys…')) + s('btn', 'Cancel' + key('Esc')))
  const section = (name, rows) => d('sh-group', d('h2', name) + d('rule sh-rows', each(rows, ([title, description, keys, editing]) =>
    d('row two2 sh-item' + (editing ? ' on' : ''),
      d('two g', s('b', title) + s('t3', description)) +
      (editing ? capture : binding(keys, title))))))
  R4.shortcuts = [{
    n: 'Edit in the row',
    r: [['Replit shortcuts', mb('fb9e9a6f-de58-46e3-8990-bb093e1872cf')]],
    c: 'The page now has a title, and its keys stand in straight columns. You change a shortcut beside its action. The row that waits for new keys stays as high as the others.',
    l: 'The line of help under each action makes the list longer than a plain list.',
    s: [['Resume recording is waiting for new keys.', () =>
      app('Settings', 'Settings', [['Reset all', ''], ['Actions', '⌘K']], nav('Shortcuts') +
        d('main', d('phead', d('sh-bar', s('h1', 'Shortcuts') + field('Search by action or key…') + s('r sh-filters', chip('All', 1) + chip('Changed') + chip('Free')))) +
          pane(0,
            section('Meetings', [
              ['Start or stop a meeting', 'Start or stop recording from any app.', '⇧⌘R'],
              ['Resume recording', 'Continue the same recording after a pause.', '⌥⌘R', true],
              ['Mark a moment', 'Bookmark this point in the transcript.', '⇧⌘M'],
              ['Join and transcribe', 'Open the call and start recording.', '⌘T'],
              ['Pause recording', 'Skip transcription until you resume.', '']
            ]) +
            section('Notes', [
              ['Copy notes', 'Copy the meeting notes to the clipboard.', '⇧⌘C'],
              ['Ask this meeting', 'Ask a question about the open meeting.', '⌘J']
            ]), 'pad sh-list')))]]
  }]
}

{
const steps = [
  ['Speech model', 'Apple Speech is ready. Other models are optional.'],
  ['Microphone', 'Record your side of the meeting', 'Microphone access allowed'],
  ['Try your voice', 'See your words as you speak', 'Voice test passed'],
  ['Sound of the call', 'Record the other speakers', 'Call audio enabled'],
  ['Dictation key', 'Hold right Option to dictate'],
  ['Write in other apps', 'Insert text at the cursor', 'Dictation inserts text at the cursor'],
  ['Your calendar', 'Add meeting titles and participants', 'Meeting titles and participants synced']
];
const permission = () => d('ob-permission',
  d('h2', I('mic', 16) + 'Record your voice') +
  d('read', 'Transcriber uses the microphone to write down your side of the meeting. Your audio stays on this Mac.') +
  d('r', btn('Allow microphone', '', 'pri') + btn('Skip microphone')) +
  d('t2', 'When macOS asks for microphone access, choose Allow.'));
const test = () => d('ob-test',
  d('r', d('g', s('t2', 'Try saying') + d('h2', '“Avery sends the notes to Jordan on Friday.”')) +
    btn('MacBook microphone ' + I('down', 12), 'mic')) +
  d('ob-live num', I('mic', 16) + 'Recording' + s('', '0:04') + wave(80, 3, 80)) +
  d('ob-words', 'Avery sends the notes to Jordan on ' + s('t3', 'Fri…')) +
  d('ob-checks', s('', I('check', 13) + 'Loud enough') + s('t2', 'Checking for a match…')) +
  d('ob-actions', s('g t2', 'Pause after speaking. Wait for a match to continue.') +
    btn('Skip') + btn('Again') + '<button class="btn" disabled aria-disabled="true">That works</button>'));
const setup = (count, content) => {
  const ready = count === steps.length;
  const header = d('abar', d('logo', '<i></i>Transcriber', 'padding:0') + G +
    (ready ? btn('Close', 'x') : btn('Finish setup later')));
  const list = each(steps, ([name, hint, result], i) => {
    const done = i < count, current = i === count;
    const mark = s('ob-mark', done ? I('check', 14) : i + 1);
    const label = mark + s('g', name) + (current ? '' : s('ob-detail', done && result || hint));
    const row = done ? '<button class="ob-row ob-done" aria-expanded="false">' + label + I('right', 14) + '</button>'
      : d('ob-row' + (current ? ' ob-current' : ''), label);
    return d('ob-step', row + (current ? d('card ob-card', content()) : ''));
  });
  return d('m', d('main', header + d('body', d('ob-setup',
    d('ob-title', ready ? 'You’re ready' : 'Set up in three minutes') +
    d('ob-progress', s('b num', count + ' of 7 done') + s('t2', ready ? 'Select a step to change it.' : 'Everything stays on this Mac.')) +
    d('r', bar(count / steps.length * 100, 'gr')) + list +
    (ready ? d('ob-actions', btn('Start meeting', 'mic', 'pri') + btn('Open Transcriber', 'right')) : '')))));
};
R4.onboarding = [{
  n: 'Checklist with the asking and the trying inside', from: ['A', 'B', 'C'],
  c: 'All seven steps stay on one page. You can skip microphone access or finish setup later. The voice test shows when it is listening and when you can continue.',
  l: 'The large illustrations are gone. The voice test adds about a minute if you take it.',
  r: [['Mercury setup', rf('9ab24108-49a5-477d-aaa0-8b3b3b6cc420')], ['Tana', mb('55dad85f-97df-4a49-9a76-cbc1ceddf713')], ['ElevenLabs voice', mb('58c024f9-65d7-4eae-9a45-f137162c4877')]],
  s: [
    ['A permission: one card, one reason, one button', () => setup(1, permission)],
    ['The voice test: your words appear while you speak', () => setup(2, test)],
    ['All done: every step can be opened again', () => setup(7)]
  ]
}];
}

{
  const indicator = s('fl-live','')
  const timer = s('fl-time num','21:09')
  const transport = d('fl-transport',btn('Pause','pause') + btn('Stop','','stop'))
  // The smaller view shows the most recent part of the same signal.
  const signal = wave(77,3,77)
  const compact = d('float fl-mini',
    d('fl-status', indicator + timer) + signal.replace('class="wv"','class="wv fl-recent"') + transport)
  const expanded = d('float fl-card',
    d('fl-heading', indicator + d('g',d('b',M[0].t) +
      d('fl-detail','Recording · ' + timer)) + btn('Open','right')) +
    signal +
    d('fl-actions',s('fl-tool',I('pin') + 'Mark') + s('fl-tool',I('pen') + 'Note') + G + transport))
  R4.floating = [{
    n:'One line', rec:1,
    c:'The timer, sound, Pause and Stop fit on one line under the notch or wherever you drag it. Hover to see the meeting and take notes. Pause and Stop stay aligned in both views.',
    l:'The meeting title, Mark and Note stay hidden until you hover.',
    r:[['Slack clip',mb('decae83f-4dd8-4bb2-b8fe-381d1a8a2576')]],
    s:[['Hovering reveals the meeting and more controls.', () => desk(
      d('fl-snapshot num','Snapshot at 11:24:09 &nbsp;·&nbsp; Started at 11:03') +
      compact + d('fl-caption','With the pointer over the recorder') + expanded)]]
  }]
}

// The refined drawings of all pages. They carry the class v4, so their styles reach no earlier round.
for (const id in R4) for (const x of R4[id]) for (const q of x.s) { const f = q[1]; q[1] = () => cnt(cnt(cnt(f(), 'Meetings', 8, 37), 'Client projects', 4, 14), 'Dictionary', 6, 7).replace('class="m"', 'class="m v4"').replace(/<button(?: type="button")?/g, '<i').replace(/<\/button>/g, '</i>'); }
// A refined proposal rests on the same references as before.
for (const id in R4) R4[id].forEach((x, i) => { if (id === 'search') x.own = 'The search panel your app has today'; else if (!x.r || !x.r.length) x.r = (NEW[id] || R2[id] || { p: [PAGES.find(p => p.id === id).p['ABC'.indexOf(R1PICK[id])]] }).p[i].r; });
// What the owner wrote on round 5. A page without an entry is settled.
const NOTE4 = {
  meetings: 'The timeline in the first picture needs to be resizable vertically, so you can condense it to 1 card or 2 cards like you see now at the top.',
  people: 'We need the ability to add personal details to people, like job title, location, age, gender, etc.',
  insights: 'Make sure all of this is also affected by our fluid responsive.',
  today: 'No answer in round 5. In round 4 you approved it and asked for a more consistent and balanced design, which is what you see here.'
};
