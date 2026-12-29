import Foundation
import SwiftUI
import WidgetKit

final class Store: ObservableObject {
    @Published var doc: Doc
    @Published var syncBusy = false
    @Published var syncNote = ""
    @Published var lastNotes: [String] = []

    private let fileURL: URL

    init() {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        fileURL = dir.appendingPathComponent("levels.json")
        if let data = try? Data(contentsOf: fileURL),
           let decoded = try? JSONDecoder().decode(Doc.self, from: data) {
            doc = decoded
        } else {
            doc = Doc()
        }
        publishSnapshot()
    }

    var today: Date { Dates.startOfDay(Date()) }
    var todayId: String { Dates.dayId(today) }
    var todayLog: DayLog { doc.days[todayId] ?? DayLog() }
    var todayScore: DayScore { Scoring.scoreDay(todayLog, today, today: today, profile: doc.profile) }

    func save() {
        if let data = try? JSONEncoder().encode(doc) {
            try? data.write(to: fileURL, options: .atomic)
        }
        publishSnapshot()
    }

    /// Hand the widget what it needs through the shared container, then ask iOS
    /// to redraw it. No network, no token, no gist involved.
    private var lastReload = Date.distantPast

    func publishSnapshot() {
        SharedSnapshot.write(SharedSnapshot.make(from: doc, today: today))
        // iOS budgets widget reloads; a burst of stepper taps should not spend them.
        if Date().timeIntervalSince(lastReload) > 12 {
            lastReload = Date()
            WidgetCenter.shared.reloadAllTimelines()
        }
    }

    func update(_ mutate: (inout DayLog) -> Void) {
        var l = doc.days[todayId] ?? DayLog()
        if doc.profile.start.isEmpty { doc.profile.start = todayId }
        mutate(&l)
        doc.days[todayId] = l
        save()
        SyncService.shared.schedule(store: self)
    }

    // MARK: gym

    func exValue(_ dayKey: String, _ exId: String) -> ExLog {
        if let w = doc.days[todayId]?.workout, w.day == dayKey, let e = w.ex[exId] {
            return e
        }
        let def = Plan.day(dayKey).first { $0.id == exId }
        let g = doc.gym[exId]
        let deload = Scoring.isDeload(today, start: doc.profile.start)
        let count = deload ? Int(ceil(Double(def?.sets ?? 3) / 2.0)) : (def?.sets ?? 3)
        let rep = g?.rep ?? (def?.lo ?? 8)
        return ExLog(kg: g?.kg ?? 0, sets: Array(repeating: rep, count: max(1, count)))
    }

    func saveWorkout(_ dayKey: String, _ ex: [String: ExLog]) {
        let deload = Scoring.isDeload(today, start: doc.profile.start)
        var notes: [String] = []
        for def in Plan.day(dayKey) {
            guard let e = ex[def.id], e.complete else { continue }
            var cur = doc.gym[def.id] ?? GymState()
            if cur.rep == 0 { cur.rep = def.lo }
            cur.kg = e.kg
            if def.isSec {
                if e.sets.allSatisfy({ $0 >= cur.rep }) {
                    cur.rep = min(cur.rep + 5, def.hi)
                    notes.append("\(def.name): الهدف الجاي \(Int(cur.rep)) ثانية")
                } else {
                    notes.append("\(def.name): نفس الهدف المرة الجاية")
                }
            } else if !deload && e.sets.allSatisfy({ $0 >= def.hi }) && cur.rep >= def.hi {
                cur.kg = e.kg + def.step
                cur.rep = def.lo
                notes.append("\(def.name): الوزن الجاي \(fmt(cur.kg)) كجم")
            } else if e.sets.allSatisfy({ $0 >= cur.rep }) {
                cur.rep = min(cur.rep + 1, def.hi)
                notes.append("\(def.name): الهدف الجاي \(Int(cur.rep)) عدة في المجموعة")
            } else {
                notes.append("\(def.name): نفس الهدف المرة الجاية")
            }
            doc.gym[def.id] = cur
        }
        if doc.profile.start.isEmpty { doc.profile.start = todayId }
        if doc.days[todayId] == nil { doc.days[todayId] = DayLog() }
        doc.days[todayId]?.workout = Workout(day: dayKey, ex: ex)
        save()
        lastNotes = notes
        SyncService.shared.schedule(store: self)
    }

    func fmt(_ n: Double) -> String {
        n == n.rounded() ? String(Int(n)) : String(format: "%.1f", n)
    }
}
