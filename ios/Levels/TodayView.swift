import SwiftUI

struct TodayView: View {
    @EnvironmentObject var store: Store

    private var today: Date { store.today }
    private var log: DayLog { store.todayLog }
    private var score: DayScore { store.todayScore }
    private var wk: Scoring.WeekSummary { Scoring.week(store.doc, today: today) }
    private var gymKey: String? { Cfg.gymDay[Dates.weekdayJS(today)] }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                headerCard
                dailyWorkCard
                religionCard
                sportsCard
                healthCard
                cultureCard
                careerCard
                Text("بياناتك على جهازك بس. نظام النقاط من ملفك، وأهداف الأكل والوزن أرقامك إنت، مش نصيحة طبية.")
                    .font(.system(size: 11))
                    .foregroundColor(Theme.ink3)
                    .multilineTextAlignment(.center)
                    .padding(.top, 4)
                    .padding(.bottom, 24)
            }
            .padding(.horizontal, 14)
            .padding(.top, 8)
        }
        .background(Theme.background)
    }

    // MARK: header

    private var headerCard: some View {
        Card {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Levels")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundColor(Theme.ink)
                    Text(Dates.arDate(today))
                        .font(.system(size: 12))
                        .foregroundColor(Theme.ink3)
                }
                Spacer()
                Text("المستوى \(Scoring.levelOf(Scoring.totalNet(store.doc, today: today)).display)")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(Theme.acc2)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(Theme.accSoft))
            }

            HStack(spacing: 16) {
                ZStack {
                    Ring(progress: Double(max(0, min(100, score.earned))) / 100.0, color: statusColor, lineWidth: 9)
                        .frame(width: 92, height: 92)
                    VStack(spacing: 0) {
                        Text("\(score.earned)")
                            .font(.system(size: 25, weight: .bold, design: .rounded))
                            .foregroundColor(Theme.ink)
                        Text("/ 100")
                            .font(.system(size: 10))
                            .foregroundColor(Theme.ink3)
                        Text("النهاردة")
                            .font(.system(size: 10))
                            .foregroundColor(Theme.ink3)
                    }
                }
                VStack(alignment: .leading, spacing: 5) {
                    Text(statusLabel)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(statusColor)
                    Text("الهدف 100 نقطة في اليوم")
                        .font(.system(size: 11))
                        .foregroundColor(Theme.ink3)
                    if score.pen > 0 {
                        Text("خصومات لحد دلوقتي: \(score.pen)")
                            .font(.system(size: 11))
                            .foregroundColor(Theme.warn)
                    }
                    if Scoring.streak(store.doc, today: today) > 0 {
                        Text("سلسلة \(Scoring.streak(store.doc, today: today)) يوم فوق 80")
                            .font(.system(size: 11))
                            .foregroundColor(Theme.acc2)
                    }
                }
                Spacer(minLength: 0)
            }

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("الأسبوع (بعد الخصومات)")
                        .font(.system(size: 11))
                        .foregroundColor(Theme.ink3)
                    Spacer()
                    Text("\(wk.net) من 700")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(Theme.ink2)
                }
                Bar(progress: Double(max(0, wk.net)) / 700.0,
                    color: wk.net >= 560 ? Theme.acc : (wk.net >= 350 ? Theme.warn : Theme.bad))
            }
        }
    }

    private var statusLabel: String {
        let r = Double(score.earned) / 100.0
        if r >= 0.8 { return "ماشي تمام" }
        if r >= 0.5 { return "كويس، بس محتاج دفعة" }
        return "متأخر عن الهدف"
    }

    private var statusColor: Color {
        let r = Double(score.earned) / 100.0
        if r >= 0.8 { return Theme.acc }
        if r >= 0.5 { return Theme.warn }
        return Theme.bad
    }

    // MARK: cards

    private var dailyWorkCard: some View {
        Card {
            SectionHead(title: "العمل اليومي")
            TaskBlock("not today") {
                HStack {
                    Chip(title: "not today", on: log.notToday) {
                        setBool(\.notToday, !log.notToday)
                    }
                    .frame(width: 150)
                    Spacer(minLength: 0)
                }
            }
            Text("لازم تعلّم عليها كل يوم. لو معلّمتهاش، بيتخصم 40 نقطة بعد ما اليوم يخلص.")
                .font(.system(size: 11))
                .foregroundColor(Theme.ink3)
        }
    }

    private var religionCard: some View {
        Card {
            SectionHead(title: "الجانب الديني")
            TaskBlock("الصلوات الخمس", points: "2 لكل صلاة", penalty: "1") {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 74), spacing: 6)], spacing: 6) {
                    ForEach(0..<5, id: \.self) { i in
                        Chip(title: Cfg.prayers[i], on: prayerOn(i)) {
                            setPrayer(i, !prayerOn(i))
                        }
                    }
                }
            }
            TaskBlock("الأذكار والورد", points: "2–3", penalty: "1–2") {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 96), spacing: 6)], spacing: 6) {
                    Chip(title: "أذكار الصباح", on: log.azkarS) { setBool(\.azkarS, !log.azkarS) }
                    Chip(title: "أذكار المساء", on: log.azkarM) { setBool(\.azkarM, !log.azkarM) }
                    Chip(title: "حديث اليوم", on: log.hadith) { setBool(\.hadith, !log.hadith) }
                    Chip(title: "الورد", on: log.wird) { setBool(\.wird, !log.wird) }
                    Chip(title: "السنن الرواتب", on: log.rawatib) { setBool(\.rawatib, !log.rawatib) }
                }
            }
        }
    }

    private var sportsCard: some View {
        Card {
            SectionHead(title: "الجانب الرياضي")
            if let gk = gymKey {
                TaskBlock("النهاردة يوم \(Cfg.dayName[gk] ?? "") في الجيم", points: "14", penalty: "7") {
                    HStack {
                        Text("التمرين: \(workoutDone(gk)) من \(Plan.day(gk).count)")
                            .font(.system(size: 12))
                            .foregroundColor(Theme.ink2)
                        Spacer()
                    }
                    Text("نقاط التمرين بتتحسب من اللي تسجله في تبويب الجيم.")
                        .font(.system(size: 11))
                        .foregroundColor(Theme.ink3)
                }
                TaskBlock("دقائق المشي النهاردة", points: "6", penalty: "3") {
                    HStack {
                        NumStepper(value: numBinding(\.walk), step: 5, unit: "دقيقة")
                        Spacer()
                    }
                }
            } else {
                TaskBlock("النهاردة راحة من الجيم", points: "20", penalty: "10") {
                    Text("يوم راحة: مشي 45 دقيقة ياخد نقاط الرياضة كلها.")
                        .font(.system(size: 11))
                        .foregroundColor(Theme.ink3)
                }
                TaskBlock("دقائق المشي النهاردة") {
                    HStack {
                        NumStepper(value: numBinding(\.walk), step: 5, unit: "دقيقة")
                        Spacer()
                    }
                }
            }
        }
    }

    private var healthCard: some View {
        Card {
            SectionHead(title: "الجانب الصحي")
            TaskBlock("سعرات ضمن الهدف (\(Int(store.doc.profile.calT)) كالوري)", points: "8", penalty: "4") {
                HStack { NumStepper(value: numBinding(\.cal), step: 50, unit: "كالوري"); Spacer() }
            }
            TaskBlock("بروتين (\(Int(store.doc.profile.proT)) جم أو أكتر)", points: "8", penalty: "4") {
                HStack { NumStepper(value: numBinding(\.pro), step: 5, unit: "جم"); Spacer() }
            }
            TaskBlock("سجّل وزنك", points: "4", penalty: "2") {
                HStack { NumStepper(value: weightBinding, step: 0.1, unit: "كجم", decimals: 1); Spacer() }
            }
        }
    }

    private var cultureCard: some View {
        Card {
            SectionHead(title: "الجانب الثقافي")
            TaskBlock("إنجليزي (\(Int(store.doc.profile.enT)) دقيقة)", points: "10", penalty: "5") {
                HStack { NumStepper(value: numBinding(\.en), step: 5, unit: "دقيقة"); Spacer() }
            }
            TaskBlock("ألماني (\(Int(store.doc.profile.deT)) دقيقة)", points: "10", penalty: "5") {
                HStack { NumStepper(value: numBinding(\.de), step: 5, unit: "دقيقة"); Spacer() }
            }
        }
    }

    private var careerCard: some View {
        Card {
            SectionHead(title: "الجانب الوظيفي")
            TaskBlock("مشروعك (\(Int(store.doc.profile.pjT)) دقيقة = 20 نقطة، نصها = 10)", points: "20", penalty: "10") {
                HStack { NumStepper(value: numBinding(\.pj), step: 5, unit: "دقيقة"); Spacer() }
            }
        }
    }

    // MARK: helpers

    private func workoutDone(_ dayKey: String) -> Int {
        guard let wk = log.workout, wk.day == dayKey else { return 0 }
        return Plan.day(dayKey).filter { wk.ex[$0.id]?.complete == true }.count
    }

    private func prayerOn(_ i: Int) -> Bool {
        i < log.pr.count && log.pr[i]
    }

    private func setPrayer(_ i: Int, _ v: Bool) {
        store.update { l in
            if l.pr.count < 5 { l.pr += Array(repeating: false, count: 5 - l.pr.count) }
            l.pr[i] = v
        }
    }

    private func setBool(_ kp: WritableKeyPath<DayLog, Bool>, _ v: Bool) {
        store.update { $0[keyPath: kp] = v }
    }

    private func numBinding(_ kp: WritableKeyPath<DayLog, Double>) -> Binding<Double> {
        Binding(get: { log[keyPath: kp] },
                set: { v in store.update { $0[keyPath: kp] = v } })
    }

    private var weightBinding: Binding<Double> {
        Binding(get: { log.weight > 0 ? log.weight : store.doc.profile.w0 },
                set: { v in store.update { $0.weight = v } })
    }
}
