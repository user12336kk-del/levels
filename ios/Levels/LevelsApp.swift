import SwiftUI

@main
struct LevelsApp: App {
    @StateObject private var store = Store()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .environment(\.layoutDirection, .rightToLeft)
                .preferredColorScheme(.dark)
        }
    }
}

struct RootView: View {
    @EnvironmentObject var store: Store

    var body: some View {
        TabView {
            TodayView()
                .tabItem { Label("اليوم", systemImage: "checklist") }
            GymView()
                .tabItem { Label("الجيم", systemImage: "figure.strengthtraining.traditional") }
            ProgressTab()
                .tabItem { Label("التقدم", systemImage: "chart.line.uptrend.xyaxis") }
        }
        .tint(Theme.acc)
    }
}
