import Combine
import SwiftUI

final class UIBox<Value>: ObservableObject {
    @Published var value: Value
    init(_ value: Value) { self.value = value }
}

enum PureTheme {
    static let canvas = Color(red: 0.985, green: 0.988, blue: 0.994)      // Luminous off-white porcelain
    static let pureWhite = Color.white                                     // Crisp pure white cards
    static let surfaceWell = Color(red: 0.962, green: 0.968, blue: 0.980)  // Soft snow input well
    static let hairline = Color(red: 0.06, green: 0.09, blue: 0.16).opacity(0.07)
    static let strongHairline = Color(red: 0.06, green: 0.09, blue: 0.16).opacity(0.12)
    static let inkPrimary = Color(red: 0.06, green: 0.09, blue: 0.16)      // #0F172A
    static let inkSecondary = Color(red: 0.39, green: 0.45, blue: 0.55)    // #64748B
    static let inkTertiary = Color(red: 0.58, green: 0.64, blue: 0.72)     // #94A3B8
    static let accent = Color(red: 0.145, green: 0.388, blue: 0.922)       // Crisp sapphire #2563EB
    static let accentSoft = Color(red: 0.145, green: 0.388, blue: 0.922).opacity(0.08)
    static let liveGreen = Color(red: 0.063, green: 0.725, blue: 0.506)    // #10B981
    static let negativeRed = Color(red: 0.886, green: 0.239, blue: 0.282)  // #E23D48
    static let shadow = Color(red: 0.06, green: 0.09, blue: 0.16).opacity(0.045)
}

struct PureCardModifier: ViewModifier {
    var cornerRadius: CGFloat = 18

    func body(content: Content) -> some View {
        content
            .background(PureTheme.pureWhite)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(PureTheme.hairline, lineWidth: 1)
            )
            .shadow(color: PureTheme.shadow, radius: 14, x: 0, y: 4)
    }
}

extension View {
    func pureCard(cornerRadius: CGFloat = 18) -> some View {
        modifier(PureCardModifier(cornerRadius: cornerRadius))
    }
}
