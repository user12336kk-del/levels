import SwiftUI

struct GymView: View {
    @EnvironmentObject var store: Store
    @State private var picked = ""
    @State private var draft: [String: ExLog] = [:]
    @State private var loadedDay = ""

    private var scheduled: String? { Cfg.gymDay[Dates.weekdayJS(store.today)] }
    private var dayKey: String {
        if let s = scheduled { return s }
        return picked.isEmpty ? "push" : picked
    }
    private var defs: [ExDef] { Plan.day(dayKey) }
    private var deload: Bool { Scoring.isDeload(store.today, start: store.doc.profile.start) }
    private var doneCount: Int { defs.filter { draft[$0.id]?.complete == true }.count }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                if deload {
                    Callout(title: "أسبوع تخفيف",
                            text: "الأسبوع \(Scoring.weekNumber(store.today, start: store.doc.profile.start)) أسبوع تخفيف: نص عدد المجموعات بنفس الأوزان.",
                            warn: true)
                }

                Card {
                    SectionHead(title: "البرنامج الأسبوعي")
                    planRow("السبت — دفع", "صدر، كتف، تراي")
                    planRow("الاثنين — سحب", "ظهر، بايسبس")
                    planRow("الأربعاء — أرجل وكور", "أرجل، سمانة، بلانك")
                    planRow("باقي الأيام", "راحة + مشي من 30 لـ 45 دقيقة")
                }

                Card {
                    SectionHead(title: scheduled != nil ? "تمرين النهاردة: يوم \(Cfg.dayName[dayKey] ?? "")" : "النهاردة راحة")
                    if scheduled == nil {
                        Text("مفيش تمرين مجدول النهاردة. لو حابب تتمرن، اختار اليوم:")
                            .font(.system(size: 12))
                            .foregroundColor(Theme.ink3)
                        HStack(spacing: 6) {
                            ForEach(["push", "pull", "legs"], id: \.self) { k in
                                Chip(title: Cfg.dayName[k] ?? k, on: dayKey == k) { picked = k }
                            }
                        }
                    }

                    ForEach(defs) { def in
                        exerciseBlock(def)
                        Divider().background(Theme.lineSoft)
                    }

                    Button {
                        store.saveWorkout(dayKey, draft)
                    } label: {
                        Text("احفظ التمرين (\(doneCount) من \(defs.count))")
                            .font(.system(size: 14, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(RoundedRectangle(cornerRadius: 12).fill(doneCount > 0 ? Theme.acc : Color.white.opacity(0.06)))
                            .foregroundColor(doneCount > 0 ? Color(hex: 0x04170c) : Theme.ink3)
                    }
                    .buttonStyle(.plain)
                    .disabled(doneCount == 0)
                }

                if !store.lastNotes.isEmpty {
                    Card {
                        SectionHead(title: "اتحفظ — أهداف المرة الجاية")
                        ForEach(store.lastNotes, id: \.self) { n in
                            Text("• \(n)")
                                .font(.system(size: 12))
                                .foregroundColor(Theme.ink2)
                        }
                    }
                }

                Card {
                    SectionHead(title: "نظام التدرج")
                    Text("لو كملت هدفك في كل المجموعات، الهدف يزيد عدة المرة الجاية. لما توصل أعلى المدى، الوزن يزيد 2.5 كجم (5 كجم للأرجل) وترجع لأول المدى. كل خامس أسبوع تخفيف. التكنيك قبل الوزن، والبرنامج ده مش نصيحة طبية.")
                        .font(.system(size: 12))
                        .foregroundColor(Theme.ink2)
                }
                Spacer(minLength: 24)
            }
            .padding(.horizontal, 14)
            .padding(.top, 8)
        }
        .background(Theme.background)
        .onAppear { loadDraftIfNeeded() }
        .onChange(of: dayKey) { _ in loadDraft() }
    }

    private func planRow(_ name: String, _ detail: String) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 1) {
                Text(name).font(.system(size: 13, weight: .medium)).foregroundColor(Theme.ink)
                Text(detail).font(.system(size: 11)).foregroundColor(Theme.ink3)
            }
            Spacer()
        }
    }

    private func exerciseBlock(_ def: ExDef) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(def.name).font(.system(size: 13, weight: .medium)).foregroundColor(Theme.ink)
                    Text(def.en).font(.system(size: 10)).foregroundColor(Theme.ink3)
                }
                Spacer()
                Text("الهدف: \(def.sets) × \(store.fmt(def.lo))–\(store.fmt(def.hi)) \(def.isSec ? "ثانية" : "عدة")")
                    .font(.system(size: 10))
                    .foregroundColor(Theme.ink3)
            }
            if !def.isSec {
                HStack {
                    Text("الوزن").font(.system(size: 12)).foregroundColor(Theme.ink2)
                    NumStepper(value: kgBinding(def.id), step: def.step, unit: "كجم", decimals: def.step < 1 ? 1 : 0)
                    Spacer()
                }
            }
            ForEach(0..<setCount(def), id: \.self) { i in
                HStack {
                    Text("مجموعة \(i + 1)").font(.system(size: 12)).foregroundColor(Theme.ink2)
                    NumStepper(value: setBinding(def.id, i), step: 1, unit: def.isSec ? "ثانية" : "عدة")
                    Spacer()
                }
            }
        }
        .padding(.vertical, 4)
    }

    private func setCount(_ def: ExDef) -> Int {
        draft[def.id]?.sets.count ?? def.sets
    }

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
