import Foundation
import WidgetKit
import SwiftUI

// MARK: - colours (kept local: the extension has no access to the app's Theme file)

private enum W {
    static let bg = Color(red: 4 / 255, green: 9 / 255, blue: 7 / 255)
    static let ink = Color(red: 232 / 255, green: 243 / 255, blue: 236 / 255)
    static let ink2 = Color(red: 157 / 255, green: 175 / 255, blue: 165 / 255)
    static let ink3 = Color(red: 109 / 255, green: 128 / 255, blue: 120 / 255)
    static let acc = Color(red: 60 / 255, green: 233 / 255, blue: 125 / 255)
    static let acc2 = Color(red: 141 / 255, green: 255 / 255, blue: 185 / 255)
    static let warn = Color(red: 240 / 255, green: 192 / 255, blue: 82 / 255)
    static let bad = Color(red: 255 / 255, green: 107 / 255, blue: 122 / 255)
}

// MARK: - payload read from the gist

struct WidgetData: Decodable {
    struct Hist: Decodable { var rows: [Row]? }
    struct Row: Decodable {
        var t: String?
        var c: String?
        var days: String?
    }
    var today: Double?
    var level: String?
    var weekNet: Double?
    var streak: Double?
    var dayId: String?
    var updatedAt: String?
    var hist: Hist?

    var todayInt: Int { Int((today ?? 0).rounded()) }
}

struct LevelsEntry: TimelineEntry {
    var date: Date
    var data: WidgetData?
    var note: String?
}

// MARK: - provider

struct LevelsProvider: TimelineProvider {
    func placeholder(in context: Context) -> LevelsEntry {
        LevelsEntry(date: Date(), data: nil, note: "Levels")
    }

    func getSnapshot(in context: Context, completion: @escaping (LevelsEntry) -> Void) {
        if context.isPreview {
            completion(LevelsEntry(date: Date(), data: nil, note: "معاينة"))
        } else {
            load(completion)
        }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<LevelsEntry>) -> Void) {
        load { entry in
            let next = Date().addingTimeInterval(20 * 60)
            completion(Timeline(entries: [entry], policy: .after(next)))
        }
    }

    private func load(_ completion: @escaping (LevelsEntry) -> Void) {
        guard let url = WidgetSource.url() else {
            completion(LevelsEntry(date: Date(), data: nil, note: "افتح Levels واعمل مزامنة"))
            return
        }
        var req = URLRequest(url: url)
        req.timeoutInterval = 15
        req.cachePolicy = .reloadIgnoringLocalCacheData
        URLSession.shared.dataTask(with: req) { data, _, _ in
            guard let data = data,
                  let decoded = try? JSONDecoder().decode(WidgetData.self, from: data) else {
                completion(LevelsEntry(date: Date(), data: nil, note: "مفيش اتصال"))
                return
            }
            completion(LevelsEntry(date: Date(), data: decoded, note: nil))
        }.resume()
    }
}

// MARK: - views

struct LevelsWidgetView: View {
    @Environment(\.widgetFamily) private var family
    var entry: LevelsEntry

    var body: some View {
        Group {
            switch family {
            case .systemSmall:
                small
            case .systemMedium:
                medium
            case .accessoryCircular:
                circular
            case .accessoryRectangular:
                rectangular
            case .accessoryInline:
                Text(verbatim: inlineText)
            default:
                small
            }
        }
        .widgetBackground()
    }

    private var today: Int { entry.data?.todayInt ?? 0 }
    private var level: String { entry.data?.level ?? "—" }
    private var progress: Double { Double(max(0, min(100, today))) / 100.0 }
    private var tint: Color {
        if today >= 80 { return W.acc }
        if today >= 50 { return W.warn }
        return W.bad
    }
    private var inlineText: String {
        if entry.data == nil { return entry.note ?? "Levels" }
        return "\(today)/100 · \(level)"
    }

    private var small: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle().stroke(Color.white.opacity(0.09), lineWidth: 7)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(tint, style: StrokeStyle(lineWidth: 7, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                VStack(spacing: -2) {
                    Text("\(today)")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(W.ink)
                    Text("/ 100")
                        .font(.system(size: 9))
                        .foregroundColor(W.ink3)
                }
            }
            .frame(width: 74, height: 74)
            HStack(spacing: 4) {
                Text("المستوى")
                    .font(.system(size: 10))
                    .foregroundColor(W.ink3)
                Text(level)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(W.acc2)
            }
            if entry.data == nil {
                Text(entry.note ?? "")
                    .font(.system(size: 9))
                    .foregroundColor(W.ink3)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
        }
        .padding(6)
    }

    private var medium: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle().stroke(Color.white.opacity(0.09), lineWidth: 7)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(tint, style: StrokeStyle(lineWidth: 7, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                VStack(spacing: -2) {
                    Text("\(today)")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundColor(W.ink)
                    Text("/ 100")
                        .font(.system(size: 8))
                        .foregroundColor(W.ink3)
                }
            }
            .frame(width: 68, height: 68)

            VStack(alignment: .leading, spacing: 5) {
                Text("Levels")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(W.ink)
                Text("المستوى \(level) · الأسبوع \(Int((entry.data?.weekNet ?? 0).rounded()))")
                    .font(.system(size: 10))
                    .foregroundColor(W.ink2)
                if let rows = entry.data?.hist?.rows {
                    VStack(spacing: 3) {
                        ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                            dots(row)
                        }
                    }
                } else if entry.data == nil {
                    Text(entry.note ?? "")
                        .font(.system(size: 9))
                        .foregroundColor(W.ink3)
                        .lineLimit(2)
                }
                Spacer(minLength: 0)
            }
            Spacer(minLength: 0)
        }
        .padding(6)
    }

    private func dots(_ row: WidgetData.Row) -> some View {
        let days = Array(row.days ?? "")
        let color = Color(hexString: row.c ?? "#3ce97d")
        return HStack(spacing: 2) {
            Text(row.t ?? "")
                .font(.system(size: 8))
                .foregroundColor(W.ink3)
                .frame(width: 42, alignment: .leading)
            ForEach(0..<min(28, days.count), id: \.self) { i in
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(days[i] == "1" ? color : Color.white.opacity(0.14))
                    .frame(width: 5, height: 7)
            }
        }
    }

    private var circular: some View {
        ZStack {
            AccessoryWidgetBackground()
            Circle()
                .trim(from: 0, to: progress)
                .stroke(style: StrokeStyle(lineWidth: 4, lineCap: .round))
                .rotationEffect(.degrees(-90))
            VStack(spacing: -3) {
                Text("\(today)")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                Text("/100")
                    .font(.system(size: 7))
            }
        }
        .padding(2)
    }

    private var rectangular: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text("اليوم \(today) / 100")
                .font(.system(size: 13, weight: .semibold))
            Text("المستوى \(level) · الأسبوع \(Int((entry.data?.weekNet ?? 0).rounded()))")
                .font(.system(size: 11))
        }
    }
}

private extension View {
    @ViewBuilder
    func widgetBackground() -> some View {
        if #available(iOS 17.0, *) {
            self.containerBackground(for: .widget) { W.bg }
        } else {
            self.background(W.bg)
        }
    }
}

private extension Color {
    init(hexString: String) {
        var s = hexString.trimmingCharacters(in: .whitespacesAndNewlines)
        if s.hasPrefix("#") { s.removeFirst() }
        var v: UInt64 = 0
        Scanner(string: s).scanHexInt64(&v)
        if s.count == 6 {
            self.init(red: Double((v >> 16) & 0xff) / 255,
                      green: Double((v >> 8) & 0xff) / 255,
                      blue: Double(v & 0xff) / 255)
        } else {
            self.init(red: 0.24, green: 0.91, blue: 0.49)
        }
    }
}

// MARK: - widget

struct LevelsWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "LevelsWidget", provider: LevelsProvider()) { entry in
            LevelsWidgetView(entry: entry)
        }
        .configurationDisplayName("Levels")
        .description("نقاط النهاردة ومستواك وأسبوعك.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular, .accessoryRectangular, .accessoryInline])
    }
}

@main
struct LevelsWidgetBundle: WidgetBundle {
    var body: some Widget {
        LevelsWidget()
    }
}
