import SwiftUI

/// Pal — CalmNow's mascot. A soft pebble-shaped character with a face, drawn entirely in SwiftUI.
/// Works as a real character placeholder until we ship illustrated art.
/// Each mood has its own animation (breathing pulse, blinking, sleeping, celebrating, etc.).
struct PalMascot: View {
    enum Mood: String, CaseIterable {
        case calm        // resting, slow blink
        case greeting    // waving + blink
        case breathing   // synced breath pulse
        case sleeping    // eyes closed, gentle rise/fall
        case celebrating // bounce + sparkles
        case worried     // brow knit, smaller eyes
    }

    let mood: Mood
    var size: CGFloat = 80
    var palette: Palette = .teal

    @State private var blink: Bool = false
    @State private var bodyScale: CGFloat = 1.0
    @State private var waveAngle: Double = 0
    @State private var celebrateBounce: CGFloat = 0
    @State private var celebrateSparkle: CGFloat = 0

    var body: some View {
        ZStack {
            // soft halo
            Circle()
                .fill(palette.accent.opacity(0.18))
                .frame(width: size * 1.45, height: size * 1.45)
                .blur(radius: size / 8)

            // body
            body_
                .scaleEffect(bodyScale)
                .offset(y: mood == .celebrating ? -celebrateBounce : 0)
                .rotationEffect(.degrees(mood == .greeting ? waveAngle : 0))

            // celebrate sparkles
            if mood == .celebrating {
                ForEach(0..<5, id: \.self) { i in
                    let angle = Double(i) / 5.0 * 2 * .pi
                    Image(systemName: "sparkle")
                        .font(.system(size: size * 0.14))
                        .foregroundStyle(palette.accent)
                        .offset(
                            x: cos(angle) * size * 0.85 * celebrateSparkle,
                            y: sin(angle) * size * 0.85 * celebrateSparkle
                        )
                        .opacity(1.0 - Double(celebrateSparkle))
                }
            }
        }
        .frame(width: size * 1.5, height: size * 1.5)
        .onAppear { runMoodAnimation() }
        .onChange(of: mood) { _, _ in runMoodAnimation() }
    }

    private var body_: some View {
        ZStack {
            // pebble body
            Capsule()
                .fill(palette.bodyGradient)
                .frame(width: size * 1.05, height: size)
                .shadow(color: palette.accent.opacity(0.3), radius: size * 0.12, x: 0, y: size * 0.06)

            // glossy highlight (top-left)
            Ellipse()
                .fill(.white.opacity(0.35))
                .frame(width: size * 0.45, height: size * 0.22)
                .offset(x: -size * 0.20, y: -size * 0.28)
                .blur(radius: size * 0.04)

            // face
            face
                .offset(y: size * 0.02)

            // sleeping Z's
            if mood == .sleeping {
                Text("zZ")
                    .font(.system(size: size * 0.22, weight: .bold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.7))
                    .offset(x: size * 0.45, y: -size * 0.4)
            }
        }
    }

    private var face: some View {
        VStack(spacing: size * 0.07) {
            HStack(spacing: size * 0.18) {
                eye
                eye
            }
            mouth
        }
    }

    private var eye: some View {
        Group {
            if mood == .sleeping {
                // closed line
                Capsule()
                    .fill(.white)
                    .frame(width: size * 0.10, height: size * 0.012)
            } else if mood == .worried {
                // small angled eye
                Circle()
                    .fill(.white)
                    .frame(width: size * 0.07, height: size * 0.07)
            } else if blink {
                Capsule()
                    .fill(.white)
                    .frame(width: size * 0.09, height: size * 0.012)
            } else {
                Circle()
                    .fill(.white)
                    .frame(width: size * 0.10, height: size * 0.10)
            }
        }
        .animation(.easeInOut(duration: 0.10), value: blink)
    }

    private var mouth: some View {
        Group {
            switch mood {
            case .greeting, .calm, .celebrating:
                // happy curve
                Smile(size: size, curveScale: mood == .celebrating ? 1.4 : 1.0)
                    .stroke(.white, style: StrokeStyle(lineWidth: size * 0.022, lineCap: .round))
                    .frame(width: size * 0.20, height: size * 0.10)
            case .breathing, .sleeping:
                // o-mouth (breathing) or small line (sleeping)
                Circle()
                    .fill(.white.opacity(0.85))
                    .frame(width: mood == .sleeping ? size * 0.04 : size * 0.10,
                           height: mood == .sleeping ? size * 0.04 : size * 0.10)
            case .worried:
                // flat line, slightly downturned
                Smile(size: size, curveScale: -0.6)
                    .stroke(.white, style: StrokeStyle(lineWidth: size * 0.022, lineCap: .round))
                    .frame(width: size * 0.20, height: size * 0.06)
            }
        }
    }

    // MARK: - Animations

    private func runMoodAnimation() {
        // reset transient state
        bodyScale = 1.0
        waveAngle = 0
        celebrateBounce = 0
        celebrateSparkle = 0
        blink = false
        startBlinkLoop()

        switch mood {
        case .calm, .greeting, .worried:
            // gentle idle pulse
            withAnimation(.easeInOut(duration: 3).repeatForever(autoreverses: true)) {
                bodyScale = 1.04
            }
            if mood == .greeting {
                withAnimation(.easeInOut(duration: 0.5).repeatCount(4, autoreverses: true)) {
                    waveAngle = 8
                }
            }
        case .breathing:
            // slow inhale/exhale 4-6
            withAnimation(.easeInOut(duration: 5).repeatForever(autoreverses: true)) {
                bodyScale = 1.18
            }
        case .sleeping:
            // very slow breathing
            withAnimation(.easeInOut(duration: 6).repeatForever(autoreverses: true)) {
                bodyScale = 1.06
            }
        case .celebrating:
            withAnimation(.spring(response: 0.4, dampingFraction: 0.4)) {
                celebrateBounce = size * 0.18
            }
            withAnimation(.easeOut(duration: 0.9)) {
                celebrateSparkle = 1.0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                withAnimation(.spring(response: 0.45, dampingFraction: 0.55)) {
                    celebrateBounce = 0
                }
            }
        }
    }

    private func startBlinkLoop() {
        guard mood != .sleeping else { return }
        Timer.scheduledTimer(withTimeInterval: Double.random(in: 3.0...5.5), repeats: false) { _ in
            Task { @MainActor in
                blink = true
                try? await Task.sleep(nanoseconds: 130_000_000)
                blink = false
                startBlinkLoop()
            }
        }
    }

    // MARK: - Palette

    struct Palette {
        let bodyGradient: LinearGradient
        let accent: Color

        static let teal = Palette(
            bodyGradient: LinearGradient(
                colors: [
                    Color(red: 0.35, green: 0.78, blue: 0.78),
                    Color(red: 0.05, green: 0.45, blue: 0.47)
                ],
                startPoint: .topLeading, endPoint: .bottomTrailing
            ),
            accent: Color(red: 0.05, green: 0.45, blue: 0.47)
        )

        static let lavender = Palette(
            bodyGradient: LinearGradient(
                colors: [
                    Color(red: 0.70, green: 0.55, blue: 1.0),
                    Color(red: 0.36, green: 0.25, blue: 0.55)
                ],
                startPoint: .topLeading, endPoint: .bottomTrailing
            ),
            accent: Color(red: 0.55, green: 0.40, blue: 0.95)
        )
    }
}

private struct Smile: Shape {
    let size: CGFloat
    let curveScale: CGFloat

    func path(in rect: CGRect) -> Path {
        var p = Path()
        let depth = rect.height * curveScale
        p.move(to: CGPoint(x: rect.minX, y: rect.midY))
        p.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.midY),
            control: CGPoint(x: rect.midX, y: rect.midY + depth)
        )
        return p
    }
}
