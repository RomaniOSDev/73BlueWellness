import SwiftUI

enum BWColor {
    static let background = Color.white
    static let accentPrimary = Color(hex: 0x02AFEF)
    static let accentSecondary = Color(hex: 0x018CD0)
    static let shadow = Color.black.opacity(0.12)
}

struct VolumeModifier: ViewModifier {
    var radius: CGFloat = 12
    var y: CGFloat = 6
    
    func body(content: Content) -> some View {
        content
            .shadow(color: BWColor.shadow, radius: radius, x: 0, y: y)
    }
}

extension View {
    func withVolume(radius: CGFloat = 12, y: CGFloat = 6) -> some View {
        self.modifier(VolumeModifier(radius: radius, y: y))
    }
}

extension Color {
    init(hex: UInt, alpha: Double = 1.0) {
        let r = Double((hex & 0xFF0000) >> 16) / 255.0
        let g = Double((hex & 0x00FF00) >> 8) / 255.0
        let b = Double(hex & 0x0000FF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}

