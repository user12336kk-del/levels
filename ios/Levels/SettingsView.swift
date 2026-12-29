import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var store: Store

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 12) {
                HStack {
                    Text("الإعدادات").font(.system(size: 26, weight: .bold)).foregroundColor(.white)
                    Spacer()
                }
                .padding(.top, 4)

                syncCard
                goalsCard
                widgetCard
                Color.clear.frame(height: 96)
            }
            .padding(.horizontal, 16)
        }
        .background(Theme.bg.ignoresSafeArea())
    }

    private var syncCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("مزامنة الويدجت").font(.system(size: 13, weight: .semibold)).foregroundColor(Theme.ink3)
            Text("التوكن صلاحية gist بس وبيتحفظ على جهازك. الويدجت بيقرا نفس الملف.")
                .font(.system(size: 11)).foregroundColor(Theme.ink3)
            SecureField("ghp_...", text: Binding(get: { store.doc.sync.token },
                                                 set: { store.doc.sync.token = $0; store.save() }))
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled(true)
                .font(.system(size: 13))
                .padding(11)
                .background(RoundedRectangle(cornerRadius: 12).fill(Color.white.opacity(0.05)))
                .foregroundColor(.white)
            if !store.doc.sync.rawUrl.isEmpty {
                Text(store.doc.sync.rawUrl)
                    .font(.system(size: 10))
                    .foregroundColor(Theme.ink3)
                    .lineLimit(2)
                    .truncationMode(.middle)
            }
            HStack {
                Button { SyncService.shared.push(store: store) } label: {
                    Text(store.syncBusy ? "بيزامن..." : "زامن دلوقتي")
                        .font(.system(size: 13, weight: .semibold))
                        .padding(.horizontal, 14).padding(.vertical, 9)
                        .background(Capsule().fill(Theme.pill))
                        .foregroundColor(.white)
                }
                .buttonStyle(.plain)
                Spacer()
                Text(store.syncNote).font(.system(size: 11)).foregroundColor(Theme.ink3)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: Theme.rCard, style: .continuous).fill(Theme.row))
    }

    private var goalsCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("أهدافك").font(.system(size: 13, weight: .semibold)).foregroundColor(Theme.ink3)
            goalRow("سعرات", value: Binding(get: { store.doc.profile.calT }, set: { store.doc.profile.calT = $0; store.save() }), step: 50, unit: "كالوري")
            goalRow("بروتين", value: Binding(get: { store.doc.profile.proT }, set: { store.doc.profile.proT = $0; store.save() }), step: 5, unit: "جم")
            goalRow("إنجليزي", value: Binding(get: { store.doc.profile.enT }, set: { store.doc.profile.enT = $0; store.save() }), step: 5, unit: "دقيقة")
            goalRow("ألماني", value: Binding(get: { store.doc.profile.deT }, set: { store.doc.profile.deT = $0; store.save() }), step: 5, unit: "دقيقة")
            goalRow("مشروعك", value: Binding(get: { store.doc.profile.pjT }, set: { store.doc.profile.pjT = $0; store.save() }), step: 5, unit: "دقيقة")
            goalRow("وزن البداية", value: Binding(get: { store.doc.profile.w0 }, set: { store.doc.profile.w0 = $0; store.save() }), step: 0.5, unit: "كجم", decimals: 1)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: Theme.rCard, style: .continuous).fill(Theme.row))
    }

    private func goalRow(_ name: String, value: Binding<Double>, step: Double, unit: String, decimals: Int = 0) -> some View {
        HStack {
            Text(name).font(.system(size: 12)).foregroundColor(Theme.ink2)
            NumStepper(value: value, step: step, unit: unit, decimals: decimals)
            Spacer()
        }
    }

    private var widgetCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("الويدجت").font(.system(size: 13, weight: .semibold)).foregroundColor(Theme.ink3)
            if let u = WidgetSource.url() {
                Text("بيقرا من: \(u.absoluteString)")
                    .font(.system(size: 11)).foregroundColor(Theme.ink3).lineLimit(3)
            } else {
                Text("الويدجت لسه مش عارف يقرا منين. محتاج رابط المزامنة يتحط وقت البناء.")
                    .font(.system(size: 11)).foregroundColor(Theme.accent)
            }
            Text("الويدجت بياخد أرقامه من المزامنة مش من التطبيق مباشرة.")
                .font(.system(size: 11)).foregroundColor(Theme.ink3)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: Theme.rCard, style: .continuous).fill(Theme.row))
    }
}
