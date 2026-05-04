import SwiftUI

/// Shared dark gradient background for full-screen session views (Breathing, Grounding, Body Scan, CBT).
/// Each session uses a different color accent to feel like a coherent family without being identical.
struct SessionBackground: View {
    enum Theme {
        case teal       // Breathing / Grounding
        case lavender   // Body Scan
        case coral      // CBT / Reframe
        case slate      // Cool Down (cold exposure)

        var topColor: Color {
            switch self {
            case .teal:     return Color(red: 0.04, green: 0.25, blue: 0.30)
            case .lavender: return Color(red: 0.18, green: 0.13, blue: 0.30)
            case .coral:    return Color(red: 0.20, green: 0.12, blue: 0.20)
            case .slate:    return Color(red: 0.06, green: 0.18, blue: 0.28)
            }
        }
        var bottomColor: Color {
            switch self {
            case .teal:     return Color(red: 0.02, green: 0.10, blue: 0.14)
            case .lavender: return Color(red: 0.06, green: 0.04, blue: 0.14)
            case .coral:    return Color(red: 0.08, green: 0.04, blue: 0.10)
            case .slate:    return Color(red: 0.02, green: 0.07, blue: 0.14)
            }
        }
        var accent: Color {
            switch self {
            case .teal:     return .teal
            case .lavender: return Color(red: 0.7, green: 0.5, blue: 1.0)
            case .coral:    return AppColors.warmCoral
            case .slate:    return Color(red: 0.4, green: 0.7, blue: 0.95)
            }
        }
    }

    let theme: Theme
    var animated: Bool = true

    @State private var glowScale: CGFloat = 0.95

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [theme.topColor, theme.bottomColor],
                startPoint: .top,
                endPoint: .bottom
            )

            // Slow-pulsing accent glow
            RadialGradient(
                colors: [theme.accent.opacity(0.22), .clear],
                center: .center,
                startRadius: 20,
                endRadius: 320 * glowScale
            )
            .blur(radius: 50)
            .blendMode(.plusLighter)
            .onAppear {
                guard animated else { return }
                withAnimation(.easeInOut(duration: 6).repeatForever(autoreverses: true)) {
                    glowScale = 1.15
                }
            }
        }
    }
}
