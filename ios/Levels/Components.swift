import SwiftUI

struct Card<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }
    var body: some View {
        VStack(alignment: .leading, spacing: 10) { content }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Theme.card))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Theme.line, lineWidth: 1))
    }
}

struct SectionHead: View {
    let title: String
    var body: some View {
        Text(title)
            .font(.system(size: 13, weight: .semibold))
            .foregroundColor(Theme.ink3)
    }
}

struct Ring: View {
    var progress: Double
    var color: Color = Theme.acc
    var lineWidth: CGFloat = 9
    var body: some View {
        ZStack {
            Circle().stroke(Color.white.opacity(0.08), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: max(0, min(1, progress)))
                .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
    }
}

struct Bar: View {
    var progress: Double
    var color: Color = Theme.acc
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.white.opacity(0.08))
                Capsule()
                    .fill(color)
                    .frame(width: max(0, min(1, progress)) * geo.size.width)
            }
        }
        .frame(height: 6)
    }
}

struct Chip: View {
    let title: String
    let on: Bool
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13, weight: .medium))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity)
                .background(Capsule().fill(on ? Theme.accSoft : Color.white.opacity(0.03)))
                .overlay(Capsule().stroke(on ? Theme.accLine : Color.white.opacity(0.06), lineWidth: 1))
                .foregroundColor(on ? Theme.acc2 : Theme.ink2)
        }
        .buttonStyle(.plain)
    }
}

struct NumStepper: View {
    @Binding var value: Double
    var step: Double = 1
    var unit: String = ""
    var decimals: Int = 0
    var body: some View {
        HStack(spacing: 8) {
            Button { value = max(0, value - step) } label: {
                Text("−")
                    .font(.system(size: 17, weight: .semibold))
                    .frame(width: 30, height: 30)
                    .background(Circle().fill(Color.white.opacity(0.05)))
                    .foregroundColor(Theme.ink2)
            }
            .buttonStyle(.plain)

            Text(display)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(Theme.ink)
                .frame(minWidth: 68)

            Button { value = value + step } label: {
                Text("+")
                    .font(.system(size: 17, weight: .semibold))
                    .frame(width: 30, height: 30)
                    .background(Circle().fill(Theme.accSoft))
                    .foregroundColor(Theme.acc2)
            }
            .buttonStyle(.plain)
        }
    }
    private var display: String {
        let n = decimals > 0 ? String(format: "%.\(decimals)f", value) : String(Int(value))
        return unit.isEmpty ? n : "\(n) \(unit)"
    }
}

struct TaskBlock<Content: View>: View {
    let name: String
    let points: String
    let penalty: String
    let content: Content
    init(_ name: String, points: String = "", penalty: String = "", @ViewBuilder content: () -> Content) {
        self.name = name
        self.points = points
        self.penalty = penalty
        self.content = content()
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(name)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(Theme.ink)
                Spacer(minLength: 6)
                if !points.isEmpty {
                    Text("+\(points) · الخصم \(penalty)")
                        .font(.system(size: 11))
                        .foregroundColor(Theme.ink3)
                }
            }
            content
        }
    }
}

struct Callout: View {
    let title: String
    let text: String
    var warn = false
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(warn ? Theme.warn : Theme.acc2)
            Text(text)
                .font(.system(size: 12))
                .foregroundColor(Theme.ink2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 10).fill(warn ? Theme.warn.opacity(0.09) : Theme.accSoft))
    }
}
