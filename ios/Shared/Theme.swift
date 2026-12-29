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

// Single source of truth for the look. Swapping the palette means editing this
// file only: no view carries a literal colour.
enum Theme {
    static let bg = Color(hex: 0x040907)
    static let bg2 = Color(hex: 0x060f0b)
    static let card = Color.white.opacity(0.023)
    static let raise = Color.white.opacity(0.045)
    static let line = Color(hex: 0x7ef5b0).opacity(0.11)
    static let lineSoft = Color.white.opacity(0.055)
    static let ink = Color(hex: 0xe8f3ec)
    static let ink2 = Color(hex: 0x9dafa5)
    static let ink3 = Color(hex: 0x6d8078)
    static let acc = Color(hex: 0x3ce97d)
    static let acc2 = Color(hex: 0x8dffb9)
    static let accSoft = Color(hex: 0x3ce97d).opacity(0.13)
    static let accLine = Color(hex: 0x3ce97d).opacity(0.35)
    static let warn = Color(hex: 0xf0c052)
    static let bad = Color(hex: 0xff6b7a)
    static let accInk = Color(hex: 0x04170c)
    static let dotReligion = Color(hex: 0x32d669)
    static let dotWalk = Color(hex: 0x0a84ff)
    static let dotCulture = Color(hex: 0xff9f0a)

    static var background: some View {
        ZStack {
            bg
            RadialGradient(colors: [Color(hex: 0x3ce97d).opacity(0.11), .clear],
                           center: UnitPoint(x: 0.5, y: -0.15), startRadius: 8, endRadius: 420)
            LinearGradient(colors: [Color(hex: 0x050b08), bg, Color(hex: 0x030706)],
                           startPoint: .top, endPoint: .bottom)
        }
        .ignoresSafeArea()
    }
}
