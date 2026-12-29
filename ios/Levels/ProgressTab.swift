import SwiftUI

struct ProgressTab: View {
    @EnvironmentObject var store: Store

    private var today: Date { store.today }
    private var lvl: Scoring.Level { Scoring.levelOf(Scoring.totalNet(store.doc, today: today)) }
    private var wk: Scoring.WeekSummary { Scoring.week(store.doc, today: today) }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                levelCard
                weekCard
                weightsCard
                goalsCard
                syncCard
                widgetCard
                Spacer(minLength: 24)
            }
            .padding(.horizontal, 14)
            .padding(.top, 8)
        }
        .background(Theme.background)
    }

    private var levelCard: some View {
        Card {
            SectionHead(title: "مستواك")
            HStack(spacing: 16) {
                ZStack {
                    Ring(progress: lvl.pct, color: Theme.acc, lineWidth: 9)
                        .frame(width: 92, height: 92)
                    VStack(spacing: 0) {
                        Text(lvl.display)
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .foregroundColor(Theme.ink)
                        Text("المستوى")
                            .font(.system(size: 10))
                            .foregroundColor(Theme.ink3)
                    }
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text("مجموع النقاط: \(Int(lvl.total))")
                        .font(.system(size: 12))
                        .foregroundColor(Theme.ink2)
                    Text("كل 100 نقطة = 0.01 مستوى")
                        .font(.system(size: 11))
                        .foregroundColor(Theme.ink3)
                    if lvl.total == 0 {
                        Text("المستوى بيقف عند صفر ومش بينزل تحتيه.")
                            .font(.system(size: 11))
                            .foregroundColor(Theme.ink3)
                    }
                }
                Spacer(minLength: 0)
            }
        }
    }

    private var weekCard: some View {
        Card {
            SectionHead(title: "آخر 7 أيام")
            HStack(spacing: 6) {
                ForEach(Array(wk.tiles.enumerated()), id: \.offset) { _, tile in
                    VStack(spacing: 4) {
                        Text("\(tile.value)")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(tile.value >= 80 ? Theme.acc2 : Theme.ink2)
                        Text(tile.label)
                            .font(.system(size: 9))
                            .foregroundColor(Theme.ink3)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(RoundedRectangle(cornerRadius: 8).fill(Color.white.opacity(Double(max(0, min(100, tile.value))) / 100.0 * 0.16 + 0.02)))
                }
            }
            Text("الأسبوع: \(wk.net) من 700 بعد خصم \(wk.pen) نقطة.")
                .font(.system(size: 11))
                .foregroundColor(Theme.ink3)
        }
    }

    private var weightsCard: some View {
        Card {
            SectionHead(title: "الوزن")
            let entries = weightEntries()
            if entries.isEmpty {
                Text("لسه مسجلتش وزنك. سجّله من تبويب اليوم.")
                    .font(.system(size: 12))
                    .foregroundColor(Theme.ink3)
            } else {
                ForEach(entries, id: \.id) { e in
                    HStack {
                        Text(e.label).font(.system(size: 12)).foregroundColor(Theme.ink2)
                        Spacer()
                        Text("\(store.fmt(e.value)) كجم").font(.system(size: 12, weight: .semibold)).foregroundColor(Theme.ink)
                    }
                }
            }
        }
    }

    private var goalsCard: some View {
        Card {
            SectionHead(title: "أهدافك")
            goalRow("سعرات", binding: Binding(get: { store.doc.profile.calT },
                                          set: { store.doc.profile.calT = $0; store.save() }),
                    step: 50, unit: "كالوري")
            goalRow("بروتين", binding: Binding(get: { store.doc.profile.proT },
                                           set: { store.doc.profile.proT = $0; store.save() }),
                    step: 5, unit: "جم")
            goalRow("إنجليزي", binding: Binding(get: { store.doc.profile.enT },
                                            set: { store.doc.profile.enT = $0; store.save() }),
                    step: 5, unit: "دقيقة")
            goalRow("ألماني", binding: Binding(get: { store.doc.profile.deT },
                                           set: { store.doc.profile.deT = $0; store.save() }),
                    step: 5, unit: "دقيقة")
            goalRow("مشروعك", binding: Binding(get: { store.doc.profile.pjT },
                                           set: { store.doc.profile.pjT = $0; store.save() }),
                    step: 5, unit: "دقيقة")
            goalRow("وزن البداية", binding: Binding(get: { store.doc.profile.w0 },
                                               set: { store.doc.profile.w0 = $0; store.save() }),
                    step: 0.5, unit: "كجم", decimals: 1)
        }
    }

    private var syncCard: some View {
        Card {
            SectionHead(title: "مزامنة الويدجت")
            Text("التوكن ده صلاحية gist بس، وبيتحفظ على جهازك. الويدجت بيقرا نفس الملف اللي بيستخدمه سكريبت Scriptable.")
                .font(.system(size: 11))
                .foregroundColor(Theme.ink3)
            SecureField("ghp_...", text: Binding(get: { store.doc.sync.token },
                                                 set: { store.doc.sync.token = $0; store.save() }))
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled(true)
                .font(.system(size: 13))
                .padding(10)
                .background(RoundedRectangle(cornerRadius: 10).fill(Color.white.opacity(0.04)))
                .foregroundColor(Theme.ink)
            if !store.doc.sync.rawUrl.isEmpty {
                Text(store.doc.sync.rawUrl)
                    .font(.system(size: 10))
                    .foregroundColor(Theme.ink3)
                    .lineLimit(2)
                    .truncationMode(.middle)
            }
            HStack {
                Button {
                    SyncService.shared.push(store: store)
                } label: {
                    Text(store.syncBusy ? "بيزامن..." : "زامن دلوقتي")
                        .font(.system(size: 13, weight: .semibold))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(RoundedRectangle(cornerRadius: 10).fill(Theme.accSoft))
                        .foregroundColor(Theme.acc2)
                }
                .buttonStyle(.plain)
                Spacer()
                Text(store.syncNote)
                    .font(.system(size: 11))
                    .foregroundColor(store.syncNote.hasPrefix("خطأ") ? Theme.bad : Theme.ink3)
            }
        }
    }

    private var widgetCard: some View {
        Card {
            SectionHead(title: "الويدجت")
            if let u = WidgetSource.url() {
                Text("الويدجت بيقرا من: \(u.absoluteString)")
                    .font(.system(size: 11))
                    .foregroundColor(Theme.ink3)
                    .lineLimit(3)
            } else {
                Callout(title: "الويدجت محتاج رابط",
                        text: "الويدجت لسه مش عارف يقرا منين. اعمل مزامنة مرة من هنا، ولو لسه فاضي يبقى الرابط لازم يتحط وقت البناء.",
                        warn: true)
            }
            Text("الويدجت مش بياخد البيانات من التطبيق مباشرة، بيقراها من المزامنة. يعني بعد أي تعديل، سيبه يزامن دقيقة.")
                .font(.system(size: 11))
                .foregroundColor(Theme.ink3)
        }
    }

    private func goalRow(_ name: String, binding: Binding<Double>, step: Double, unit: String, decimals: Int = 0) -> some View {
        HStack {
            Text(name).font(.system(size: 12)).foregroundColor(Theme.ink2)
            NumStepper(value: binding, step: step, unit: unit, decimals: decimals)
            Spacer()
        }
    }

    private struct WeightEntry: Identifiable {
        let id: String
        let label: String
        let value: Double
    }

    private func weightEntries() -> [WeightEntry] {
        var out: [WeightEntry] = []
        for i in stride(from: 60, through: 0, by: -1) {
            let d = Dates.add(today, -i)
            let id = Dates.dayId(d)
            if let w = store.doc.days[id]?.weight, w > 0 {
                out.append(WeightEntry(id: id, label: Dates.arShort(d), value: w))
            }
        }
        return Array(out.suffix(10).reversed())
    }
}
