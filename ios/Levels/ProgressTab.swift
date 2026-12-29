import SwiftUI

struct ProgressTab: View {
    @EnvironmentObject var store: Store

    private var today: Date { store.today }
    private var lvl: Scoring.Level { Scoring.levelOf(Scoring.totalNet(store.doc, today: today)) }
    private var wk: Scoring.WeekSummary { Scoring.week(store.doc, today: today) }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 12) {
                HStack {
                    Text("التقدم").font(.system(size: 26, weight: .bold)).foregroundColor(.white)
                    Spacer()
                }
                .padding(.top, 4)

                levelCard
                weekCard
                weightsCard
                Color.clear.frame(height: 96)
            }
            .padding(.horizontal, 16)
        }
        .background(Theme.bg.ignoresSafeArea())
    }

    private var levelCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("مستواك").font(.system(size: 13, weight: .semibold)).foregroundColor(Theme.ink3)
            HStack(spacing: 16) {
                ZStack {
                    Ring(progress: lvl.pct, color: Theme.accent, lineWidth: 9)
                        .frame(width: 92, height: 92)
                    VStack(spacing: 0) {
                        Text(lvl.display)
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        Text("المستوى").font(.system(size: 10)).foregroundColor(Theme.ink3)
                    }
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text("مجموع النقاط: \(Int(lvl.total))")
                        .font(.system(size: 12)).foregroundColor(Theme.ink2)
                    Text("كل 100 نقطة = 0.01 مستوى")
                        .font(.system(size: 11)).foregroundColor(Theme.ink3)
                    Text("المستوى بيقف عند صفر ومش بينزل تحتيه.")
                        .font(.system(size: 11)).foregroundColor(Theme.ink3)
                }
                Spacer(minLength: 0)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: Theme.rCard, style: .continuous).fill(Theme.row))
    }

    private var weekCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("آخر 7 أيام").font(.system(size: 13, weight: .semibold)).foregroundColor(Theme.ink3)
            HStack(spacing: 6) {
                ForEach(Array(wk.tiles.enumerated()), id: \.offset) { _, tile in
                    VStack(spacing: 4) {
                        Text("\(tile.value)")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(tile.value >= 80 ? Theme.accent : Theme.ink2)
                        Text(tile.label)
                            .font(.system(size: 9))
                            .foregroundColor(Theme.ink3)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(RoundedRectangle(cornerRadius: 10)
                        .fill(Color.white.opacity(Double(max(0, min(100, tile.value))) / 100.0 * 0.16 + 0.03)))
                }
            }
            Text("الأسبوع: \(wk.net) من 700 بعد خصم \(wk.pen) نقطة.")
                .font(.system(size: 11)).foregroundColor(Theme.ink3)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: Theme.rCard, style: .continuous).fill(Theme.row))
    }

    private var weightsCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("الوزن").font(.system(size: 13, weight: .semibold)).foregroundColor(Theme.ink3)
            let entries = weightEntries()
            if entries.isEmpty {
                Text("لسه مسجلتش وزنك. سجّله من تاب اليوم.")
                    .font(.system(size: 12)).foregroundColor(Theme.ink3)
            } else {
                ForEach(entries, id: \.id) { e in
                    HStack {
                        Text(e.label).font(.system(size: 12)).foregroundColor(Theme.ink2)
                        Spacer()
                        Text("\(store.fmt(e.value)) كجم")
                            .font(.system(size: 12, weight: .semibold)).foregroundColor(.white)
                    }
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: Theme.rCard, style: .continuous).fill(Theme.row))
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
