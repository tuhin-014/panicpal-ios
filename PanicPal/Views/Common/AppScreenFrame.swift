import SwiftUI

/// iPhone-shaped frame that wraps any SwiftUI content as if it were a screenshot.
/// Used for paywall heros, onboarding sneak previews, and App Store screenshots.
///
/// Sized at the iPhone 15+ aspect ratio (19.5:9). The bezel and corners scale
/// with `width`, so the same component looks right at 240pt thumbnail or
/// 1290pt App Store export.
struct AppScreenFrame<Content: View>: View {
    /// Width of the device frame. Height is derived at the iPhone aspect ratio.
    var width: CGFloat = 280
    /// Time shown in the inset status bar. The iconic 9:41 by default.
    var statusTime: String = "9:41"
    /// Set false when the wrapped content already paints its own status area
    /// (e.g. a full-bleed dark hero) — avoids double status bars.
    var showStatusBar: Bool = true
    @ViewBuilder var content: () -> Content

    private var height: CGFloat { width * 19.5 / 9.0 }
    private var outerRadius: CGFloat { width * 0.135 }
    private var innerRadius: CGFloat { max(outerRadius - bezelWidth, 8) }
    private var bezelWidth: CGFloat { width * 0.018 }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: outerRadius, style: .continuous)
                .fill(Color.black)
                .overlay(
                    RoundedRectangle(cornerRadius: outerRadius, style: .continuous)
                        .stroke(Color.white.opacity(0.10), lineWidth: 1)
                )

            VStack(spacing: 0) {
                if showStatusBar { statusBar }
                content()
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: innerRadius, style: .continuous))
            .padding(bezelWidth)

            // Dynamic Island — purely decorative, sits above status time
            if showStatusBar {
                VStack {
                    Capsule()
                        .fill(Color.black)
                        .frame(width: width * 0.32, height: width * 0.105)
                        .padding(.top, bezelWidth + 6)
                    Spacer()
                }
            }
        }
        .frame(width: width, height: height)
        .shadow(color: .black.opacity(0.32), radius: 28, x: 0, y: 22)
        .shadow(color: .black.opacity(0.14), radius: 4, x: 0, y: 2)
    }

    private var statusBar: some View {
        HStack {
            Text(statusTime)
                .font(.system(size: width * 0.052, weight: .semibold))
                .foregroundStyle(.black)
            Spacer()
            HStack(spacing: width * 0.018) {
                signalBars
                Image(systemName: "wifi")
                    .font(.system(size: width * 0.045, weight: .semibold))
                batteryGlyph
            }
            .foregroundStyle(.black)
        }
        .padding(.horizontal, width * 0.075)
        .padding(.top, width * 0.055)
        .padding(.bottom, width * 0.018)
    }

    private var signalBars: some View {
        HStack(alignment: .bottom, spacing: 1.5) {
            ForEach(0..<4) { i in
                RoundedRectangle(cornerRadius: 0.5)
                    .fill(.black)
                    .frame(width: width * 0.011, height: width * (0.014 + Double(i) * 0.008))
            }
        }
    }

    private var batteryGlyph: some View {
        let bodyW = width * 0.082
        let bodyH = width * 0.040
        let fillInset: CGFloat = 1.5
        return HStack(spacing: 1) {
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 2.5)
                    .stroke(.black.opacity(0.45), lineWidth: 1)
                    .frame(width: bodyW, height: bodyH)
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(Color(red: 0.20, green: 0.78, blue: 0.35))
                    .frame(width: (bodyW - fillInset * 2) * 0.78,
                           height: bodyH - fillInset * 2)
                    .padding(.leading, fillInset)
            }
            Capsule()
                .fill(.black.opacity(0.45))
                .frame(width: 1.5, height: bodyH * 0.45)
        }
    }
}

#Preview {
    ZStack {
        LinearGradient(
            colors: [Color(red: 1.0, green: 0.55, blue: 0.30),
                     Color(red: 0.95, green: 0.30, blue: 0.45)],
            startPoint: .top,
            endPoint: .bottom
        ).ignoresSafeArea()

        AppScreenFrame(width: 260) {
            VStack(spacing: 16) {
                Text("Placement Test").font(.headline).padding(.top, 14)
                RoundedRectangle(cornerRadius: 10).fill(.gray.opacity(0.15))
                    .frame(height: 60)
                    .overlay(Text("A rectangle has length 8…").padding(.horizontal, 12),
                             alignment: .leading)
                    .padding(.horizontal, 14)
                Spacer()
            }
        }
    }
}
