import Foundation

/// What the widget needs, written by the app into the App Group container.
struct WidgetSnapshot: Codable {
    var today: Int = 0
    var level: String = "0.00"
    var weekNet: Int = 0
    var streak: Int = 0
    var updated: String = ""
    var hist: [Scoring.HistRow] = []
}

/// The App Group the app and the widget share. A sideloader re-signs the app with
/// a group unique to the user's team and publishes the real identifiers under
/// `ALTAppGroups`, so resolve that first and fall back to the build-time id.
enum SharedStore {
    /// The group we ask for at build time.
    static let configured = "group.com.user12336kk.levels"

    /// Every group the binary was actually signed for. Sideloaders rename the
    /// group per signing team (SideStore uses `group.<bundle>.<team id>`), so the
    /// name in the entitlement is not the name at runtime. The provisioning
    /// profile is the only place the real names appear.
    static var provisionedGroups: [String] {
        var out: [String] = []
        for bundle in [Bundle.main, containingAppBundle].compactMap({ $0 }) {
            guard let url = bundle.url(forResource: "embedded", withExtension: "mobileprovision"),
                  let data = try? Data(contentsOf: url),
                  let start = data.range(of: Data("<?xml".utf8)),
                  let end = data.range(of: Data("</plist>".utf8), options: [], in: start.lowerBound..<data.count)
            else { continue }
            let slice = data[start.lowerBound..<end.upperBound]
            guard let plist = try? PropertyListSerialization.propertyList(from: Data(slice), options: [], format: nil) as? [String: Any],
                  let entitlements = plist["Entitlements"] as? [String: Any],
                  let groups = entitlements["com.apple.security.application-groups"] as? [String]
            else { continue }
            out.append(contentsOf: groups)
        }
        return out
    }

    static func hasContainer(_ id: String) -> Bool {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: id) != nil
    }

    /// Resolved once per launch.
    static let groupId: String = {
        for bundle in [Bundle.main, containingAppBundle].compactMap({ $0 }) {
            if let ids = bundle.object(forInfoDictionaryKey: "ALTAppGroups") as? [String],
               let first = ids.first, !first.isEmpty {
                return first
            }
        }
        let provisioned = provisionedGroups
        for id in provisioned where id.hasPrefix(configured) && hasContainer(id) { return id }
        if hasContainer(configured) { return configured }
        for id in provisioned where hasContainer(id) { return id }
        return configured
    }()

    static var containingAppBundle: Bundle? {
        let url = Bundle.main.bundleURL.deletingLastPathComponent().deletingLastPathComponent()
        return Bundle(url: url)
    }

    /// nil when the container was not provisioned (no entitlement / not signed with a group).
    static var container: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: groupId)
    }

    static var defaults: UserDefaults? {
        guard container != nil else { return nil }
        return UserDefaults(suiteName: groupId)
    }
}

enum SharedSnapshot {
    private static let key = "levels.snapshot"

    static func write(_ snapshot: WidgetSnapshot) {
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        SharedStore.defaults?.set(data, forKey: key)
        // A plain file in the container too: survives a defaults reset.
        if let dir = SharedStore.container {
            try? data.write(to: dir.appendingPathComponent("levels-snapshot.json"), options: .atomic)
        }
    }

    static func read() -> WidgetSnapshot? {
        if let data = SharedStore.defaults?.data(forKey: key),
           let snap = try? JSONDecoder().decode(WidgetSnapshot.self, from: data) {
            return snap
        }
        if let dir = SharedStore.container {
            let url = dir.appendingPathComponent("levels-snapshot.json")
            if let data = try? Data(contentsOf: url),
               let snap = try? JSONDecoder().decode(WidgetSnapshot.self, from: data) {
                return snap
            }
        }
        return nil
    }

    static func make(from doc: Doc, today: Date) -> WidgetSnapshot {
        let score = Scoring.scoreDay(doc.days[Dates.dayId(today)], today, today: today, profile: doc.profile)
        let lvl = Scoring.levelOf(Scoring.totalNet(doc, today: today))
        let wk = Scoring.week(doc, today: today)
        return WidgetSnapshot(today: score.earned,
                              level: lvl.display,
                              weekNet: wk.net,
                              streak: Scoring.streak(doc, today: today),
                              updated: Dates.hhmm(Date()),
                              hist: Scoring.hist(doc, today: today))
    }
}

/// Optional gist fallback, only used when the App Group container is missing.
enum WidgetSource {
    static func url() -> URL? {
        for bundle in [Bundle.main, SharedStore.containingAppBundle].compactMap({ $0 }) {
            if let s = bundle.object(forInfoDictionaryKey: "LevelsGistURL") as? String {
                let trimmed = s.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmed.isEmpty, let u = URL(string: trimmed) { return u }
            }
        }
        return nil
    }
}
