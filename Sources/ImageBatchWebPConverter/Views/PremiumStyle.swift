import SwiftUI

enum PremiumStyle {
    static let accent = Color(red: 0.18, green: 0.38, blue: 0.92)
    static let accentSoft = Color(red: 0.28, green: 0.52, blue: 0.96)
    static let border = Color.white.opacity(0.08)
    static let shadow = Color.black.opacity(0.12)
    
    static var backgroundGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color(NSColor.windowBackgroundColor),
                Color(NSColor.controlBackgroundColor).opacity(0.35)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    static func cardBackground(cornerRadius: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: cornerRadius)
            .fill(.ultraThinMaterial)
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(border, lineWidth: 1)
            )
            .shadow(color: shadow, radius: 10, x: 0, y: 6)
    }
}
