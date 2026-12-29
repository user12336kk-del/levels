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
    @State private var tab = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            Theme.bg.ignoresSafeArea()

            Group {
                switch tab {
                case 0: TodayView(tab: $tab)
                case 1: GymView()
                case 2: ProgressTab()
                default: SettingsView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            TabBar(selection: $tab)
                .padding(.bottom, 4)
        }
    }
}

struct TabBar: View {
    @Binding var selection: Int
    private let icons = ["house.fill",
                         "figure.strengthtraining.traditional",
                         "chart.bar.fill",
                         "slider.horizontal.3"]

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<icons.count, id: \.self) { i in
                Button {
                    withAnimation(.easeOut(duration: 0.15)) { selection = i }
                } label: {
                    Image(systemName: icons[i])
                        .font(.system(size: 17, weight: .medium))
                        .frame(width: 56, height: 44)
                        .background(Capsule().fill(selection == i ? Color.white : Color.clear))
                        .foregroundColor(selection == i ? Theme.onLight : Color.white.opacity(0.55))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(8)
        .background(Capsule().fill(Theme.bar))
        .overlay(Capsule().stroke(Theme.hairline, lineWidth: 1))
        .shadow(color: .black.opacity(0.55), radius: 18, y: 8)
    }
}
