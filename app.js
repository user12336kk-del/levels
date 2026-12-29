'use strict';
/* Levels — personal life tracker. All data stays in localStorage on this device. */

// ---------- config ----------

const PRAYERS = ['الفجر', 'الظهر', 'العصر', 'المغرب', 'العشاء'];
const AR_DAYS = ['الأحد', 'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت'];
const AR_DAYS_SHORT = ['أحد', 'اثنين', 'ثلاثاء', 'أربعاء', 'خميس', 'جمعة', 'سبت'];
const AR_MONTHS = ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'];

const GYM_DAY = { 6: 'push', 1: 'pull', 3: 'legs' }; // Saturday, Monday, Wednesday
const DAY_NAME = { push: 'دفع', pull: 'سحب', legs: 'أرجل وكور' };

const PLAN = {
    push: [
        { id: 'bench', name: 'بنش برس بالبار', en: 'Bench Press', sets: 3, lo: 8, hi: 12, step: 2.5 },
        { id: 'ohp', name: 'ضغط كتف بالدمبل جالس', en: 'Seated Dumbbell Shoulder Press', sets: 3, lo: 8, hi: 12, step: 2.5 },
        { id: 'incline', name: 'ضغط مائل بالدمبل', en: 'Incline Dumbbell Press', sets: 3, lo: 8, hi: 12, step: 2.5 },
        { id: 'fly', name: 'تفتيح بالكيبل أو الفراشة', en: 'Cable Fly / Pec Deck', sets: 3, lo: 10, hi: 15, step: 2.5 },
        { id: 'pushdown', name: 'تراي بالكيبل', en: 'Cable Pushdown', sets: 3, lo: 10, hi: 15, step: 2.5 },
        { id: 'lateral', name: 'رفرفة جانبي بالدمبل', en: 'Lateral Raise', sets: 3, lo: 12, hi: 15, step: 2.5 },
    ],
    pull: [
        { id: 'pulldown', name: 'سحب عالي أمامي', en: 'Lat Pulldown', sets: 3, lo: 8, hi: 12, step: 2.5 },
        { id: 'cablerow', name: 'سحب كيبل جالس', en: 'Seated Cable Row', sets: 3, lo: 8, hi: 12, step: 2.5 },
        { id: 'dbrow', name: 'سحب دمبل بيد واحدة', en: 'One-arm Dumbbell Row', sets: 3, lo: 8, hi: 12, step: 2.5 },
        { id: 'facepull', name: 'فيس بول بالكيبل', en: 'Face Pull', sets: 3, lo: 12, hi: 15, step: 2.5 },
        { id: 'curl', name: 'بايسبس بالبار أو الدمبل', en: 'Biceps Curl', sets: 3, lo: 10, hi: 12, step: 2.5 },
    ],
    legs: [
        { id: 'legpress', name: 'ليج برس', en: 'Leg Press', sets: 3, lo: 10, hi: 12, step: 5 },
        { id: 'rdl', name: 'ديدلفت روماني بالدمبل', en: 'Romanian Deadlift', sets: 3, lo: 8, hi: 12, step: 5 },
        { id: 'legcurl', name: 'ليج كيرل بالماكينة', en: 'Leg Curl', sets: 3, lo: 10, hi: 12, step: 2.5 },
        { id: 'calf', name: 'سمانة واقف', en: 'Standing Calf Raise', sets: 4, lo: 12, hi: 15, step: 5 },
        { id: 'plank', name: 'بلانك', en: 'Plank', sets: 3, lo: 30, hi: 60, step: 0, unit: 'sec' },
    ],
};

const PTS = {
    prayer: { p: 2, n: 1 },
    azkarS: { p: 3, n: 2 }, azkarM: { p: 3, n: 2 },
    hadith: { p: 2, n: 1 }, wird: { p: 2, n: 1 },
    rawatib: { p: 2, n: 1 },
    notToday: { p: 0, n: 40 },
    workout: { p: 14, n: 7 }, walkGym: { p: 6, n: 3 }, walkRest: { p: 20, n: 10 },
    cal: { p: 8, n: 4 }, pro: { p: 8, n: 4 }, weight: { p: 4, n: 2 },
    en: { p: 10, n: 5 }, de: { p: 10, n: 5 },
    pj: { p: 20, n: 10 },
};

const DEFAULT_PROFILE = { start: '', calT: 2550, proT: 60, enT: 30, deT: 30, pjT: 60, w0: 74, h: 178 };

const STATUS = [
    { min: 0.8, label: 'ماشي تمام', color: '#3ce97d' },
    { min: 0.5, label: 'كويس، بس محتاج دفعة', color: '#f0c052' },
    { min: -1, label: 'متأخر عن الهدف', color: '#ff6b7a' },
];
function statusOf(net, target) {
    const r = net / target;
    for (const s of STATUS) if (r >= s.min) return s;
    return STATUS[STATUS.length - 1];
}
const TEAL = '#3ce97d';

// ---------- storage ----------

function load(key, fallback) {
    try {
        const raw = localStorage.getItem(key);
        return raw ? JSON.parse(raw) : fallback;
    } catch (e) { return fallback; }
}
function save(key, val) {
    try { localStorage.setItem(key, JSON.stringify(val)); } catch (e) { /* storage full or blocked */ }
}

let profile = Object.assign({}, DEFAULT_PROFILE, load('lt-profile.v1', {}));
let gym = load('lt-gym.v1', {});
let sync = Object.assign({ token: '', gistId: '', rawUrl: '', lastSync: '', lastError: '' }, load('lt-sync.v1', {}));

const TODAY = new Date();
function dayId(d) {
    return d.getFullYear() + '-' + String(d.getMonth() + 1).padStart(2, '0') + '-' + String(d.getDate()).padStart(2, '0');
}
function monthKey(d) {
    return 'lt-log-' + d.getFullYear() + '-' + String(d.getMonth() + 1).padStart(2, '0');
}
function addDays(d, n) { const c = new Date(d); c.setDate(c.getDate() + n); return c; }

function getLog(d) {
    return load(monthKey(d), {})[String(d.getDate())];
}
function setDay(d, patch) {
    if (!profile.start) { profile.start = dayId(d); save('lt-profile.v1', profile); }
    const key = monthKey(d);
    const m = load(key, {});
    const k = String(d.getDate());
    m[k] = Object.assign({}, m[k] || {}, patch);
    save(key, m);
}

// ---------- scoring ----------

function workoutFraction(log, day) {
    const defs = PLAN[day] || [];
    if (!log || !log.wk || defs.length === 0) return 0;
    let done = 0;
    for (const def of defs) {
        const e = log.wk.ex[def.id];
        if (e && e.sets.length > 0 && e.sets.every(r => r > 0)) done++;
    }
    return done / defs.length;
}

function scoreDay(log, date) {
    const L = log || {};
    const ended = dayId(date) < dayId(TODAY) && profile.start !== '' && dayId(date) >= profile.start;
    const gymDay = GYM_DAY[date.getDay()];

    let religion = 0, pen = 0;
    for (let i = 0; i < 5; i++) {
        if (L.pr && L.pr[i]) religion += PTS.prayer.p; else if (ended) pen += PTS.prayer.n;
    }
    if (L.as) religion += PTS.azkarS.p; else if (ended) pen += PTS.azkarS.n;
    if (L.am) religion += PTS.azkarM.p; else if (ended) pen += PTS.azkarM.n;
    if (L.ha) religion += PTS.hadith.p; else if (ended) pen += PTS.hadith.n;
    if (L.wi) religion += PTS.wird.p; else if (ended) pen += PTS.wird.n;
    if (L.sr) religion += PTS.rawatib.p; else if (ended) pen += PTS.rawatib.n;

    let sports = 0;
    if (gymDay) {
        const frac = workoutFraction(L, gymDay);
        sports += Math.round(PTS.workout.p * frac);
        if (ended && frac === 0) pen += PTS.workout.n;
        if ((L.walk || 0) >= 30) sports += PTS.walkGym.p; else if (ended) pen += PTS.walkGym.n;
    } else {
        const frac = L.wk ? workoutFraction(L, L.wk.day) : 0;
        if ((L.walk || 0) >= 45) sports += PTS.walkRest.p;
        else if (frac > 0) sports += Math.round(PTS.walkRest.p * frac);
        if (ended && (L.walk || 0) < 45 && frac === 0) pen += PTS.walkRest.n;
    }

    let health = 0;
    if (L.cal && L.cal > 0 && L.cal <= profile.calT * 1.1) health += PTS.cal.p; else if (ended) pen += PTS.cal.n;
    if ((L.pro || 0) >= profile.proT) health += PTS.pro.p; else if (ended) pen += PTS.pro.n;
    if (L.w && L.w > 0) health += PTS.weight.p; else if (ended) pen += PTS.weight.n;

    let culture = 0;
    if ((L.en || 0) >= profile.enT) culture += PTS.en.p; else if (ended) pen += PTS.en.n;
    if ((L.de || 0) >= profile.deT) culture += PTS.de.p; else if (ended) pen += PTS.de.n;

    let career = 0;
    if ((L.pj || 0) >= profile.pjT) career += PTS.pj.p;
    else if ((L.pj || 0) >= profile.pjT / 2) career += PTS.pj.p / 2;
    if (ended && (L.pj || 0) < profile.pjT / 2) pen += PTS.pj.n;

    if (!L.nt && ended) pen += PTS.notToday.n;
    const earned = religion + sports + health + culture + career;
    return { net: earned - pen, earned, pen, religion, sports, health, culture, career };
}

// Level: a full 100-point day = 0.01 level; level = cumulative net / 10,000.
function levelOf(totalRaw) {
    const total = Math.max(0, totalRaw);
    const whole = Math.floor(total / 10000);
    const into = total - whole * 10000;
    return { display: (total / 10000).toFixed(2), whole, into, pct: into / 10000, total };
}

function weekNumber(date, start) {
    if (!start) return 1;
    const ms = new Date(dayId(date) + 'T00:00:00') - new Date(start + 'T00:00:00');
    return Math.max(1, Math.floor(ms / 86400000 / 7) + 1);
}
function isDeload(date, start) {
    const w = weekNumber(date, start);
    return w >= 5 && w % 5 === 0;
}

function fmtNum(n) { return Number.isInteger(n) ? String(n) : n.toFixed(1); }
function arDate(d) { return AR_DAYS[d.getDay()] + ' ' + d.getDate() + ' ' + AR_MONTHS[d.getMonth()]; }
function esc(s) { return String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;'); }

// ---------- computed state ----------

function computeAll() {
    const todayLog = getLog(TODAY);
    const todayScore = scoreDay(todayLog, TODAY);

    let week = { net: 0, earned: 0, pen: 0, areas: { religion: 0, sports: 0, health: 0, culture: 0, career: 0 }, days: [] };
    for (let i = 6; i >= 0; i--) {
        const d = addDays(TODAY, -i);
        const s = scoreDay(getLog(d), d);
        week.net += s.net; week.earned += s.earned; week.pen += s.pen;
        for (const k of Object.keys(week.areas)) week.areas[k] += s[k];
        week.days.push({ label: AR_DAYS_SHORT[d.getDay()], value: s.earned });
    }

    let total = 0;
    const startD = profile.start || dayId(TODAY);
    for (let i = 0; i < 400; i++) {
        const d = addDays(TODAY, -i);
        if (dayId(d) < startD) break;
        total += scoreDay(getLog(d), d).net;
    }
    const lvl = levelOf(total);

    let streak = 0;
    for (let i = 1; i <= 60; i++) {
        const d = addDays(TODAY, -i);
        if (profile.start && dayId(d) < profile.start) break;
        if (scoreDay(getLog(d), d).net >= 80) streak++; else break;
    }

    const weights = [];
    for (let i = 60; i >= 0; i--) {
        const d = addDays(TODAY, -i);
        const w = (getLog(d) || {}).w;
        if (w && w > 0) weights.push({ label: d.getDate() + ' ' + AR_MONTHS[d.getMonth()], value: w });
    }

    return { todayLog, todayScore, week, lvl, streak, weights };
}

// ---------- small view helpers ----------

function barHtml(ratio, color) {
    const pct = Math.max(0, Math.min(100, ratio * 100));
    return '<div class="bar"><i style="width:' + pct + '%;background:' + color + '"></i></div>';
}
function lvlHtml(label, value, ratio, color) {
    return '<div class="lvl"><div class="lvl-head"><span>' + label + '</span><b>' + value + '</b></div>' + barHtml(ratio, color) + '</div>';
}
function chipHtml(id, label, on) {
    return '<button type="button" class="chip" data-act="chip" data-id="' + id + '" aria-pressed="' + (on ? 'true' : 'false') + '">' + label + '</button>';
}
function stepperHtml(id, value, unit, dec) {
    const v = dec ? Number(value).toFixed(dec) : String(value);
    return '<span class="step">' +
        '<button type="button" data-act="inc" data-id="' + id + '" aria-label="زيادة">+</button>' +
        '<b>' + v + (unit ? ' <small>' + unit + '</small>' : '') + '</b>' +
        '<button type="button" data-act="dec" data-id="' + id + '" aria-label="نقصان">−</button>' +
        '</span>';
}
function taskHtml(name, pts, pen, inner) {
    return '<div class="task"><div class="task-head"><span class="task-name">' + name + '</span>' +
        (pts ? '<span class="task-pts"><bdi>+' + pts + '</bdi> نقطة · الخصم <bdi>' + pen + '</bdi></span>' : '') +
        '</div>' + (inner || '') + '</div>';
}

// ---------- today tab ----------

function renderToday(S) {
    const L = S.todayLog || {};
    const st = statusOf(S.todayScore.earned, 100);
    const wst = statusOf(S.week.net, 700);
    const gymDay = GYM_DAY[TODAY.getDay()];

    let h = '';
    h += '<div class="group"><div class="glabel">نقاطك</div><h2>النهاردة والأسبوع</h2>';
    const pctToday = Math.max(0, Math.min(100, S.todayScore.earned));
    h += '<div class="score-row">' +
        '<div class="ring" style="--p:' + pctToday + ';--c:' + st.color + '"><div class="ring-in">' +
        '<div class="score-num"><bdi>' + S.todayScore.earned + '</bdi><small> / 100</small></div>' +
        '<div class="ring-k">النهاردة</div></div></div>' +
        '<div class="score-meta"><div class="score-status">' + st.label + '</div>' +
        '<div class="score-sub">الهدف 100 نقطة في اليوم</div></div></div>';
    h += lvlHtml('الأسبوع (بعد الخصومات)', S.week.net + ' من 700', Math.max(0, S.week.net) / 700, wst.color);
    h += '<div class="caption">خصومات الأسبوع حتى الآن: <bdi>' + S.week.pen + '</bdi> نقطة. الخصم بيتحسب بعد ما اليوم يخلص، فلسّه قدامك فرصة تكمّل مهام النهاردة.</div>';
    if (S.streak > 0) h += '<div class="caption">سلسلة الأيام فوق 80 نقطة: <bdi>' + S.streak + '</bdi> ' + (S.streak === 1 ? 'يوم' : 'أيام') + '.</div>';
    h += '</div>';

    h += '<div class="group"><h2>العمل اليومي</h2>';
    h += taskHtml('not today', '', '', '<div class="chips">' + chipHtml('nt', 'not today', !!L.nt) + '</div>');
    h += '<div class="caption">لازم تعلّم عليها كل يوم. لو معلّمتهاش، بيتخصم <bdi>40</bdi> نقطة بعد ما اليوم يخلص (مفيش نقاط زيادة لو علّمتها).</div>';
    h += '</div>';

    h += '<div class="group"><h2>الجانب الديني</h2>';
    h += taskHtml('الصلوات الخمس', '2 لكل صلاة', '1',
        '<div class="chips">' + PRAYERS.map((p, i) => chipHtml('pr' + i, p, !!(L.pr && L.pr[i]))).join('') + '</div>');
    h += '<div class="chips" style="margin-top:10px">' +
        chipHtml('as', 'أذكار الصباح', !!L.as) + chipHtml('am', 'أذكار المساء', !!L.am) +
        chipHtml('ha', 'حديث اليوم', !!L.ha) + chipHtml('wi', 'الورد', !!L.wi) +
        chipHtml('sr', 'السنن الرواتب', !!L.sr) + '</div>';
    h += '<div class="caption">أذكار الصباح <bdi>+3</bdi> وخصمها <bdi>2</bdi> · أذكار المساء <bdi>+3</bdi> وخصمها <bdi>2</bdi> · الحديث <bdi>+2</bdi> وخصمه <bdi>1</bdi> · الورد <bdi>+2</bdi> وخصمه <bdi>1</bdi> · السنن الرواتب <bdi>+2</bdi> وخصمها <bdi>1</bdi> (نقطتان زيادة فوق المية).</div>';
    h += '</div>';

    h += '<div class="group"><h2>الجانب الرياضي</h2>';
    if (gymDay) {
        h += taskHtml('النهاردة يوم ' + DAY_NAME[gymDay] + ' في الجيم', '14', '7',
            '<div class="caption">نقاط التمرين بتحسب من اللي تسجله في تبويب الجيم: كل تمرين تكمل مجموعاته يقربك من الـ 14.</div>' +
            '<button type="button" class="btn btn-secondary" data-act="goto" data-id="gym">سجّل تمرين النهاردة</button>');
        h += taskHtml('دقائق المشي النهاردة', '6', '3', stepperHtml('walk', L.walk || 0, 'دقيقة'));
    } else {
        h += taskHtml('النهاردة راحة من الجيم', '20', '10',
            '<div class="caption">يوم راحة: مشي 45 دقيقة ياخد نقاط الرياضة كلها. ولو تمرنت بدل المشي، سجّله من تبويب الجيم ويتحسب بنفس نسبة إكمالك.</div>');
        h += taskHtml('دقائق المشي النهاردة', '', '', stepperHtml('walk', L.walk || 0, 'دقيقة'));
    }
    h += '</div>';

    h += '<div class="group"><h2>الجانب الصحي</h2>';
    h += taskHtml('سعرات ضمن الهدف (' + profile.calT + ' كالوري)', '8', '4', stepperHtml('cal', L.cal || 0, 'كالوري'));
    h += taskHtml('بروتين (' + profile.proT + ' جم أو أكتر)', '8', '4', stepperHtml('pro', L.pro || 0, 'جم'));
    h += taskHtml('سجّل وزنك', '4', '2', stepperHtml('w', L.w || profile.w0, 'كجم', 1));
    h += '</div>';

    h += '<div class="group"><h2>الجانب الثقافي</h2>';
    h += taskHtml('إنجليزي (' + profile.enT + ' دقيقة)', '10', '5', stepperHtml('en', L.en || 0, 'دقيقة'));
    h += taskHtml('ألماني (' + profile.deT + ' دقيقة)', '10', '5', stepperHtml('de', L.de || 0, 'دقيقة'));
    h += '</div>';

    h += '<div class="group"><h2>الجانب الوظيفي</h2>';
    h += taskHtml('مشروعك الجديد (' + profile.pjT + ' دقيقة = 20 نقطة، نصها = 10)', '20', '10', stepperHtml('pj', L.pj || 0, 'دقيقة'));
    h += '</div>';

    return h;
}

// ---------- gym tab ----------

let pickedDay = null;
let savedNotes = [];

function gymDraft(day, deload) {
    const existing = getLog(TODAY);
    if (existing && existing.wk && existing.wk.day === day) return existing.wk.ex;
    const d = {};
    for (const def of PLAN[day]) {
        const g = gym[def.id];
        const n = deload ? Math.ceil(def.sets / 2) : def.sets;
        d[def.id] = { kg: (g && g.kg) || 0, sets: Array.from({ length: n }, () => (g && g.rep) || def.lo) };
    }
    return d;
}
let draft = null;

function renderGym() {
    const scheduled = GYM_DAY[TODAY.getDay()] || null;
    const day = scheduled || pickedDay || 'push';
    if (!draft || draft._day !== day) { draft = gymDraft(day, false); draft._day = day; }
    const deload = isDeload(TODAY, profile.start || dayId(TODAY));
    const defs = PLAN[day];

    let h = '';
    if (deload) {
        h += '<div class="callout callout-warning"><div class="callout-title">أسبوع تخفيف</div><p>الأسبوع ' + weekNumber(TODAY, profile.start || dayId(TODAY)) + ' أسبوع تخفيف: نص عدد المجموعات بنفس الأوزان، عشان جسمك يرايح ويرجع أقوى.</p></div>';
    }

    h += '<div class="group"><h2>البرنامج الأسبوعي</h2><div class="rows">' +
        '<div class="row"><div><div class="r-name">السبت — دفع</div><div class="r-detail">صدر، كتف، تراي</div></div></div>' +
        '<div class="row"><div><div class="r-name">الاثنين — سحب</div><div class="r-detail">ظهر، بايسبس</div></div></div>' +
        '<div class="row"><div><div class="r-name">الأربعاء — أرجل وكور</div><div class="r-detail">أرجل، سمانة، بلانك</div></div></div>' +
        '<div class="row"><div><div class="r-name">باقي الأيام</div><div class="r-detail">راحة + مشي من 30 لـ 45 دقيقة</div></div></div>' +
        '</div></div>';

    h += '<div class="group"><h2>' + (scheduled ? 'تمرين النهاردة: يوم ' + DAY_NAME[scheduled] : 'النهاردة راحة') + '</h2>';
    if (!scheduled) {
        h += '<p style="color:var(--ink2)">مفيش تمرين مجدول النهاردة. لو حابب تتمرن زيادة، اختار اليوم:</p>' +
            '<div class="chips" style="margin-bottom:14px">' + ['push', 'pull', 'legs'].map(k =>
                '<button type="button" class="chip" data-act="pickday" data-id="' + k + '" aria-pressed="' + (pickedDay === k ? 'true' : 'false') + '">' + DAY_NAME[k] + '</button>').join('') + '</div>';
    }

    h += '<div class="exlist">';
    let logged = 0;
    for (const def of defs) {
        const e = draft[def.id];
        if (e && e.sets.every(r => r > 0)) logged++;
        const unit = def.unit === 'sec' ? 'ثانية' : 'عدّة';
        h += '<div class="ex"><div class="ex-head"><div><div class="ex-name">' + def.name + '</div><div class="ex-en">' + def.en + '</div></div>' +
            '<div class="ex-target">الهدف: <bdi>' + def.sets + '</bdi> × <bdi>' + def.lo + '–' + def.hi + '</bdi> ' + unit + '</div></div>';
        if (def.unit !== 'sec') {
            h += '<div class="ex-row"><span>الوزن</span>' + stepperHtml('kg:' + def.id, e.kg, 'كجم', def.step < 1 ? 1 : 0) + '</div>';
        }
        e.sets.forEach((r, i) => {
            h += '<div class="ex-row"><span>مجموعة <bdi>' + (i + 1) + '</bdi></span>' + stepperHtml('set:' + def.id + ':' + i, r, unit) + '</div>';
        });
        h += '</div>';
    }
    h += '</div>';

    h += '<button type="button" class="btn btn-primary" data-act="saveworkout" data-id="' + day + '"' + (logged === 0 ? ' disabled' : '') + '>احفظ التمرين (' + logged + ' من ' + defs.length + ' تمارين)</button>';

    if (savedNotes.length > 0) {
        h += '<div class="callout callout-note saved"><div class="callout-title">اتحفظ — أهداف المرة الجاية</div><ol>' +
            savedNotes.map(n => '<li>' + esc(n) + '</li>').join('') + '</ol></div>';
    }
    h += '</div>';

    h += '<div class="group"><h2>نظام التدرج</h2><div class="callout callout-warning"><ol style="margin:0">' +
        '<li>ابدأ بوزن خفيف تقدر تكمل بيه المجموعات بتكنيك سليم، وسجّله. التكنيك قبل الوزن.</li>' +
        '<li>لو كملت هدفك في كل المجموعات، التطبيق يزوّدلك عدّة في المجموعة المرة الجاية.</li>' +
        '<li>لما توصل أعلى عدد في المدى في كل المجموعات، الوزن يزيد 2.5 كجم (5 كجم للأرجل) وترجع لأول المدى.</li>' +
        '<li>لو مكملتش الهدف، الهدف يفضل زي ما هو لحد ما تعدّيه.</li>' +
        '<li>كل خامس أسبوع أسبوع تخفيف: نص المجموعات بنفس الوزن.</li>' +
        '<li>سخّن من 5 لـ 10 دقائق قبل التمرين، وكارديو خفيف أيام الراحة.</li>' +
        '</ol></div>' +
        '<div class="callout callout-warning"><div class="callout-title">ملحوظة</div><p style="margin:0">البرنامج ده خطة تدريب عامة للمبتدئين معاد تصميمها من تمارين ملفك، مش نصيحة طبية. لو عندك أي إصابة أو حالة صحية، اسأل دكتور أو مدرب قبل ما تبدأ.</p></div></div>';

    return h;
}

function applySession(day, exLog, deload) {
    const notes = [];
    for (const def of PLAN[day] || []) {
        const e = exLog[def.id];
        if (!e || e.sets.length === 0 || !e.sets.every(r => r > 0)) continue;
        const cur = gym[def.id] || { kg: e.kg, rep: def.lo };
        cur.kg = e.kg;
        if (def.unit === 'sec') {
            if (e.sets.every(r => r >= cur.rep)) {
                cur.rep = Math.min(cur.rep + 5, def.hi);
                notes.push(def.name + ': الهدف الجاي ' + cur.rep + ' ثانية');
            }
        } else if (!deload && e.sets.every(r => r >= def.hi) && cur.rep >= def.hi) {
            cur.kg = e.kg + def.step;
            cur.rep = def.lo;
            notes.push(def.name + ': الوزن الجاي ' + fmtNum(cur.kg) + ' كجم');
        } else if (e.sets.every(r => r >= cur.rep)) {
            cur.rep = Math.min(cur.rep + 1, def.hi);
            notes.push(def.name + ': الهدف الجاي ' + cur.rep + ' عدّة في المجموعة');
        } else {
            notes.push(def.name + ': نفس الهدف المرة الجاية');
        }
        gym[def.id] = cur;
    }
    save('lt-gym.v1', gym);
    return notes;
}

// ---------- progress tab ----------

function bars7Svg(days) {
    // seven day tiles, tinted by how much of the 100 was earned
    let h = '<div class="wk7">';
    for (const d of days) {
        const pct = Math.max(0, Math.min(100, d.value));
        const tint = (pct / 100).toFixed(2);
        h += '<div class="wk" style="--i:' + tint + '"' + (pct >= 80 ? ' data-hot="1"' : '') + '>' +
            '<span class="wk-d">' + d.label + '</span><b>' + d.value + '</b></div>';
    }
    return h + '</div>';
}

function weightSvg(weights) {
    if (weights.length < 2) return '';
    const W = 320, H = 120, P = 8;
    const vals = weights.map(w => w.value);
    const min = Math.min(...vals), max = Math.max(...vals);
    const span = (max - min) || 1;
    const pts = weights.map((w, i) => {
        const x = P + (W - 2 * P) * (weights.length === 1 ? 0 : i / (weights.length - 1));
        const y = P + (H - 2 * P) * (1 - (w.value - min) / span);
        return x.toFixed(1) + ',' + y.toFixed(1);
    }).join(' ');
    return '<svg class="chart" viewBox="0 0 ' + W + ' ' + H + '" role="img" aria-label="خط الوزن">' +
        '<polyline points="' + pts + '" fill="none" stroke="' + TEAL + '" stroke-width="2.5" stroke-linejoin="round" stroke-linecap="round"/>' +
        '</svg>' +
        '<div class="chart-note">من ' + fmtNum(min) + ' لـ ' + fmtNum(max) + ' كجم</div>';
}

function renderProg(S) {
    const lvl = S.lvl;
    let h = '';

    h += '<div class="group"><h2>مستواك</h2>';
    h += '<div class="score-row">' +
        '<div class="ring" style="--p:' + (lvl.pct * 100).toFixed(1) + ';--c:' + TEAL + '"><div class="ring-in">' +
        '<div class="score-num"><bdi>' + lvl.display + '</bdi></div>' +
        '<div class="ring-k">المستوى</div></div></div>' +
        '<div class="score-meta"><div class="score-status">المستوى الحالي</div>' +
        '<div class="score-sub"><bdi>' + lvl.into + '</bdi> من <bdi>10000</bdi> نقطة للمستوى <bdi>' + (lvl.whole + 1) + '</bdi></div></div></div>';
    h += lvlHtml('نحو المستوى ' + (lvl.whole + 1), lvl.into + ' من 10000 نقطة', lvl.pct, TEAL);
    h += '<div class="caption">مجموع نقاطك من أول يوم بعد الخصومات: <bdi>' + lvl.total + '</bdi> نقطة. كل يوم كامل (100 نقطة) يزوّد مستواك <bdi>0.01</bdi>، والخصومات تنزّله. 100 يوم كامل = مستوى واحد.</div>';
    h += '</div>';

    h += '<div class="group"><h2>نقاط آخر 7 أيام</h2>';
    h += '<div class="chart-note">النقاط المكتسبة كل يوم قبل الخصم</div>';
    h += bars7Svg(S.week.days);
    h += '<div class="caption">إجمالي الأسبوع بعد الخصومات: <bdi>' + S.week.net + '</bdi> من 700 (مكتسب <bdi>' + S.week.earned + '</bdi> − خصم <bdi>' + S.week.pen + '</bdi>). سلسلة الأيام فوق 80: <bdi>' + S.streak + '</bdi>.</div>';
    h += '</div>';

    h += '<div class="group"><h2>مستوى كل جانب هالأسبوع</h2>';
    const areas = [['religion', 'ديني'], ['sports', 'رياضي'], ['health', 'صحي'], ['culture', 'ثقافي'], ['career', 'وظيفي']];
    for (const [k, label] of areas) {
        const v = S.week.areas[k];
        h += lvlHtml(label, v + ' من 140', Math.max(0, v) / 140, statusOf(v, 140).color);
    }
    h += '</div>';

    h += '<div class="group"><h2>الوزن</h2>';
    if (S.weights.length >= 2) {
        h += weightSvg(S.weights);
        const lastW = S.weights[S.weights.length - 1];
        h += '<div class="caption">آخر تسجيل: <bdi>' + fmtNum(lastW.value) + '</bdi> كجم يوم ' + lastW.label + '. البداية: <bdi>' + fmtNum(profile.w0) + '</bdi> كجم، الطول: <bdi>' + profile.h + '</bdi> سم.</div>';
    } else {
        h += '<p style="color:var(--ink2)">سجّل وزنك يوميًا من تبويب اليوم، وهنا هيظهر خط تطوره.</p>';
    }
    h += '</div>';

    h += '<div class="group"><h2>أهدافك</h2>';
    h += taskHtml('هدف السعرات اليومي', '', '', stepperHtml('t:calT', profile.calT, 'كالوري'));
    h += taskHtml('هدف البروتين اليومي', '', '', stepperHtml('t:proT', profile.proT, 'جم'));
    h += taskHtml('دقائق الإنجليزي', '', '', stepperHtml('t:enT', profile.enT, 'دقيقة'));
    h += taskHtml('دقائق الألماني', '', '', stepperHtml('t:deT', profile.deT, 'دقيقة'));
    h += taskHtml('دقائق المشروع', '', '', stepperHtml('t:pjT', profile.pjT, 'دقيقة'));
    h += '</div>';

    h += '<div class="group"><h2>ويدجت الشاشة الرئيسية</h2>';
    if (!sync.token) {
        h += '<p style="color:var(--ink2)">عشان ويدجت الآيفون يعرض أرقامك، التطبيق بيحفظ ملخص يومك في Gist سري على حسابك في GitHub. الصق التوكن هنا مرة واحدة، وهيتخزن على جهازك بس:</p>';
        h += '<input type="password" id="syncToken" class="input" dir="ltr" placeholder="ghp_..." autocomplete="off">';
        h += '<button type="button" class="btn btn-primary" data-act="savetoken">احفظ التوكن وابدأ المزامنة</button>';
    } else {
        h += '<div class="caption" id="syncStatus">' + (sync.lastError ? 'خطأ في المزامنة: ' + esc(sync.lastError) : sync.lastSync ? 'المزامنة شغالة.' : 'جاهز للمزامنة.') + '</div>';
        if (sync.rawUrl) {
            h += '<button type="button" class="btn btn-primary" data-act="copyscript" data-id="bars">انسخ سكريبت الشرائط — سمّه Levels Bars</button>';
            h += '<button type="button" class="btn btn-primary" data-act="copyscript" data-id="ring">انسخ سكريبت الحلقة — سمّه Levels Ring</button>';
            h += '<div class="caption">كل زرار بيعمل سكربت مختلف: الأول ويدجت شرائط (Today Progress + Level)، والتاني حلقة Level دائرية. اعمل سكربتين في Scriptable وسمّهم زي المكتوب. نفس السكربت بيغير شكله لوحده حسب المكان: الشاشة الرئيسية (صغير/وسط) أو شاشة القفل (دائري أو مستطيل).</div>';
            h += '<button type="button" class="btn btn-primary" data-act="copyscript" data-id="rem">انسخ سكريبت التذكيرات — سمّه Levels Reminders</button>';
            h += '<div class="caption">بينزّل مهام النهاردة (الصلوات والأذكار والحديث والورد والسنن و not today) في قائمة اسمها Levels في تطبيق التذكيرات، ولما تعلّم عليها وتشغّل السكريبت (أو الأوتوميشن) بتتعلّم هنا. السكريبت ده فيه التوكن بتاعك جواه، فمتشاركوش مع حد.</div>';
            h += '<button type="button" class="btn btn-primary" data-act="copyscript" data-id="act">انسخ سكريبت سجل النشاط — سمّه Levels Activity</button>';
            h += '<div class="caption">ويدجت كبير (أو وسط) بيعرض آخر 28 يوم: الدين (أخضر لما تجيب نقاطه كاملة 20)، المشي (أزرق لما تكمل هدف المشي)، الثقافي (برتقاني لما تكمل الإنجليزي والألماني).</div>';
            h += '<div class="caption" id="copyStatus"></div>';
            h += '<div id="scriptBoxWrap"></div>';
        }
        h += '<button type="button" class="btn btn-secondary" data-act="cleartoken">امسح التوكن</button>';
    }
    h += '<div class="caption">اللي بيتبعت لحسابك على GitHub هو الملخص بس (نقاط النهاردة، المستوى، الأسبوع). التفاصيل الكاملة تفضل على جهازك، ومحدش يقدر يشوف الملخص غير اللي معاه لينك الويدجت.</div>';
    h += '</div>';

    return h;
}

// ---------- actions ----------

const STEP_DEFS = {
    walk: { step: 5, min: 0, max: 180, field: 'walk' },
    cal: { step: 50, min: 0, max: 6000, field: 'cal' },
    pro: { step: 5, min: 0, max: 300, field: 'pro' },
    w: { step: 0.1, min: 40, max: 200, field: 'w' },
    en: { step: 5, min: 0, max: 240, field: 'en' },
    de: { step: 5, min: 0, max: 240, field: 'de' },
    pj: { step: 15, min: 0, max: 360, field: 'pj' },
};
const TARGET_DEFS = {
    calT: { step: 50, min: 1000, max: 5000 },
    proT: { step: 5, min: 30, max: 300 },
    enT: { step: 5, min: 5, max: 180 },
    deT: { step: 5, min: 5, max: 180 },
    pjT: { step: 15, min: 15, max: 360 },
};

let currentTab = 'today';

function rerender() {
    const S = computeAll();
    // top bars
    const st = statusOf(S.todayScore.earned, 100);
    document.getElementById('tbTodayVal').textContent = S.todayScore.earned + ' من 100';
    const tb = document.getElementById('tbTodayBar');
    tb.style.width = Math.max(0, Math.min(100, S.todayScore.earned)) + '%';
    tb.style.background = st.color;
    document.getElementById('tbLevelLabel').textContent = 'المستوى ' + S.lvl.display;
    document.getElementById('tbLevelVal').textContent = S.lvl.into + ' من 10000 للمستوى ' + (S.lvl.whole + 1);
    const lb = document.getElementById('tbLevelBar');
    lb.style.width = (S.lvl.pct * 100) + '%';
    lb.style.background = TEAL;

    document.getElementById('tab-today').innerHTML = renderToday(S);
    document.getElementById('tab-gym').innerHTML = renderGym();
    document.getElementById('tab-prog').innerHTML = renderProg(S);
}

function handleAct(act, id, el) {
    const L = getLog(TODAY) || {};
    if (act === 'chip') {
        if (id.startsWith('pr')) {
            const i = Number(id.slice(2));
            const pr = (L.pr || [false, false, false, false, false]).slice();
            pr[i] = !pr[i];
            setDay(TODAY, { pr });
        } else {
            setDay(TODAY, { [id]: !L[id] });
        }
        queueSync();
        rerender();
    } else if (act === 'inc' || act === 'dec') {
        const dir = act === 'inc' ? 1 : -1;
        if (id.startsWith('t:')) {
            const k = id.slice(2);
            const def = TARGET_DEFS[k];
            profile[k] = Math.round(Math.max(def.min, Math.min(def.max, profile[k] + dir * def.step)) * 10) / 10;
            save('lt-profile.v1', profile);
            queueSync();
        } else if (id.startsWith('kg:')) {
            const exId = id.slice(3);
            const def = Object.values(PLAN).flat().find(d => d.id === exId);
            const e = draft[exId];
            e.kg = Math.round(Math.max(0, Math.min(400, e.kg + dir * def.step)) * 10) / 10;
        } else if (id.startsWith('set:')) {
            const parts = id.split(':');
            const exId = parts[1], i = Number(parts[2]);
            const def = Object.values(PLAN).flat().find(d => d.id === exId);
            const stp = def.unit === 'sec' ? 5 : 1;
            const mx = def.unit === 'sec' ? 300 : 50;
            const e = draft[exId];
            e.sets[i] = Math.max(0, Math.min(mx, e.sets[i] + dir * stp));
        } else {
            const def = STEP_DEFS[id];
            const cur = L[def.field] !== undefined ? L[def.field] : (id === 'w' ? profile.w0 : 0);
            const next = Math.round(Math.max(def.min, Math.min(def.max, cur + dir * def.step)) * 10) / 10;
            setDay(TODAY, { [def.field]: next });
        }
        queueSync();
        rerender();
    } else if (act === 'goto') {
        switchTab(id);
    } else if (act === 'pickday') {
        pickedDay = id;
        draft = null;
        savedNotes = [];
        rerender();
    } else if (act === 'saveworkout') {
        const day = id;
        const exLog = {};
        for (const def of PLAN[day]) {
            const e = draft[def.id];
            if (e) exLog[def.id] = { kg: e.kg, sets: e.sets.slice() };
        }
        const deload = isDeload(TODAY, profile.start || dayId(TODAY));
        setDay(TODAY, { wk: { day, ex: exLog } });
        savedNotes = applySession(day, exLog, deload);
        queueSync();
        rerender();
    } else if (act === 'savetoken') {
        const inp = document.getElementById('syncToken');
        const t = inp ? inp.value.trim() : '';
        if (t.length < 10) { if (inp) inp.focus(); return; }
        sync.token = t;
        sync.gistId = '';
        sync.rawUrl = '';
        sync.lastError = '';
        save('lt-sync.v1', sync);
        rerender();
        setSyncStatus('بيحفظ نسخة للويدجت...');
        doSync();
    } else if (act === 'cleartoken') {
        sync = { token: '', gistId: '', rawUrl: '', lastSync: '', lastError: '' };
        save('lt-sync.v1', sync);
        rerender();
    } else if (act === 'copyscript') {
        const txt = id === 'ring' ? ringScriptText() : id === 'rem' ? remScriptText() : id === 'act' ? activityScriptText() : widgetScriptText();
        const showFallback = () => {
            const wrap = document.getElementById('scriptBoxWrap');
            if (wrap) wrap.innerHTML = '<textarea class="input scriptbox" dir="ltr" readonly>' + esc(txt) + '</textarea><div class="caption">حدّد الكود كله وانسخه يدوي.</div>';
        };
        const cs = document.getElementById('copyStatus');
        if (navigator.clipboard && navigator.clipboard.writeText) {
            navigator.clipboard.writeText(txt).then(() => { if (cs) cs.textContent = 'اتنسخ! الصقه في Scriptable.'; }).catch(showFallback);
        } else { showFallback(); }
    }
}

function switchTab(tab) {
    currentTab = tab;
    document.querySelectorAll('.tab').forEach(b => b.setAttribute('aria-current', b.dataset.tab === tab ? 'true' : 'false'));
    for (const t of ['today', 'gym', 'prog']) {
        document.getElementById('tab-' + t).hidden = t !== tab;
    }
    window.scrollTo(0, 0);
}

// ---------- gist sync (widget) ----------

function setSyncStatus(msg, isErr) {
    const el = document.getElementById('syncStatus');
    if (el) { el.textContent = msg; el.style.color = isErr ? '#ed313e' : 'var(--ink2)'; }
}

let syncTimer = null;
function queueSync() {
    if (!sync.token) return;
    clearTimeout(syncTimer);
    syncTimer = setTimeout(doSync, 1500);
}

async function doSync() {
    if (!sync.token) return;
    setSyncStatus('بيحفظ نسخة للويدجت...');
    try {
        const S = computeAll();
        const payload = {
            app: 'Levels',
            date: arDate(TODAY),
            today: S.todayScore.earned,
            target: 100,
            level: S.lvl.display,
            into: S.lvl.into,
            weekNet: S.week.net,
            streak: S.streak,
            dayId: dayId(TODAY),
            tasks: taskList(),
            hist: { rows: histRows() },
            updatedAt: new Date().toISOString()
        };
        const content = JSON.stringify(payload);
        const headers = {
            'Authorization': 'Bearer ' + sync.token,
            'Accept': 'application/vnd.github+json',
            'Content-Type': 'application/json'
        };
        let res = null;
        if (sync.gistId) {
            res = await fetch('https://api.github.com/gists/' + sync.gistId, {
                method: 'PATCH', headers: headers,
                body: JSON.stringify({ files: { 'levels.json': { content: content } } })
            });
            if (res.status === 404) { sync.gistId = ''; res = null; }
        }
        if (!sync.gistId) {
            res = await fetch('https://api.github.com/gists', {
                method: 'POST', headers: headers,
                body: JSON.stringify({ description: 'Levels widget data', public: false, files: { 'levels.json': { content: content } } })
            });
        }
        if (!res.ok) {
            if (res.status === 401) throw new Error('التوكن مش مقبول (401). اتأكد إنك نسخته كامل وإن صلاحية gist متعلم عليها.');
            if (res.status === 403) throw new Error('GitHub رفض (403). التوكن محتاج صلاحية gist.');
            throw new Error('GitHub رد برقم ' + res.status);
        }
        const g = await res.json();
        sync.gistId = g.id;
        sync.rawUrl = 'https://gist.githubusercontent.com/' + g.owner.login + '/' + g.id + '/raw/levels.json';
        sync.lastSync = new Date().toISOString();
        sync.lastError = '';
        save('lt-sync.v1', sync);
        setSyncStatus('آخر مزامنة: ' + new Date().toLocaleTimeString('ar-EG', { hour: 'numeric', minute: '2-digit' }));
    } catch (e) {
        sync.lastError = String((e && e.message) || e);
        save('lt-sync.v1', sync);
        setSyncStatus('خطأ في المزامنة: ' + sync.lastError, true);
    }
}


// ---------- reminders two-way (via gist) ----------

function remItems() {
    const L = getLog(TODAY) || {};
    const gymDay = GYM_DAY[TODAY.getDay()];
    const walkT = gymDay ? 30 : 45;
    const items = [];
    PRAYERS.forEach(function (p, i) { items.push({ id: 'pr' + i, t: p, done: !!(L.pr && L.pr[i]) }); });
    items.push({ id: 'as', t: 'أذكار الصباح', done: !!L.as });
    items.push({ id: 'am', t: 'أذكار المساء', done: !!L.am });
    items.push({ id: 'ha', t: 'حديث اليوم', done: !!L.ha });
    items.push({ id: 'wi', t: 'الورد', done: !!L.wi });
    items.push({ id: 'sr', t: 'السنن الرواتب', done: !!L.sr });
    items.push({ id: 'nt', t: 'not today', done: !!L.nt });
    if (gymDay) items.push({ id: 'gym', t: 'تمرين الجيم (سجّله من تطبيق Levels)', done: workoutFraction(L, gymDay) >= 1 });
    items.push({ id: 'walk', t: 'مشي ' + walkT + ' دقيقة', done: (L.walk || 0) >= walkT, target: walkT });
    items.push({ id: 'en', t: 'إنجليزي ' + profile.enT + ' دقيقة', done: (L.en || 0) >= profile.enT, target: profile.enT });
    items.push({ id: 'de', t: 'ألماني ' + profile.deT + ' دقيقة', done: (L.de || 0) >= profile.deT, target: profile.deT });
    return items;
}
function taskList() {
    return remItems().map(function (x) { return { id: x.id, t: x.t, done: x.done }; });
}

let pulling = false;
async function pullReminders() {
    if (!sync.token || !sync.gistId || pulling) return;
    pulling = true;
    try {
        const res = await fetch('https://api.github.com/gists/' + sync.gistId, {
            headers: { 'Authorization': 'Bearer ' + sync.token, 'Accept': 'application/vnd.github+json' },
            cache: 'no-store'
        });
        if (!res.ok) return;
        const g = await res.json();
        const f = g.files && g.files['reminders.json'];
        if (!f || !f.content) return;
        const d = JSON.parse(f.content);
        const last = load('lt-rem.v1', {}).at || '';
        if (!d.updatedAt || d.updatedAt <= last || d.date !== dayId(TODAY) || !Array.isArray(d.done)) return;
        save('lt-rem.v1', { at: d.updatedAt });
        const L = getLog(TODAY) || {};
        const patch = {};
        let pr = (L.pr || [false, false, false, false, false]).slice();
        let changed = false;
        const items = remItems();
        for (const id of d.done) {
            const it = items.find(function (x) { return x.id === id; });
            if (!it || it.done || id === 'gym') continue;
            if (id.startsWith('pr')) pr[Number(id.slice(2))] = true;
            else if (it.target) patch[id] = Math.max(L[id] || 0, it.target);
            else patch[id] = true;
            changed = true;
        }
        if (changed) {
            patch.pr = pr;
            setDay(TODAY, patch);
            rerender();
            queueSync();
        }
    } catch (e) { /* offline: try again later */ }
    finally { pulling = false; }
}

function remScriptText() {
    return '// Levels Reminders sync \u2014 Scriptable\n' +
'const TOKEN = "' + sync.token + '";\n' +
'const GIST = "' + sync.gistId + '";\n' +
'const LIST = "Levels";\n' +
'\n' +
'async function show(title, body) {\n' +
'  console.log(title + ": " + body);\n' +
'  if (config.runsInApp) {\n' +
'    const a = new Alert(); a.title = title; a.message = body; a.addAction("OK"); await a.present();\n' +
'  } else {\n' +
'    const n = new Notification(); n.title = title; n.body = body; await n.schedule();\n' +
'  }\n' +
'}\n' +
'\n' +
'async function api(method, body) {\n' +
'  const r = new Request("https://api.github.com/gists/" + GIST);\n' +
'  r.method = method;\n' +
'  r.headers = { "Authorization": "Bearer " + TOKEN, "Accept": "application/vnd.github+json", "Content-Type": "application/json", "User-Agent": "levels-reminders" };\n' +
'  if (body) r.body = JSON.stringify(body);\n' +
'  return await r.loadJSON();\n' +
'}\n' +
'\n' +
'try {\n' +
'  console.log("Levels Reminders: start");\n' +
'  const g = await api("GET");\n' +
'  if (!g.files || !g.files["levels.json"]) { throw new Error("Gist not readable: " + (g.message || "unknown")); }\n' +
'  const d = JSON.parse(g.files["levels.json"].content);\n' +
'  const today = d.dayId;\n' +
'  const tasks = d.tasks || [];\n' +
'  if (!today || tasks.length === 0) { throw new Error("Open the Levels app once, then run again."); }\n' +
'  console.log("Got " + tasks.length + " tasks for " + today);\n' +
'\n' +
'  let cal = null;\n' +
'  let listName = LIST;\n' +
'  try { cal = await Calendar.forRemindersByTitle(LIST); } catch (e) { cal = null; }\n' +
'  if (!cal) {\n' +
'    try { cal = Calendar.createForReminders(LIST); if (cal && cal.then) cal = await cal; } catch (e) { cal = null; }\n' +
'  }\n' +
'  if (!cal) { cal = await Calendar.defaultForReminders(); listName = cal.title + " (default list)"; }\n' +
'  console.log("List: " + listName + " | modifiable: " + cal.allowsContentModifications);\n' +
'\n' +
'  const all = await Reminder.all([cal]);\n' +
'  const mine = all.filter(function (r) { return (r.notes || "").indexOf("levels:") === 0; });\n' +
'  let removed = 0, added = 0, ticked = 0, saveErr = "";\n' +
'  for (const r of mine) {\n' +
'    if ((r.notes || "").indexOf("levels:" + today + ":") !== 0) { r.remove(); removed++; }\n' +
'  }\n' +
'\n' +
'  const done = [];\n' +
'  for (const t of tasks) {\n' +
'    const tag = "levels:" + today + ":" + t.id;\n' +
'    let r = mine.find(function (x) { return x.notes === tag; });\n' +
'    if (!r) {\n' +
'      r = new Reminder();\n' +
'      r.calendar = cal;\n' +
'      r.title = t.t;\n' +
'      r.notes = tag;\n' +
'      r.dueDate = new Date();\n' +
'      r.dueDateIncludesTime = false;\n' +
'      r.isCompleted = !!t.done;\n' +
'      try { r.save(); added++; } catch (e) { saveErr = String(e); console.log("save failed: " + saveErr); }\n' +
'    } else if (t.done && !r.isCompleted) {\n' +
'      r.isCompleted = true;\n' +
'      r.save();\n' +
'      ticked++;\n' +
'    }\n' +
'    if (r.isCompleted || t.done) done.push(t.id);\n' +
'  }\n' +
'\n' +
'  const check = (await Reminder.all([cal])).filter(function (x) { return (x.notes || "").indexOf("levels:" + today + ":") === 0; }).length;\n' +
'  console.log("Reminders found in list after save: " + check);\n' +
'  if (added > 0 && check === 0) { throw new Error("Saved " + added + " but none found in list " + listName + ". Check Settings > Scriptable > Reminders access." + (saveErr ? " " + saveErr : "")); }\n' +
'  if (saveErr && added === 0) { throw new Error("Could not create reminders: " + saveErr + ". Allow Reminders access for Scriptable in iPhone Settings."); }\n' +
'  const res = await api("PATCH", { files: { "reminders.json": { content: JSON.stringify({ date: today, done: done, updatedAt: new Date().toISOString() }) } } });\n' +
'  if (res && res.message) { throw new Error("Could not save to gist: " + res.message); }\n' +
'  await show("Levels Reminders OK", "List: " + listName + "\\nAdded " + added + ", ticked " + ticked + ", removed old " + removed + "\\nIn list now: " + check + "\\nTasks read: " + tasks.length + " | done today: " + done.length);\n' +
'} catch (e) {\n' +
'  await show("Levels Reminders FAILED", String((e && e.message) || e));\n' +
'}\n' +
'Script.complete();\n';
}


// ---------- activity log widget ----------

const ACT_SCRIPT_SRC = "// Levels Activity Log widget \u2014 Scriptable (native elements, crisp at any scale)\nconst URL = \"__URL__\";\nconst family = config.widgetFamily || \"large\";\nconst BG = new Color(\"#161618\");\nconst GREY = new Color(\"#ffffff\", 0.16);\nconst DIM = new Color(\"#ffffff\", 0.6);\nconst WHITE = Color.white();\n\nfunction label(parent, s, size, bold, color) {\n  const t = parent.addText(s);\n  t.font = bold ? Font.boldSystemFont(size) : Font.systemFont(size);\n  t.textColor = color;\n  t.lineLimit = 1;\n  return t;\n}\nfunction count(days) { return days.split(\"\").filter(function (c) { return c === \"1\"; }).length; }\nfunction dotsRow(parent, days, from, to, color, dw, dh, gap, radius) {\n  const hs = parent.addStack();\n  hs.layoutHorizontally();\n  for (let i = from; i < to; i++) {\n    const cell = hs.addStack();\n    cell.size = new Size(dw, dh);\n    cell.cornerRadius = radius;\n    cell.backgroundColor = days[i] === \"1\" ? new Color(color) : GREY;\n    if (i === 27) { cell.borderWidth = 2; cell.borderColor = new Color(\"#bf5af2\"); }\n    if (i < to - 1) hs.addSpacer(gap);\n  }\n}\n\nfunction buildLarge(w, rows, doneToday, cw) {\n  w.setPadding(24, 28, 24, 28);\n  const cols = 14, gap = 4;\n  const dw = Math.floor((cw - (cols - 1) * gap) / cols), dh = 14;\n  const head = w.addStack();\n  head.layoutHorizontally();\n  label(head, \"Activity Log\", 15, true, WHITE);\n  head.addSpacer();\n  label(head, \"today \\u25cf\", 14, false, new Color(\"#bf5af2\"));\n  w.addSpacer(12);\n  label(w, \"Last 28 days\", 30, true, WHITE);\n  w.addSpacer(14);\n  for (const r of rows) {\n    const h = w.addStack();\n    h.layoutHorizontally();\n    label(h, r.t, 15, false, WHITE);\n    h.addSpacer();\n    label(h, count(r.days) + \" days\", 14, false, DIM);\n    w.addSpacer(6);\n    dotsRow(w, r.days, 0, 14, r.c, dw, dh, gap, 4);\n    w.addSpacer(gap);\n    dotsRow(w, r.days, 14, 28, r.c, dw, dh, gap, 4);\n    w.addSpacer(14);\n  }\n  w.addSpacer();\n  label(w, \"Today \\u00b7 \" + doneToday + \" / \" + rows.length + \" activities\", 12, false, DIM);\n}\n\nfunction buildMedium(w, rows, doneToday, cw) {\n  w.setPadding(18, 24, 18, 24);\n  const gap = 2;\n  const dw = Math.max(3, (cw - 70 - 8 - 38 - 27 * gap) / 28), dh = 12;\n  const head = w.addStack();\n  head.layoutHorizontally();\n  label(head, \"Activity Log\", 14, true, WHITE);\n  head.addSpacer();\n  label(head, \"Today \" + doneToday + \"/\" + rows.length, 12, false, DIM);\n  w.addSpacer(12);\n  for (const r of rows) {\n    const line = w.addStack();\n    line.layoutHorizontally();\n    line.centerAlignContent();\n    const n = line.addStack(); n.size = new Size(70, 16);\n    label(n, r.t, 12, false, WHITE);\n    dotsRow(line, r.days, 0, 28, r.c, dw, dh, gap, 3);\n    line.addSpacer(8);\n    const c = line.addStack(); c.size = new Size(38, 16);\n    c.layoutHorizontally(); c.addSpacer();\n    label(c, count(r.days) + \"d\", 12, false, DIM);\n    w.addSpacer(12);\n  }\n}\n\nasync function getData() {\n  const fm = FileManager.local();\n  const path = fm.joinPath(fm.documentsDirectory(), \"levels-activity-cache.json\");\n  for (let i = 0; i < 2; i++) {\n    try {\n      const req = new Request(URL + \"?t=\" + Date.now());\n      req.timeoutInterval = 15;\n      const d = await req.loadJSON();\n      if (d && d.hist) { fm.writeString(path, JSON.stringify(d)); return d; }\n    } catch (e) {}\n  }\n  if (fm.fileExists(path)) return JSON.parse(fm.readString(path));\n  throw new Error(\"no connection\");\n}\n\nconst w = new ListWidget();\nw.backgroundColor = BG;\nw.refreshAfterDate = new Date(Date.now() + 10 * 60 * 1000);\ntry {\n  const d = await getData();\n  const rows = (d.hist && d.hist.rows) || [];\n  if (rows.length === 0) throw new Error(\"Open the Levels app once\");\n  const doneToday = rows.filter(function (r) { return r.days[27] === \"1\"; }).length;\n  const cw = Device.screenSize().width - 26 - 2 * (family === \"large\" ? 28 : 24) - 4;\n  if (family === \"large\") buildLarge(w, rows, doneToday, cw); else buildMedium(w, rows, doneToday, cw);\n} catch (e) {\n  w.setPadding(14, 14, 14, 14);\n  label(w, \"Levels: \" + String((e && e.message) || e), 12, false, WHITE);\n}\nif (config.runsInWidget) { Script.setWidget(w); } else if (family === \"large\") { await w.presentLarge(); } else { await w.presentMedium(); }\nScript.complete();\n";

function histRows() {
    const rows = [
        { t: 'Religion', c: '#32d669', days: '' },
        { t: 'Walk', c: '#0a84ff', days: '' },
        { t: 'Culture', c: '#ff9f0a', days: '' }
    ];
    for (let i = 27; i >= 0; i--) {
        const date = addDays(TODAY, -i);
        const L = getLog(date) || {};
        const sc = scoreDay(L, date);
        const walkT = GYM_DAY[date.getDay()] ? 30 : 45;
        rows[0].days += sc.religion >= 20 ? '1' : '0';
        rows[1].days += (L.walk || 0) >= walkT ? '1' : '0';
        rows[2].days += sc.culture >= 20 ? '1' : '0';
    }
    return rows;
}

function activityScriptText() {
    return ACT_SCRIPT_SRC.replace('__URL__', sync.rawUrl);
}

function widgetScriptText() {
    return `// Levels Bars widget — Scriptable
const URL = "${sync.rawUrl}";
const family = config.widgetFamily || "small";

function bar(pct) {
  const W = 300, H = 10;
  const ctx = new DrawContext();
  ctx.size = new Size(W, H);
  ctx.opaque = false;
  ctx.setFillColor(new Color("#ffffff", 0.22));
  const bg = new Path();
  bg.addRoundedRect(new Rect(0, 0, W, H), H / 2, H / 2);
  ctx.addPath(bg);
  ctx.fillPath();
  if (pct > 0) {
    ctx.setFillColor(new Color("#ffffff"));
    const fg = new Path();
    fg.addRoundedRect(new Rect(0, 0, Math.max(H, Math.round(W * Math.min(1, pct))), H), H / 2, H / 2);
    ctx.addPath(fg);
    ctx.fillPath();
  }
  return ctx.getImage();
}

function thickBar(pct) {
  const W = 300, H = 20;
  const ctx = new DrawContext();
  ctx.size = new Size(W, H);
  ctx.opaque = false;
  ctx.setFillColor(new Color("#ffffff", 0.22));
  const bg = new Path();
  bg.addRoundedRect(new Rect(0, 0, W, H), H / 2, H / 2);
  ctx.addPath(bg);
  ctx.fillPath();
  if (pct > 0) {
    ctx.setFillColor(new Color("#ffffff"));
    const fg = new Path();
    fg.addRoundedRect(new Rect(0, 0, Math.max(H, Math.round(W * Math.min(1, pct))), H), H / 2, H / 2);
    ctx.addPath(fg);
    ctx.fillPath();
  }
  return ctx.getImage();
}

function ring(pct, text) {
  const S = 240, cx = S / 2, cy = S / 2, r = 90, lw = 18;
  const ctx = new DrawContext();
  ctx.size = new Size(S, S);
  ctx.opaque = false;
  ctx.setStrokeColor(new Color("#ffffff", 0.22));
  ctx.setLineWidth(lw);
  const tp = new Path();
  tp.addEllipse(new Rect(cx - r, cy - r, r * 2, r * 2));
  ctx.addPath(tp);
  ctx.strokePath();
  if (pct > 0) {
    ctx.setStrokeColor(new Color("#ffffff"));
    const p = new Path();
    const start = -Math.PI / 2;
    const end = start + Math.PI * 2 * Math.min(1, pct);
    const steps = Math.max(2, Math.round(120 * Math.min(1, pct)));
    for (let i = 0; i <= steps; i++) {
      const a = start + (end - start) * (i / steps);
      const x = cx + r * Math.cos(a), y = cy + r * Math.sin(a);
      if (i === 0) p.move(new Point(x, y)); else p.addLine(new Point(x, y));
    }
    ctx.addPath(p);
    ctx.strokePath();
  }
  ctx.setTextColor(new Color("#ffffff"));
  ctx.setFont(Font.boldSystemFont(54));
  ctx.drawTextInRect(text, new Rect(0, cy - 30, S, 60));
  return ctx.getImage();
}

function addItem(w, iconName, numberText, labelText, pct) {
  const top = w.addStack();
  top.layoutHorizontally();
  top.centerAlignContent();
  try {
    const sym = SFSymbol.named(iconName);
    sym.applyFont(Font.systemFont(12));
    const ist = top.addStack();
    ist.imageSize = new Size(18, 18);
    ist.imageTintColor = Color.white();
    ist.addImage(sym.image);
    top.addSpacer(6);
  } catch (e) {}
  const n = top.addText(numberText);
  n.font = Font.boldSystemFont(20);
  n.textColor = Color.white();
  w.addSpacer(2);
  const l = w.addText(labelText);
  l.font = Font.regularSystemFont(11);
  l.textColor = new Color("#e8e5e2");
  w.addSpacer(5);
  w.addImage(bar(pct));
}

async function getData() {
  const fm = FileManager.local();
  const path = fm.joinPath(fm.documentsDirectory(), "levels-cache.json");
  for (let i = 0; i < 2; i++) {
    try {
      const req = new Request(URL + "?t=" + Date.now());
      req.timeoutInterval = 15;
      const d = await req.loadJSON();
      if (d && d.today !== undefined) { fm.writeString(path, JSON.stringify(d)); return d; }
    } catch (e) {}
  }
  if (fm.fileExists(path)) return JSON.parse(fm.readString(path));
  throw new Error("no connection");
}

const w = new ListWidget();
try {
  const d = await getData();
  const todayPct = Math.min(1, (d.today || 0) / (d.target || 100));
  const levelPct = Math.min(1, (d.into || 0) / 10000);

  if (family === "accessoryCircular") {
    w.addImage(ring(todayPct, String(d.today || 0)));
  } else if (family === "accessoryRectangular") {
    w.setPadding(0, 0, 0, 0);
    const t1 = w.addText("Today " + String(d.today || 0) + "/" + String(d.target || 100));
    t1.font = Font.boldSystemFont(14); t1.textColor = Color.white();
    w.addSpacer(2);
    const b1 = w.addImage(thickBar(todayPct));
    b1.resizable = true; b1.imageSize = new Size(150, 10);
    w.addSpacer(5);
    const t2 = w.addText("Level " + String(d.level || "0.00"));
    t2.font = Font.boldSystemFont(14); t2.textColor = Color.white();
    w.addSpacer(2);
    const b2 = w.addImage(thickBar(levelPct));
    b2.resizable = true; b2.imageSize = new Size(150, 10);
  } else if (family === "accessoryInline") {
    const t = w.addText(String(d.today || 0) + "/100 · Lv " + String(d.level || "0.00"));
    t.font = Font.semiboldSystemFont(14); t.textColor = Color.white();
  } else {
    w.backgroundColor = new Color("#1c1c1e");
    w.setPadding(14, 16, 14, 16);
    addItem(w, "sun.max.fill", String(d.today || 0) + " / " + String(d.target || 100), "Today Progress", todayPct);
    w.addSpacer(10);
    addItem(w, "star.fill", String(d.level || "0.00"), "Level", levelPct);
    w.addSpacer(8);
    const f = w.addText("Week " + String(d.weekNet || 0) + " / 700");
    f.font = Font.regularSystemFont(9);
    f.textColor = new Color("#8e8b88");
  }
} catch (err) {
  const t = w.addText("Levels: no connection");
  t.font = Font.regularSystemFont(12);
  t.textColor = new Color("#e8e5e2");
}
w.refreshAfterDate = new Date(Date.now() + 5 * 60 * 1000);
Script.setWidget(w);
Script.complete();
`;
}

function ringScriptText() {
    return `// Levels Ring widget — Scriptable
const URL = "${sync.rawUrl}";
const family = config.widgetFamily || "small";

function bar(pct) {
  const W = 300, H = 10;
  const ctx = new DrawContext();
  ctx.size = new Size(W, H);
  ctx.opaque = false;
  ctx.setFillColor(new Color("#ffffff", 0.22));
  const bg = new Path();
  bg.addRoundedRect(new Rect(0, 0, W, H), H / 2, H / 2);
  ctx.addPath(bg);
  ctx.fillPath();
  if (pct > 0) {
    ctx.setFillColor(new Color("#ffffff"));
    const fg = new Path();
    fg.addRoundedRect(new Rect(0, 0, Math.max(H, Math.round(W * Math.min(1, pct))), H), H / 2, H / 2);
    ctx.addPath(fg);
    ctx.fillPath();
  }
  return ctx.getImage();
}

function drawRing(pct, text) {
  const S = 240, cx = S / 2, cy = S / 2, r = 92, lw = 14;
  const ctx = new DrawContext();
  ctx.size = new Size(S, S);
  ctx.opaque = false;
  ctx.respectScreenScale = true;
  ctx.setStrokeColor(new Color("#ffffff", 0.22));
  ctx.setLineWidth(lw);
  const tp = new Path();
  tp.addEllipse(new Rect(cx - r, cy - r, r * 2, r * 2));
  ctx.addPath(tp);
  ctx.strokePath();
  if (pct > 0) {
    ctx.setStrokeColor(new Color("#ffffff"));
    const p = new Path();
    const start = -Math.PI / 2;
    const end = start + Math.PI * 2 * Math.min(1, pct);
    const steps = Math.max(2, Math.round(120 * Math.min(1, pct)));
    for (let i = 0; i <= steps; i++) {
      const a = start + (end - start) * (i / steps);
      const x = cx + r * Math.cos(a), y = cy + r * Math.sin(a);
      if (i === 0) p.move(new Point(x, y)); else p.addLine(new Point(x, y));
    }
    ctx.addPath(p);
    ctx.strokePath();
  }
  ctx.setTextColor(new Color("#ffffff"));
  ctx.setFont(Font.boldSystemFont(46));
  ctx.drawTextInRect(text, new Rect(0, cy - 26, S, 52));
  return ctx.getImage();
}

async function getData() {
  const fm = FileManager.local();
  const path = fm.joinPath(fm.documentsDirectory(), "levels-cache.json");
  for (let i = 0; i < 2; i++) {
    try {
      const req = new Request(URL + "?t=" + Date.now());
      req.timeoutInterval = 15;
      const d = await req.loadJSON();
      if (d && d.today !== undefined) { fm.writeString(path, JSON.stringify(d)); return d; }
    } catch (e) {}
  }
  if (fm.fileExists(path)) return JSON.parse(fm.readString(path));
  throw new Error("no connection");
}

const w = new ListWidget();
try {
  const d = await getData();
  const todayPct = Math.min(1, (d.today || 0) / (d.target || 100));
  const levelPct = Math.min(1, (d.into || 0) / 10000);

  if (family === "accessoryCircular") {
    w.addImage(drawRing(todayPct, String(d.level || "0.00")));
  } else if (family === "accessoryRectangular") {
    const t1 = w.addText("Level " + String(d.level || "0.00"));
    t1.font = Font.semiboldSystemFont(11); t1.textColor = Color.white();
    w.addSpacer(2);
    w.addImage(bar(levelPct));
    w.addSpacer(5);
    const t2 = w.addText("Today " + String(d.today || 0) + "/" + String(d.target || 100));
    t2.font = Font.semiboldSystemFont(11); t2.textColor = Color.white();
    w.addSpacer(2);
    w.addImage(bar(todayPct));
  } else if (family === "accessoryInline") {
    const t = w.addText("Lv " + String(d.level || "0.00") + " · " + String(d.today || 0) + "/100");
    t.font = Font.regularSystemFont(13); t.textColor = Color.white();
  } else {
    w.backgroundColor = new Color("#1c1c1e");
    w.setPadding(10, 10, 10, 10);
    const row = w.addStack();
    row.layoutHorizontally();
    row.addSpacer();
    row.addImage(drawRing(todayPct, String(d.level || "0.00")));
    row.addSpacer();
    w.addSpacer(4);
    const lr = w.addStack();
    lr.layoutHorizontally();
    lr.addSpacer();
    const l = lr.addText("LEVEL");
    l.font = Font.semiboldSystemFont(11);
    l.textColor = new Color("#e8e5e2");
    lr.addSpacer();
  }
} catch (err) {
  const t = w.addText("Levels: no connection");
  t.font = Font.regularSystemFont(12);
  t.textColor = new Color("#e8e5e2");
}
w.refreshAfterDate = new Date(Date.now() + 5 * 60 * 1000);
Script.setWidget(w);
Script.complete();
`;
}

document.addEventListener('click', (ev) => {
    const el = ev.target.closest('[data-act]');
    if (el) { handleAct(el.dataset.act, el.dataset.id, el); return; }
    const tabBtn = ev.target.closest('.tab');
    if (tabBtn) switchTab(tabBtn.dataset.tab);
});

document.getElementById('todayDate').textContent = arDate(TODAY);
rerender();
pullReminders();
queueSync();
document.addEventListener('visibilitychange', () => { if (document.visibilityState === 'visible') { pullReminders(); queueSync(); } });

if ('serviceWorker' in navigator) {
    // Auto-reload once when a new service worker takes over, so updates
    // land without the user clearing anything.
    const hadController = !!navigator.serviceWorker.controller;
    let refreshing = false;
    navigator.serviceWorker.addEventListener('controllerchange', () => {
        if (!hadController || refreshing) return;
        refreshing = true;
        location.reload();
    });
    navigator.serviceWorker.register('sw.js').catch(() => {});
}
