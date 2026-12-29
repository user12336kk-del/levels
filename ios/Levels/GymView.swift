import SwiftUI

struct GymView: View {
    @EnvironmentObject var store: Store

    @State private var picked = ""
    @State private var draft: [String: ExLog] = [:]
    @State private var loadedDay = ""
    @State private var expanded: String?

    private var today: Date { store.today }
    private var scheduled: String? { Cfg.gymDay[Dates.weekdayJS(today)] }
    private var dayKey: String {
        if let s = scheduled { return s }
        return picked.isEmpty ? "push" : picked
    }
    private var defs: [ExDef] { Plan.day(dayKey) }
    private var deload: Bool { Scoring.isDeload(today, start: store.doc.profile.start) }
    private var savedWorkout: Workout? {
        guard let w = store.doc.days[store.todayId]?.workout, w.day == dayKey else { return nil }
        return w
    }
    private var doneCount: Int { defs.filter { draft[$0.id]?.complete == true }.count }
    private var minutes: Int { max(15, defs.count * 3 * 3) }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                VStack(spacing: 12) {
                    header
                    weekStrip
                    upNext(proxy: proxy)
                    dayChips
                    sectionHead.id("list")
                    exerciseList
                    saveButton
                    if !store.lastNotes.isEmpty { notesCard }
                    Color.clear.frame(height: 96)
                }
                .padding(.horizontal, 16)
                .padding(.top, 4)
            }
        }
        .background(Theme.bg.ignoresSafeArea())
        .onAppear { loadDraftIfNeeded() }
        .onChange(of: dayKey) { _ in loadDraft() }
    }

    private var header: some View {
        HStack {
            Text("الجيم").font(.system(size: 26, weight: .bold)).foregroundColor(.white)
            Spacer()
            circleButton("magnifyingglass")
            circleButton("line.3.horizontal.decrease")
        }
    }

    private func circleButton(_ symbol: String) -> some View {
        Image(systemName: symbol)
            .font(.system(size: 14, weight: .medium))
            .frame(width: 36, height: 36)
            .background(Circle().fill(Theme.pill))
            .foregroundColor(.white)
    }

    private var weekStrip: some View {
        HStack(spacing: 6) {
            ForEach(0..<7, id: \.self) { i in
                let d = Dates.add(today, i - 3)
                let isToday = Dates.dayId(d) == Dates.dayId(today)
                VStack(spacing: 1) {
                    Text(Cfg.arDaysShort[Dates.weekdayJS(d)])
                        .font(.system(size: 9))
                        .foregroundColor(isToday ? Theme.onLight : Theme.ink3)
                    Text("\(Dates.cal.component(.day, from: d))")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(isToday ? Theme.onLight : .white)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 7)
                .background(Capsule().fill(isToday ? Color.white : Theme.row))
            }
        }
    }

    private func upNext(proxy: ScrollViewProxy) -> some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                Text("أسبوع \(Scoring.weekNumber(today, start: store.doc.profile.start)) من 8")
                    .font(.system(size: 9.5))
                    .foregroundColor(.white)
                    .padding(.horizontal, 9).padding(.vertical, 4)
                    .background(Capsule().fill(Theme.pillStrong))
            }
            DotNumber(text: "\(minutes)", dot: 5, gap: 2.3)
                .padding(.top, 4)
            Text("دقيقة تمرين").font(.system(size: 10)).foregroundColor(Color.white.opacity(0.75))
            Text("يوم \(Cfg.dayName[dayKey] ?? "") · \(defs.first?.name ?? "")")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.white)
                .padding(.top, 3)
            Text("\(defs.count) تمارين · \(deload ? "نص المجموعات (تخفيف)" : "3 مجموعات")")
                .font(.system(size: 10))
                .foregroundColor(Color.white.opacity(0.72))
                .padding(.top, 2)

            Button {
                withAnimation { proxy.scrollTo("list", anchor: .top) }
            } label: {
                HStack(spacing: 7) {
                    Image(systemName: "play.fill").font(.system(size: 9))
                    Text("ابدأ التمرين").font(.system(size: 12.5, weight: .semibold))
                }
                .foregroundColor(Theme.onLight)
                .frame(maxWidth: .infinity)
                .frame(height: 40)
                .background(Capsule().fill(Color.white))
            }
            .buttonStyle(.plain)
            .padding(.top, 12)
        }
        .padding(13)
        .background(RoundedRectangle(cornerRadius: Theme.rCard, style: .continuous).fill(Theme.grad(Theme.nextCard)))
    }

    private var dayChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 7) {
                ForEach(["push", "pull", "legs"], id: \.self) { k in
                    Chip(title: Cfg.dayName[k] ?? k, on: dayKey == k) {
                        picked = k
                        expanded = nil
                    }
                }
            }
            .padding(.vertical, 2)
        }
        .opacity(scheduled == nil ? 1 : 0.55)
    }

    private var sectionHead: some View {
        HStack {
            Text("تمرين النهاردة").font(.system(size: 14, weight: .semibold)).foregroundColor(.white)
            Spacer()
            Text("\(doneCount) من \(defs.count)").font(.system(size: 11)).foregroundColor(Theme.accent)
        }
    }

    private var exerciseList: some View {
        VStack(spacing: 7) {
            ForEach(defs) { def in
                VStack(spacing: 6) {
                    exerciseRow(def)
                    if expanded == def.id { editor(def) }
                }
            }
        }
    }

    private func exerciseRow(_ def: ExDef) -> some View {
        let e = draft[def.id]
        let saved = savedWorkout?.ex[def.id]?.complete == true
        return Button {
            expanded = (expanded == def.id) ? nil : def.id
        } label: {
            HStack(spacing: 11) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(Theme.grad(Theme.sport))
                    Image(systemName: "dumbbell.fill")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white)
                }
                .frame(width: 34, height: 34)

                VStack(alignment: .leading, spacing: 1) {
                    Text(def.name)
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                    Text("\(def.sets) × \(store.fmt(def.lo))–\(store.fmt(def.hi))\(def.isSec ? " ثانية" : "")\(e.map { " · \(store.fmt($0.kg)) كجم" } ?? "")")
                        .font(.system(size: 10))
                        .foregroundColor(Theme.ink3)
                        .lineLimit(1)
                }
                Spacer(minLength: 4)
                if saved {
                    ZStack {
                        Circle().fill(Theme.good.opacity(0.16))
                        Image(systemName: "checkmark")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(Theme.good)
                    }
                    .frame(width: 26, height: 26)
                } else {
                    Text("\(e?.sets.count ?? def.sets) مجموعات")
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

    private func editor(_ def: ExDef) -> some View {
        VStack(spacing: 6) {
            if !def.isSec {
                HStack {
                    Text("الوزن").font(.system(size: 11)).foregroundColor(Theme.ink2)
                    Spacer()
                    NumStepper(value: kgBinding(def.id), step: def.step, unit: "كجم", decimals: def.step < 1 ? 1 : 0)
                }
            }
            ForEach(0..<setCount(def), id: \.self) { i in
                HStack {
                    Text("مجموعة \(i + 1)").font(.system(size: 11)).foregroundColor(Theme.ink2)
                    Spacer()
                    NumStepper(value: setBinding(def.id, i), step: 1, unit: def.isSec ? "ثانية" : "عدة")
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color.white.opacity(0.04)))
    }

    private var saveButton: some View {
        Button {
            store.saveWorkout(dayKey, draft)
            expanded = nil
        } label: {
            Text("احفظ التمرين (\(doneCount) من \(defs.count))")
                .font(.system(size: 13.5, weight: .semibold))
                .foregroundColor(Theme.onLight)
                .frame(maxWidth: .infinity)
                .frame(height: 44)
                .background(Capsule().fill(Color.white))
        }
        .buttonStyle(.plain)
        .padding(.top, 4)
    }

    private var notesCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("اتحفظ — أهداف المرة الجاية")
                .font(.system(size: 12, weight: .semibold)).foregroundColor(.white)
            ForEach(store.lastNotes, id: \.self) { n in
                Text("• \(n)").font(.system(size: 11)).foregroundColor(Theme.ink2)
            }
        }
        .padding(13)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: Theme.rCard, style: .continuous).fill(Theme.row))
    }

    // MARK: draft

    private func setCount(_ def: ExDef) -> Int { draft[def.id]?.sets.count ?? def.sets }

    private func loadDraftIfNeeded() {
        if loadedDay != dayKey { loadDraft() }
    }

    private func loadDraft() {
        var d: [String: ExLog] = [:]
        for def in defs { d[def.id] = store.exValue(dayKey, def.id) }
        draft = d
        loadedDay = dayKey
    }

    private func kgBinding(_ id: String) -> Binding<Double> {
        Binding(get: { draft[id]?.kg ?? 0 },
                set: { v in
                    var e = draft[id] ?? ExLog()
                    e.kg = v
                    draft[id] = e
                })
    }

    private func setBinding(_ id: String, _ idx: Int) -> Binding<Double> {
        Binding(get: {
                    guard let e = draft[id], idx < e.sets.count else { return 0 }
                    return e.sets[idx]
                },
                set: { v in
                    guard var e = draft[id], idx < e.sets.count else { return }
                    e.sets[idx] = v
                    draft[id] = e
                })
    }
}
