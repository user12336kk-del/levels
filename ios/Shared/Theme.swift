import SwiftUI

extension Color {
    init(hex: UInt32) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xff) / 255.0,
                  green: Double((hex >> 8) & 0xff) / 255.0,
                  blue: Double(hex & 0xff) / 255.0,
                  opacity: 1.0)
    }
}

/// The whole look lives here. Nothing in a view carries a literal colour, radius
/// or gradient, so swapping the design means editing this file alone.
enum Theme {

    // surfaces
    static let bg = Color(hex: 0x000000)
    static let row = Color(hex: 0x141416)
    static let bar = Color(hex: 0x17171A)
    static let sheet = Color(hex: 0x0C0C0E)

    // ink
    static let ink = Color.white
    static let ink2 = Color.white.opacity(0.62)
    static let ink3 = Color.white.opacity(0.38)
    static let onLight = Color(hex: 0x111111)

    // translucent chrome
    static let pill = Color.white.opacity(0.10)
    static let pillStrong = Color.white.opacity(0.16)
    static let stroke = Color.white.opacity(0.10)
    static let hairline = Color.white.opacity(0.06)

    // signals
    static let accent = Color(hex: 0xF59E42)
    static let good = Color(hex: 0x4ADE80)
    static let bad = Color(hex: 0xFF6B7A)

    // gradients
    static let hero = [Color(hex: 0xB93A08), Color(hex: 0xE2660F), Color(hex: 0xF6A93B)]
    static let gymCard = [Color(hex: 0x6E1B0B), Color(hex: 0xB93A08), Color(hex: 0xE98A2E)]
    static let cultureCard = [Color(hex: 0x3F1069), Color(hex: 0x8B1D6B), Color(hex: 0xD1439B)]
    static let nextCard = [Color(hex: 0x4B1580), Color(hex: 0x8A2BB0), Color(hex: 0xC74FC9)]

    // per-area icon tints
    static let faith = [Color(hex: 0x7C4A12), Color(hex: 0xE0A03A)]
    static let sport = [Color(hex: 0x8C2F0B), Color(hex: 0xE97A2B)]
    static let health = [Color(hex: 0x0E5C4A), Color(hex: 0x2BB08A)]
    static let culture = [Color(hex: 0x4B1580), Color(hex: 0x9B4BD6)]
    static let career = [Color(hex: 0x123C6B), Color(hex: 0x3B8BD6)]

    // geometry
    static let rHero: CGFloat = 26
    static let rCard: CGFloat = 22
    static let rRow: CGFloat = 16
    static let rIcon: CGFloat = 12

    static func grad(_ colors: [Color]) -> LinearGradient {
        LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    static var background: some View { bg.ignoresSafeArea() }
}
