import SwiftUI

struct TodayView: View {
    @EnvironmentObject var store: Store
    @Binding var tab: Int

    @State private var filter = "الكل"
    @State private var expanded: String?

    private var today: Date { store.today }
    private var log: DayLog { store.todayLog }
    private var score: DayScore { store.todayScore }
    private var wk: Scoring.WeekSummary { Scoring.week(store.doc, today: today) }
    private var lvl: Scoring.Level { Scoring.levelOf(Scoring.totalNet(store.doc, today: today)) }
    private var gymKey: String? { Cfg.gymDay[Dates.weekdayJS(today)] }

    private let filters = ["الكل", "دين", "رياضة", "صحة", "ثقافة", "شغل"]

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                VStack(spacing: 12) {
                    header
                    hero(proxy: proxy)
                    cardsRow
                    chips
                    sectionHead.id("tasks")
                    taskList
                    Color.clear.frame(height: 96)
                }
                .padding(.horizontal, 16)
                .padding(.top, 4)
            }
        }
        .background(Theme.bg.ignoresSafeArea())
    }

    private var header: some View {
        HStack(spacing: 10) {
            ZStack {
                Circle().fill(Theme.grad(Theme.hero))
                Text("ك").font(.system(size: 15, weight: .bold)).foregroundColor(.white)
            }
            .frame(width: 38, height: 38)

            VStack(alignment: .leading, spacing: 1) {
                Text(greeting).font(.system(size: 11)).foregroundColor(Theme.ink3)
                Text("كريم").font(.system(size: 15, weight: .semibold)).foregroundColor(Theme.ink)
            }
            Spacer()
            Button { tab = 3 } label: {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 15))
                    .frame(width: 36, height: 36)
                    .background(Circle().fill(Theme.pill))
                    .foregroundColor(.white)
            }
            .buttonStyle(.plain)
        }
    }

    private var greeting: String {
        let h = Calendar.current.component(.hour, from: Date())
        return h < 12 ? "صباح الخير" : "مساء الخير"
    }

    private func hero(proxy: ScrollViewProxy) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                pillTag("تقدم النهاردة", icon: "clock")
                Spacer()
                pillTag(Dates.arDate(today), icon: nil)
            }

            DotNumber(text: "\(score.earned)", dot: 5.2, gap: 2.4)
                .padding(.top, 8)

            HStack(spacing: 22) {
                stat("الأسبوع", "\(wk.net) من 700")
                stat("المستوى", lvl.display)
                stat("الخصومات", "\(score.pen)")
            }
            .padding(.top, 6)

            Button {
                withAnimation { proxy.scrollTo("tasks", anchor: .top) }
            } label: {
                HStack(spacing: 8) {
                    Text("افتح مهام النهاردة")
                        .font(.system(size: 13.5, weight: .semibold))
                        .foregroundColor(Theme.onLight)
                    ZStack {
                        Circle().fill(Theme.onLight)
                        Image(systemName: "chevron.left")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.white)
                    }
                    .frame(width: 22, height: 22)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 42)
                .background(Capsule().fill(Color.white))
            }
            .buttonStyle(.plain)
            .padding(.top, 12)

            tickStrip.padding(.top, 12)
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: Theme.rHero, style: .continuous).fill(Theme.grad(Theme.hero)))
        .overlay(
            RoundedRectangle(cornerRadius: Theme.rHero, style: .continuous)
                .stroke(Color.white.opacity(0.10), lineWidth: 1)
        )
    }

    private func pillTag(_ text: String, icon: String?) -> some View {
        HStack(spacing: 5) {
            if let icon = icon {
                Image(systemName: icon).font(.system(size: 9, weight: .semibold))
            }
            Text(text).font(.system(size: 10.5))
        }
        .foregroundColor(.white)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Capsule().fill(Theme.pillStrong))
    }

    private func stat(_ k: String, _ v: String) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(k).font(.system(size: 10)).foregroundColor(Color.white.opacity(0.62))
            Text(v).font(.system(size: 13, weight: .semibold)).foregroundColor(.white)
        }
    }

    private var tickStrip: some View {
        HStack(spacing: 3) {
            ForEach(0..<28, id: \.self) { i in
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color.white.opacity(tickOn(i) ? 0.95 : 0.25))
                    .frame(height: 12)
            }
        }
    }

    private func tickOn(_ i: Int) -> Bool {
        let d = Dates.add(today, -(27 - i))
        let s = Scoring.scoreDay(store.doc.days[Dates.dayId(d)], d, today: today, profile: store.doc.profile)
        return s.earned > 0
    }

    private var cardsRow: some View {
        HStack(spacing: 10) {
            smallCard(title: "تمرين", tag: "3 أيام / أسبوع", number: "\(gymDoneCount)",
                      label: "تمارين النهاردة", caption: gymKey.map { "يوم \(Cfg.dayName[$0] ?? "")" } ?? "يوم راحة",
                      cta: "افتح الجيم", colors: Theme.gymCard) { tab = 1 }

            smallCard(title: "ثقافة", tag: "30 + 30", number: "\(cultureLeft)",
                      label: "دقيقة لسه", caption: "إنجليزي وألماني",
                      cta: "سجّل", colors: Theme.cultureCard) { filter = "ثقافة" }
        }
    }

    private func smallCard(title: String, tag: String, number: String, label: String,
                           caption: String, cta: String, colors: [Color],
                           action: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(title)
                    .font(.system(size: 9.5))
                    .foregroundColor(.white)
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(Capsule().fill(Theme.pillStrong))
                Spacer(minLength: 4)
                Text(tag).font(.system(size: 9)).foregroundColor(Color.white.opacity(0.75))
            }
            DotNumber(text: number, dot: 4.2, gap: 2)
                .padding(.top, 10)
            Text(label).font(.system(size: 9.5)).foregroundColor(Color.white.opacity(0.72))
            Text(caption)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(.top, 8)
            Button(action: action) {
                HStack {
                    Text(cta).font(.system(size: 10.5))
                    Spacer()
                    ZStack {
                        Circle().fill(Color.white)
                        Image(systemName: "chevron.left")
                            .font(.system(size: 8, weight: .bold))
                            .foregroundColor(Theme.onLight)
                    }
                    .frame(width: 20, height: 20)
                }
                .foregroundColor(.white)
                .padding(.leading, 12).padding(.trailing, 6)
                .frame(height: 30)
                .background(Capsule().fill(Color.white.opacity(0.18)))
            }
            .buttonStyle(.plain)
            .padding(.top, 8)
        }
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: 132, alignment: .topLeading)
        .background(RoundedRectangle(cornerRadius: Theme.rCard, style: .continuous).fill(Theme.grad(colors)))
    }

    private var gymDoneCount: Int {
        guard let gk = gymKey, let w = log.workout, w.day == gk else { return 0 }
        return Plan.day(gk).filter { w.ex[$0.id]?.complete == true }.count
    }

    private var cultureLeft: Int {
        max(0, Int(store.doc.profile.enT - log.en) + Int(store.doc.profile.deT - log.de))
    }

    private var chips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 7) {
                ForEach(filters, id: \.self) { f in
                    Button { filter = f } label: {
                        Text(f)
                            .font(.system(size: 11.5, weight: filter == f ? .semibold : .regular))
                            .foregroundColor(filter == f ? Theme.onLight : Theme.ink2)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 7)
                            .background(Capsule().fill(filter == f ? Color.white : Theme.pill))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 2)
        }
        .padding(.top, 2)
    }

    private var sectionHead: some View {
        HStack {
            Text("مهام النهاردة").font(.system(size: 14, weight: .semibold)).foregroundColor(.white)
            Spacer()
            Text("\(doneCount) من \(items.count)")
                .font(.system(size: 11))
                .foregroundColor(Theme.accent)
        }
    }

    private var taskList: some View {
        VStack(spacing: 7) {
            ForEach(visibleItems) { item in
                VStack(spacing: 6) {
                    row(item)
                    if expanded == item.id, item.numeric {
                        stepper(for: item)
                    }
                }
            }
        }
    }

    private func row(_ item: TaskItem) -> some View {
        Button {
            if item.numeric {
                expanded = (expanded == item.id) ? nil : item.id
            } else {
                toggle(item)
            }
        } label: {
            HStack(spacing: 11) {
                ZStack {
                    RoundedRectangle(cornerRadius: Theme.rIcon, style: .continuous)
                        .fill(Theme.grad(item.tint))
                    Image(systemName: item.symbol)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.white)
                }
                .frame(width: 40, height: 40)

                VStack(alignment: .leading, spacing: 1) {
                    Text(item.title)
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                    Text(item.meta)
                        .font(.system(size: 10))
                        .foregroundColor(Theme.ink3)
                        .lineLimit(1)
                }
                Spacer(minLength: 4)
                if item.done {
                    ZStack {
                        Circle().fill(Theme.good.opacity(0.16))
                        Image(systemName: "checkmark")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(Theme.good)
                    }
                    .frame(width: 26, height: 26)
                } else {
                    Text(item.points)
                        .font(.system(size: 10))
                        .foregroundColor(Theme.ink2)
                        .padding(.horizontal, 9).padding(.vertical, 5)
                        .background(Capsule().fill(Theme.pill))
                }
            }
            .padding(.horizontal, 11)
            .padding(.vertical, 9)
            .background(RoundedRectangle(cornerRadius: Theme.rRow, style: .continuous).fill(Theme.row))
        }
        .buttonStyle(.plain)
    }

    private func stepper(for item: TaskItem) -> some View {
        HStack(spacing: 10) {
            Text(item.title).font(.system(size: 11)).foregroundColor(Theme.ink2)
            Spacer()
            NumStepper(value: numericBinding(item.id), step: item.step, unit: item.unit)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color.white.opacity(0.04)))
    }

    private struct TaskItem: Identifiable {
        let id: String
        let title: String
        let meta: String
        let area: String
        let symbol: String
        let tint: [Color]
        let done: Bool
        let points: String
        let numeric: Bool
        var step: Double = 5
        var unit: String = ""
    }

    private var items: [TaskItem] {
        var out: [TaskItem] = []
        for (i, p) in Cfg.prayers.enumerated() {
            let on = i < log.pr.count && log.pr[i]
            out.append(TaskItem(id: "pr\(i)", title: p, meta: "+\(Cfg.pPrayer) · خصم \(Cfg.nPrayer)",
                                area: "دين", symbol: "moon.stars.fill", tint: Theme.faith,
                                done: on, points: "+\(Cfg.pPrayer)", numeric: false))
        }
        out.append(TaskItem(id: "azkarS", title: "أذكار الصباح", meta: "+3 · خصم 2", area: "دين",
                            symbol: "sun.max.fill", tint: Theme.faith, done: log.azkarS, points: "+3", numeric: false))
        out.append(TaskItem(id: "azkarM", title: "أذكار المساء", meta: "+3 · خصم 2", area: "دين",
                            symbol: "moon.fill", tint: Theme.faith, done: log.azkarM, points: "+3", numeric: false))
        out.append(TaskItem(id: "hadith", title: "حديث اليوم", meta: "+2 · خصم 1", area: "دين",
                            symbol: "text.book.closed.fill", tint: Theme.faith, done: log.hadith, points: "+2", numeric: false))
        out.append(TaskItem(id: "wird", title: "الورد", meta: "+2 · خصم 1", area: "دين",
                            symbol: "book.fill", tint: Theme.faith, done: log.wird, points: "+2", numeric: false))
        out.append(TaskItem(id: "rawatib", title: "السنن الرواتب", meta: "+2 · خصم 1", area: "دين",
                            symbol: "sparkles", tint: Theme.faith, done: log.rawatib, points: "+2", numeric: false))
        out.append(TaskItem(id: "notToday", title: "not today", meta: "خصم 40 لو معلّمتهاش", area: "دين",
                            symbol: "checkmark.seal.fill", tint: Theme.faith, done: log.notToday, points: "—", numeric: false))
        out.append(TaskItem(id: "walk", title: "المشي", meta: "\(Int(log.walk)) دقيقة", area: "رياضة",
                            symbol: "figure.walk", tint: Theme.sport, done: log.walk >= (gymKey != nil ? 30 : 45),
                            points: "+\(gymKey != nil ? Cfg.pWalkGym : Cfg.pWalkRest)", numeric: true, step: 5, unit: "دقيقة"))
        out.append(TaskItem(id: "cal", title: "السعرات", meta: "الهدف \(Int(store.doc.profile.calT))", area: "صحة",
                            symbol: "flame.fill", tint: Theme.health, done: log.cal > 0 && log.cal <= store.doc.profile.calT * 1.1,
                            points: "+8", numeric: true, step: 50, unit: "كالوري"))
        out.append(TaskItem(id: "pro", title: "البروتين", meta: "الهدف \(Int(store.doc.profile.proT)) جم", area: "صحة",
                            symbol: "drop.fill", tint: Theme.health, done: log.pro >= store.doc.profile.proT,
                            points: "+8", numeric: true, step: 5, unit: "جم"))
        out.append(TaskItem(id: "weight", title: "سجّل وزنك", meta: log.weight > 0 ? "\(store.fmt(log.weight)) كجم" : "لسه", area: "صحة",
                            symbol: "scalemass.fill", tint: Theme.health, done: log.weight > 0,
                            points: "+4", numeric: true, step: 0.1, unit: "كجم"))
        out.append(TaskItem(id: "en", title: "إنجليزي", meta: "\(Int(log.en)) من \(Int(store.doc.profile.enT)) دقيقة", area: "ثقافة",
                            symbol: "textformat.abc", tint: Theme.culture, done: log.en >= store.doc.profile.enT,
                            points: "+10", numeric: true, step: 5, unit: "دقيقة"))
        out.append(TaskItem(id: "de", title: "ألماني", meta: "\(Int(log.de)) من \(Int(store.doc.profile.deT)) دقيقة", area: "ثقافة",
                            symbol: "character.book.closed.fill", tint: Theme.culture, done: log.de >= store.doc.profile.deT,
                            points: "+10", numeric: true, step: 5, unit: "دقيقة"))
        out.append(TaskItem(id: "pj", title: "مشروعك", meta: "\(Int(log.pj)) من \(Int(store.doc.profile.pjT)) دقيقة", area: "شغل",
                            symbol: "briefcase.fill", tint: Theme.career, done: log.pj >= store.doc.profile.pjT,
                            points: "+20", numeric: true, step: 5, unit: "دقيقة"))
        return out
    }

    private var visibleItems: [TaskItem] {
        filter == "الكل" ? items : items.filter { $0.area == filter }
    }

    private var doneCount: Int { items.filter { $0.done }.count }

    private func toggle(_ item: TaskItem) {
        switch item.id {
        case "notToday": store.update { $0.notToday.toggle() }
        case "azkarS": store.update { $0.azkarS.toggle() }
        case "azkarM": store.update { $0.azkarM.toggle() }
        case "hadith": store.update { $0.hadith.toggle() }
        case "wird": store.update { $0.wird.toggle() }
        case "rawatib": store.update { $0.rawatib.toggle() }
        default:
            if item.id.hasPrefix("pr"), let i = Int(item.id.dropFirst(2)) {
                store.update { l in
                    if l.pr.count < 5 { l.pr += Array(repeating: false, count: 5 - l.pr.count) }
                    l.pr[i].toggle()
                }
            }
        }
    }

    private func numericBinding(_ id: String) -> Binding<Double> {
        Binding(get: {
            switch id {
            case "walk": return log.walk
            case "cal": return log.cal
            case "pro": return log.pro
            case "weight": return log.weight > 0 ? log.weight : store.doc.profile.w0
            case "en": return log.en
            case "de": return log.de
            case "pj": return log.pj
            default: return 0
            }
        }, set: { v in
            store.update { l in
                switch id {
                case "walk": l.walk = v
                case "cal": l.cal = v
                case "pro": l.pro = v
                case "weight": l.weight = v
                case "en": l.en = v
                case "de": l.de = v
                case "pj": l.pj = v
                default: break
                }
            }
        })
    }
}
