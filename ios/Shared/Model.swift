import Foundation

// MARK: - Static config (mirrors the web app at user12336kk-del.github.io/levels)

enum Cfg {
    static let prayers = ["الفجر", "الظهر", "العصر", "المغرب", "العشاء"]
    static let arDays = ["الأحد", "الاثنين", "الثلاثاء", "الأربعاء", "الخميس", "الجمعة", "السبت"]
    static let arDaysShort = ["أحد", "اثنين", "ثلاثاء", "أربعاء", "خميس", "جمعة", "سبت"]
    static let arMonths = ["يناير", "فبراير", "مارس", "أبريل", "مايو", "يونيو",
                           "يوليو", "أغسطس", "سبتمبر", "أكتوبر", "نوفمبر", "ديسمبر"]
    /// JS weekday index (Sunday = 0) to training day.
    static let gymDay: [Int: String] = [6: "push", 1: "pull", 3: "legs"]
    static let dayName: [String: String] = ["push": "دفع", "pull": "سحب", "legs": "أرجل وكور"]

    // points: p = earned, n = penalty
    static let pPrayer = 2, nPrayer = 1
    static let pAzkarS = 3, nAzkarS = 2
    static let pAzkarM = 3, nAzkarM = 2
    static let pHadith = 2, nHadith = 1
    static let pWird = 2, nWird = 1
    static let pRawatib = 2, nRawatib = 1
    static let nNotToday = 40
    static let pWorkout = 14, nWorkout = 7
    static let pWalkGym = 6, nWalkGym = 3
    static let pWalkRest = 20, nWalkRest = 10
    static let pCal = 8, nCal = 4
    static let pPro = 8, nPro = 4
    static let pWeight = 4, nWeight = 2
    static let pEn = 10, nEn = 5
    static let pDe = 10, nDe = 5
    static let pPj = 20, nPj = 10
}

struct ExDef: Identifiable {
    let id: String
    let name: String
    let en: String
    let sets: Int
    let lo: Double
    let hi: Double
    let step: Double
    let isSec: Bool

    init(_ id: String, _ name: String, _ en: String, _ sets: Int, _ lo: Double, _ hi: Double, _ step: Double, sec: Bool = false) {
        self.id = id; self.name = name; self.en = en; self.sets = sets
        self.lo = lo; self.hi = hi; self.step = step; self.isSec = sec
    }
}

enum Plan {
    static let push: [ExDef] = [
        ExDef("bench", "بنش برس بالبار", "Bench Press", 3, 8, 12, 2.5),
        ExDef("ohp", "ضغط كتف بالدمبل جالس", "Seated Dumbbell Shoulder Press", 3, 8, 12, 2.5),
        ExDef("incline", "ضغط مائل بالدمبل", "Incline Dumbbell Press", 3, 8, 12, 2.5),
        ExDef("fly", "تفتيح بالكيبل أو الفراشة", "Cable Fly / Pec Deck", 3, 10, 15, 2.5),
        ExDef("pushdown", "تراي بالكيبل", "Cable Pushdown", 3, 10, 15, 2.5),
        ExDef("lateral", "رفرفة جانبي بالدمبل", "Lateral Raise", 3, 12, 15, 2.5)
    ]
    static let pull: [ExDef] = [
        ExDef("pulldown", "سحب عالي أمامي", "Lat Pulldown", 3, 8, 12, 2.5),
        ExDef("cablerow", "سحب كيبل جالس", "Seated Cable Row", 3, 8, 12, 2.5),
        ExDef("dbrow", "سحب دمبل بيد واحدة", "One-arm Dumbbell Row", 3, 8, 12, 2.5),
        ExDef("facepull", "فيس بول بالكيبل", "Face Pull", 3, 12, 15, 2.5),
        ExDef("curl", "بايسبس بالبار أو الدمبل", "Biceps Curl", 3, 10, 12, 2.5)
    ]
    static let legs: [ExDef] = [
        ExDef("legpress", "ليج برس", "Leg Press", 3, 10, 12, 5),
        ExDef("rdl", "ديدلفت روماني بالدمبل", "Romanian Deadlift", 3, 8, 12, 5),
        ExDef("legcurl", "ليج كيرل بالماكينة", "Leg Curl", 3, 10, 12, 2.5),
        ExDef("calf", "سمانة واقف", "Standing Calf Raise", 4, 12, 15, 5),
        ExDef("plank", "بلانك", "Plank", 3, 30, 60, 0, sec: true)
    ]
    static func day(_ key: String) -> [ExDef] {
        switch key {
        case "push": return push
        case "pull": return pull
        case "legs": return legs
        default: return []
        }
    }
}

// MARK: - Dates

enum Dates {
    static var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone.current
        c.locale = Locale(identifier: "en_US_POSIX")
        return c
    }
    private static let dayFmt: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        f.timeZone = TimeZone.current
        return f
    }()
    static func dayId(_ d: Date) -> String { dayFmt.string(from: d) }
    static func date(_ id: String) -> Date? { dayFmt.date(from: id) }
    /// Sunday = 0, matching JavaScript's getDay().
    static func weekdayJS(_ d: Date) -> Int { cal.component(.weekday, from: d) - 1 }
    static func add(_ d: Date, _ n: Int) -> Date { cal.date(byAdding: .day, value: n, to: d) ?? d }
    static func startOfDay(_ d: Date) -> Date { cal.startOfDay(for: d) }
    static func arDate(_ d: Date) -> String {
        let w = weekdayJS(d)
        return Cfg.arDays[w] + " " + String(cal.component(.day, from: d)) + " " + Cfg.arMonths[cal.component(.month, from: d) - 1]
    }
    static func arShort(_ d: Date) -> String {
        return String(cal.component(.day, from: d)) + " " + Cfg.arMonths[cal.component(.month, from: d) - 1]
    }
    static func hhmm(_ d: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "ar_EG")
        f.dateFormat = "h:mm a"
        return f.string(from: d)
    }
}

// MARK: - Data

struct Profile: Codable {
    var start: String = ""
    var calT: Double = 2550
    var proT: Double = 60
    var enT: Double = 30
    var deT: Double = 30
    var pjT: Double = 60
    var w0: Double = 74
    var h: Double = 178
    init() {}
}

struct ExLog: Codable {
    var kg: Double = 0
    var sets: [Double] = []
    init() {}
    init(kg: Double, sets: [Double]) { self.kg = kg; self.sets = sets }
    var complete: Bool { !sets.isEmpty && sets.allSatisfy { $0 > 0 } }
}

struct Workout: Codable {
    var day: String = "push"
    var ex: [String: ExLog] = [:]
    init() {}
    init(day: String, ex: [String: ExLog]) { self.day = day; self.ex = ex }
}

struct DayLog: Codable {
    var pr: [Bool] = [false, false, false, false, false]
    var azkarS: Bool = false
    var azkarM: Bool = false
    var hadith: Bool = false
    var wird: Bool = false
    var rawatib: Bool = false
    var notToday: Bool = false
    var walk: Double = 0
    var cal: Double = 0
    var pro: Double = 0
    var weight: Double = 0
    var en: Double = 0
    var de: Double = 0
    var pj: Double = 0
    var workout: Workout? = nil

    init() {}

    // Tolerant decoding: a key added or missing in an older file never wipes the log.
    enum CodingKeys: String, CodingKey {
        case pr, azkarS, azkarM, hadith, wird, rawatib, notToday
        case walk, cal, pro, weight, en, de, pj, workout
    }
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        pr = (try? c.decodeIfPresent([Bool].self, forKey: .pr)) ?? [false, false, false, false, false]
        if pr.count < 5 { pr += Array(repeating: false, count: 5 - pr.count) }
        azkarS = (try? c.decodeIfPresent(Bool.self, forKey: .azkarS)) ?? false
        azkarM = (try? c.decodeIfPresent(Bool.self, forKey: .azkarM)) ?? false
        hadith = (try? c.decodeIfPresent(Bool.self, forKey: .hadith)) ?? false
        wird = (try? c.decodeIfPresent(Bool.self, forKey: .wird)) ?? false
        rawatib = (try? c.decodeIfPresent(Bool.self, forKey: .rawatib)) ?? false
        notToday = (try? c.decodeIfPresent(Bool.self, forKey: .notToday)) ?? false
        walk = (try? c.decodeIfPresent(Double.self, forKey: .walk)) ?? 0
        cal = (try? c.decodeIfPresent(Double.self, forKey: .cal)) ?? 0
        pro = (try? c.decodeIfPresent(Double.self, forKey: .pro)) ?? 0
        weight = (try? c.decodeIfPresent(Double.self, forKey: .weight)) ?? 0
        en = (try? c.decodeIfPresent(Double.self, forKey: .en)) ?? 0
        de = (try? c.decodeIfPresent(Double.self, forKey: .de)) ?? 0
        pj = (try? c.decodeIfPresent(Double.self, forKey: .pj)) ?? 0
        workout = try? c.decodeIfPresent(Workout.self, forKey: .workout)
    }
}

/// Progressive overload state per exercise.
struct GymState: Codable {
    var kg: Double = 0
    var rep: Double = 0
    init() {}
}

struct SyncCfg: Codable {
    var token: String = ""
    var gistId: String = ""
    var rawUrl: String = ""
    var lastSync: String = ""
    var lastError: String = ""
    init() {}
}

struct Doc: Codable {
    var profile = Profile()
    var days: [String: DayLog] = [:]
    var gym: [String: GymState] = [:]
    var sync = SyncCfg()
    init() {}
}

// MARK: - Scoring (ported line for line from app.js)

struct DayScore {
    var net = 0
    var earned = 0
    var pen = 0
    var religion = 0
    var sports = 0
    var health = 0
    var culture = 0
    var career = 0
}

enum Scoring {

    static func workoutFraction(_ log: DayLog?, _ day: String) -> Double {
        let defs = Plan.day(day)
        guard !defs.isEmpty, let wk = log?.workout else { return 0 }
        var done = 0
        for def in defs {
            if let e = wk.ex[def.id], e.complete { done += 1 }
        }
        return Double(done) / Double(defs.count)
    }

    static func scoreDay(_ log: DayLog?, _ date: Date, today: Date, profile: Profile) -> DayScore {
        let l = log ?? DayLog()
        let did = Dates.dayId(date)
        let ended = did < Dates.dayId(today) && !profile.start.isEmpty && did >= profile.start
        let gymKey = Cfg.gymDay[Dates.weekdayJS(date)]

        var s = DayScore()
        var pen = 0

        for i in 0..<5 {
            if i < l.pr.count && l.pr[i] { s.religion += Cfg.pPrayer } else if ended { pen += Cfg.nPrayer }
        }
        if l.azkarS { s.religion += Cfg.pAzkarS } else if ended { pen += Cfg.nAzkarS }
        if l.azkarM { s.religion += Cfg.pAzkarM } else if ended { pen += Cfg.nAzkarM }
        if l.hadith { s.religion += Cfg.pHadith } else if ended { pen += Cfg.nHadith }
        if l.wird { s.religion += Cfg.pWird } else if ended { pen += Cfg.nWird }
        if l.rawatib { s.religion += Cfg.pRawatib } else if ended { pen += Cfg.nRawatib }

        if let gk = gymKey {
            let frac = workoutFraction(l, gk)
            s.sports += Int((Double(Cfg.pWorkout) * frac).rounded())
            if ended && frac == 0 { pen += Cfg.nWorkout }
            if l.walk >= 30 { s.sports += Cfg.pWalkGym } else if ended { pen += Cfg.nWalkGym }
        } else {
            let frac: Double = l.workout != nil ? workoutFraction(l, l.workout!.day) : 0
            if l.walk >= 45 { s.sports += Cfg.pWalkRest }
            else if frac > 0 { s.sports += Int((Double(Cfg.pWalkRest) * frac).rounded()) }
            if ended && l.walk < 45 && frac == 0 { pen += Cfg.nWalkRest }
        }

        if l.cal > 0 && l.cal <= profile.calT * 1.1 { s.health += Cfg.pCal } else if ended { pen += Cfg.nCal }
        if l.pro >= profile.proT { s.health += Cfg.pPro } else if ended { pen += Cfg.nPro }
        if l.weight > 0 { s.health += Cfg.pWeight } else if ended { pen += Cfg.nWeight }

        if l.en >= profile.enT { s.culture += Cfg.pEn } else if ended { pen += Cfg.nEn }
        if l.de >= profile.deT { s.culture += Cfg.pDe } else if ended { pen += Cfg.nDe }

        if l.pj >= profile.pjT { s.career += Cfg.pPj }
        else if l.pj >= profile.pjT / 2 { s.career += Cfg.pPj / 2 }
        if ended && l.pj < profile.pjT / 2 { pen += Cfg.nPj }

        if !l.notToday && ended { pen += Cfg.nNotToday }

        s.earned = s.religion + s.sports + s.health + s.culture + s.career
        s.pen = pen
        s.net = s.earned - pen
        return s
    }

    struct Level {
        var total: Double = 0
        var display: String = "0.00"
        var into: Double = 0
        var pct: Double = 0
        var whole: Double = 0
    }

    static func levelOf(_ totalRaw: Double) -> Level {
        let total = max(0, totalRaw)
        let whole = (total / 10000).rounded(.down)
        let into = total - whole * 10000
        return Level(total: total, display: String(format: "%.2f", total / 10000), into: into, pct: into / 10000, whole: whole)
    }

    static func totalNet(_ doc: Doc, today: Date) -> Double {
        var total = 0.0
        let startId = doc.profile.start.isEmpty ? Dates.dayId(today) : doc.profile.start
        for i in 0..<400 {
            let d = Dates.add(today, -i)
            if Dates.dayId(d) < startId { break }
            total += Double(scoreDay(doc.days[Dates.dayId(d)], d, today: today, profile: doc.profile).net)
        }
        return total
    }

    static func streak(_ doc: Doc, today: Date) -> Int {
        var n = 0
        for i in 1...60 {
            let d = Dates.add(today, -i)
            if !doc.profile.start.isEmpty && Dates.dayId(d) < doc.profile.start { break }
            if scoreDay(doc.days[Dates.dayId(d)], d, today: today, profile: doc.profile).net >= 80 { n += 1 } else { break }
        }
        return n
    }

    struct WeekSummary {
        var net = 0, earned = 0, pen = 0
        var tiles: [(label: String, value: Int)] = []
    }

    static func week(_ doc: Doc, today: Date) -> WeekSummary {
        var w = WeekSummary()
        for i in stride(from: 6, through: 0, by: -1) {
            let d = Dates.add(today, -i)
            let s = scoreDay(doc.days[Dates.dayId(d)], d, today: today, profile: doc.profile)
            w.net += s.net; w.earned += s.earned; w.pen += s.pen
            w.tiles.append((Cfg.arDaysShort[Dates.weekdayJS(d)], s.earned))
        }
        return w
    }

    static func weekNumber(_ date: Date, start: String) -> Int {
        guard !start.isEmpty, let s = Dates.date(start) else { return 1 }
        let ms = Dates.startOfDay(date).timeIntervalSince(s)
        return max(1, Int(ms / 86400 / 7) + 1)
    }

    static func isDeload(_ date: Date, start: String) -> Bool {
        let w = weekNumber(date, start: start)
        return w >= 5 && w % 5 == 0
    }

    // MARK: gist payload (the Scriptable widgets read this shape)

    struct RemTask: Codable { var id: String; var t: String; var done: Bool }
    struct HistRow: Codable { var t: String; var c: String; var days: String }
    struct Hist: Codable { var rows: [HistRow] }

    struct Payload: Codable {
        var app = "Levels"
        var date: String
        var today: Int
        var target = 100
        var level: String
        var into: Double
        var weekNet: Int
        var streak: Int
        var dayId: String
        var tasks: [RemTask]
        var hist: Hist
        var updatedAt: String
    }

    static func remTasks(_ doc: Doc, today: Date) -> [RemTask] {
        let l = doc.days[Dates.dayId(today)] ?? DayLog()
        let gymKey = Cfg.gymDay[Dates.weekdayJS(today)]
        let walkT: Double = gymKey != nil ? 30 : 45
        var items: [RemTask] = []
        for (i, p) in Cfg.prayers.enumerated() {
            items.append(RemTask(id: "pr\(i)", t: p, done: i < l.pr.count && l.pr[i]))
        }
        items.append(RemTask(id: "as", t: "أذكار الصباح", done: l.azkarS))
        items.append(RemTask(id: "am", t: "أذكار المساء", done: l.azkarM))
        items.append(RemTask(id: "ha", t: "حديث اليوم", done: l.hadith))
        items.append(RemTask(id: "wi", t: "الورد", done: l.wird))
        items.append(RemTask(id: "sr", t: "السنن الرواتب", done: l.rawatib))
        items.append(RemTask(id: "nt", t: "not today", done: l.notToday))
        if let gk = gymKey {
            items.append(RemTask(id: "gym", t: "تمرين الجيم (سجّله من تطبيق Levels)", done: workoutFraction(l, gk) >= 1))
        }
        items.append(RemTask(id: "walk", t: "مشي \(Int(walkT)) دقيقة", done: l.walk >= walkT))
        items.append(RemTask(id: "en", t: "إنجليزي \(Int(doc.profile.enT)) دقيقة", done: l.en >= doc.profile.enT))
        items.append(RemTask(id: "de", t: "ألماني \(Int(doc.profile.deT)) دقيقة", done: l.de >= doc.profile.deT))
        return items
    }

    static func hist(_ doc: Doc, today: Date) -> [HistRow] {
        var religion = ""
        var walk = ""
        var culture = ""
        for i in stride(from: 27, through: 0, by: -1) {
            let d = Dates.add(today, -i)
            let l = doc.days[Dates.dayId(d)] ?? DayLog()
            let s = scoreDay(l, d, today: today, profile: doc.profile)
            let walkT: Double = Cfg.gymDay[Dates.weekdayJS(d)] != nil ? 30 : 45
            religion += s.religion >= 20 ? "1" : "0"
            walk += l.walk >= walkT ? "1" : "0"
            culture += s.culture >= 20 ? "1" : "0"
        }
        return [
            HistRow(t: "Religion", c: "#32d669", days: religion),
            HistRow(t: "Walk", c: "#0a84ff", days: walk),
            HistRow(t: "Culture", c: "#ff9f0a", days: culture)
        ]
    }

    static func payload(_ doc: Doc, today: Date) -> Payload {
        let todayScore = scoreDay(doc.days[Dates.dayId(today)], today, today: today, profile: doc.profile)
        let lvl = levelOf(totalNet(doc, today: today))
        let wk = week(doc, today: today)
        let iso = ISO8601DateFormatter().string(from: Date())
        return Payload(date: Dates.arDate(today),
                       today: todayScore.earned,
                       level: lvl.display,
                       into: lvl.into,
                       weekNet: wk.net,
                       streak: streak(doc, today: today),
                       dayId: Dates.dayId(today),
                       tasks: remTasks(doc, today: today),
                       hist: Hist(rows: hist(doc, today: today)),
                       updatedAt: iso)
    }
}

// MARK: - Shared container (only if the sideloader provisions an app group)

enum SharedStore {
    static var groupId: String {
        for b in [Bundle.main, containingAppBundle].compactMap({ $0 }) {
            if let ids = b.object(forInfoDictionaryKey: "ALTAppGroups") as? [String], let g = ids.first {
                return g
            }
        }
        return "group.com.user12336kk.levels"
    }

    static var containingAppBundle: Bundle? {
        let url = Bundle.main.bundleURL.deletingLastPathComponent().deletingLastPathComponent()
        return Bundle(url: url)
    }

    static var defaults: UserDefaults? { UserDefaults(suiteName: groupId) }
}

/// Where the widget finds the gist it should read.
enum WidgetSource {
    static func url() -> URL? {
        if let shared = SharedStore.defaults?.string(forKey: "levels.gistURL"),
           let u = URL(string: shared.trimmingCharacters(in: .whitespacesAndNewlines)), u.scheme != nil {
            return u
        }
        for b in [Bundle.main, SharedStore.containingAppBundle].compactMap({ $0 }) {
            if let s = b.object(forInfoDictionaryKey: "LevelsGistURL") as? String {
                let t = s.trimmingCharacters(in: .whitespacesAndNewlines)
                if !t.isEmpty, let u = URL(string: t) { return u }
            }
        }
        return nil
    }
}
