import SwiftUI

/// The dot-matrix numerals from the design. Drawn as a 5x7 dot grid, not a font,
/// so they stay sharp at any size and need no asset.
struct DotNumber: View {
    let text: String
    var dot: CGFloat = 5
    var gap: CGFloat = 2.2
    var color: Color = .white

    private var cell: CGFloat { dot + gap }
    private var advance: CGFloat { 5 * cell + gap * 1.6 }
    private var width: CGFloat { max(0, CGFloat(text.count) * advance - gap * 1.6) }
    private var height: CGFloat { 7 * cell - gap }

    var body: some View {
        Canvas { ctx, _ in
            var x: CGFloat = 0
            for ch in text {
                if let bitmap = Self.glyphs[ch] {
                    for (r, rowLine) in bitmap.enumerated() {
                        for (c, v) in rowLine.enumerated() where v == "1" {
                            let rect = CGRect(x: x + CGFloat(c) * cell,
                                              y: CGFloat(r) * cell,
                                              width: dot, height: dot)
                            ctx.fill(Path(ellipseIn: rect), with: .color(color))
                        }
                    }
                }
                x += advance
            }
        }
        .frame(width: width, height: height)
    }

    static let glyphs: [Character: [String]] = [
        "0": ["01110", "10001", "10001", "10001", "10001", "10001", "01110"],
        "1": ["00100", "01100", "00100", "00100", "00100", "00100", "01110"],
        "2": ["01110", "10001", "00001", "00010", "00100", "01000", "11111"],
        "3": ["11111", "00010", "00100", "00010", "00001", "10001", "01110"],
        "4": ["00010", "00110", "01010", "10010", "11111", "00010", "00010"],
        "5": ["11111", "10000", "11110", "00001", "00001", "10001", "01110"],
        "6": ["00110", "01000", "10000", "11110", "10001", "10001", "01110"],
        "7": ["11111", "00001", "00010", "00100", "01000", "01000", "01000"],
        "8": ["01110", "10001", "10001", "01110", "10001", "10001", "01110"],
        "9": ["01110", "10001", "10001", "01111", "00001", "00010", "01100"]
    ]
}
