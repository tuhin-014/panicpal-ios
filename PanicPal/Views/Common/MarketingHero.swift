import SwiftUI

/// App Store-style marketing hero: bold outlined headline + caption above an
/// `AppScreenFrame`, all on a tinted gradient background.
///
/// Layout uses `GeometryReader` so the headline and caption sit in the top
/// ~38% of the area regardless of available height — that prevents the
/// caption from being clipped when the phone frame extends below the
/// visible safe area (the bug that bit us before).
struct MarketingHero<ScreenContent: View>: View {
    let headline: String
    var caption: String? = "Cancel anytime"
    var palette: HeroPalette = .warm
    /// Show the iPhone status bar inside the frame? Pass false when the
    /// wrapped screen already paints its own dark hero/status area.
    var statusBar: Bool = true
    /// When false, no gradient is drawn — caller is responsible for the
    /// background. Useful when embedding inside a screen that already has
    /// its own gradient (e.g. PaywallView).
    var paintsBackground: Bool = true
    @ViewBuilder var screen: () -> ScreenContent

    var body: some View {
        GeometryReader { geo in
            ZStack {
                if paintsBackground {
                    palette.gradient.ignoresSafeArea()
                    palette.decorations
                        .opacity(0.08)
                        .allowsHitTesting(false)
                }

                VStack(spacing: 0) {
                    headlineBlock(width: geo.size.width)
                        .frame(maxWidth: .infinity)
                        .padding(.top, max(geo.size.height * 0.06, 24))
                        .padding(.horizontal, CalmSpace.xl)

                    Spacer(minLength: CalmSpace.lg)

                    AppScreenFrame(
                        width: phoneWidth(for: geo.size),
                        showStatusBar: statusBar,
                        content: screen
                    )
                    // Push the bottom of the phone below the visible area for
                    // the App Store look. clipShape on the parent crops it.
                    .offset(y: geo.size.height * 0.06)
                }
                .frame(width: geo.size.width, height: geo.size.height, alignment: .top)
            }
            .clipped()
        }
    }

    @ViewBuilder
    private func headlineBlock(width: CGFloat) -> some View {
        VStack(spacing: CalmSpace.sm) {
            OutlinedText(
                headline.uppercased(),
                font: .system(size: headlineFontSize(for: width),
                              weight: .heavy,
                              design: .default),
                fill: .white,
                stroke: palette.headlineStroke,
                strokeWidth: max(width * 0.008, 2)
            )
            .multilineTextAlignment(.center)
            .lineLimit(3)
            .minimumScaleFactor(0.6)

            if let caption {
                OutlinedText(
                    caption,
                    font: .system(size: captionFontSize(for: width), weight: .semibold),
                    fill: .white,
                    stroke: palette.headlineStroke.opacity(0.85),
                    strokeWidth: max(width * 0.004, 1)
                )
                .lineLimit(2)
            }
        }
        // fixedSize(vertical) so the headline takes only the height it needs
        // — leaves the rest of the column for the phone frame.
        .fixedSize(horizontal: false, vertical: true)
    }

    private func headlineFontSize(for width: CGFloat) -> CGFloat {
        // Roughly 12% of width — gives ~46pt at 380w (iPhone 15 portrait)
        // and scales up to ~155pt at 1290w (App Store export width).
        max(width * 0.12, 26)
    }

    private func captionFontSize(for width: CGFloat) -> CGFloat {
        max(width * 0.05, 14)
    }

    private func phoneWidth(for size: CGSize) -> CGFloat {
        // Cap the phone at 76% of available width — leaves room for the gradient
        // on the sides — and never let it exceed the available height by aspect.
        let byWidth = size.width * 0.76
        let byHeight = (size.height * 0.85) * (9.0 / 19.5)
        return min(byWidth, byHeight)
    }
}

// MARK: - Palette

struct HeroPalette {
    let gradient: LinearGradient
    let headlineStroke: Color
    let decorationSymbols: [String]

    var decorations: some View {
        DecorativeSymbols(symbols: decorationSymbols)
    }

    static let warm = HeroPalette(
        gradient: LinearGradient(
            colors: [
                Color(red: 1.00, green: 0.62, blue: 0.32),
                Color(red: 0.98, green: 0.36, blue: 0.45),
                Color(red: 0.78, green: 0.22, blue: 0.50)
            ],
            startPoint: .top, endPoint: .bottom
        ),
        headlineStroke: Color(red: 0.18, green: 0.05, blue: 0.10),
        decorationSymbols: ["sparkle", "star.fill", "heart.fill"]
    )

    static let teal = HeroPalette(
        gradient: LinearGradient(
            colors: [
                AppColors.deepTeal,
                Color(red: 0.04, green: 0.32, blue: 0.40),
                Color(red: 0.02, green: 0.18, blue: 0.28)
            ],
            startPoint: .top, endPoint: .bottom
        ),
        headlineStroke: Color(red: 0.02, green: 0.10, blue: 0.14),
        decorationSymbols: ["lungs.fill", "moon.stars.fill", "waveform"]
    )

    static let lavender = HeroPalette(
        gradient: LinearGradient(
            colors: [
                Color(red: 0.62, green: 0.45, blue: 0.85),
                Color(red: 0.45, green: 0.30, blue: 0.70),
                Color(red: 0.20, green: 0.10, blue: 0.40)
            ],
            startPoint: .top, endPoint: .bottom
        ),
        headlineStroke: Color(red: 0.10, green: 0.04, blue: 0.18),
        decorationSymbols: ["moon.fill", "sparkles", "cloud.fill"]
    )

    static let coral = HeroPalette(
        gradient: LinearGradient(
            colors: [
                Color(red: 1.00, green: 0.50, blue: 0.42),
                Color(red: 0.98, green: 0.32, blue: 0.40)
            ],
            startPoint: .top, endPoint: .bottom
        ),
        headlineStroke: Color(red: 0.20, green: 0.04, blue: 0.06),
        decorationSymbols: ["heart.fill", "sparkle"]
    )
}

// MARK: - Decorative SF symbols scattered behind the frame

private struct DecorativeSymbols: View {
    let symbols: [String]
    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(0..<14, id: \.self) { i in
                    let s = symbols[i % symbols.count]
                    let xFrac = (Double(i * 73 % 100)) / 100.0
                    let yFrac = (Double(i * 37 % 100)) / 100.0
                    Image(systemName: s)
                        .font(.system(size: CGFloat(20 + (i % 3) * 16)))
                        .foregroundStyle(.white)
                        .position(x: geo.size.width * xFrac,
                                  y: geo.size.height * yFrac)
                        .rotationEffect(.degrees(Double(i * 37) - 180))
                }
            }
        }
    }
}

// MARK: - Outlined display text

/// Bold display text with a thick stroke outline, App Store screenshot style.
/// Implemented with 8 directional offset copies because SwiftUI's native
/// stroke modifiers don't give us a heavy outline that scales well.
struct OutlinedText: View {
    let text: String
    let font: Font
    var fill: Color = .white
    var stroke: Color = .black
    var strokeWidth: CGFloat = 3

    init(_ text: String,
         font: Font,
         fill: Color = .white,
         stroke: Color = .black,
         strokeWidth: CGFloat = 3) {
        self.text = text
        self.font = font
        self.fill = fill
        self.stroke = stroke
        self.strokeWidth = strokeWidth
    }

    var body: some View {
        ZStack {
            ForEach(0..<8, id: \.self) { i in
                let angle = Double(i) * .pi / 4
                Text(text)
                    .font(font)
                    .foregroundStyle(stroke)
                    .offset(x: cos(angle) * strokeWidth,
                            y: sin(angle) * strokeWidth)
            }
            Text(text)
                .font(font)
                .foregroundStyle(fill)
        }
        .multilineTextAlignment(.center)
        .shadow(color: stroke.opacity(0.35), radius: 6, x: 0, y: 4)
    }
}

#Preview {
    MarketingHero(
        headline: "Start Free\n7-Day Trial",
        caption: "Cancel anytime",
        palette: .warm
    ) {
        VStack(spacing: 12) {
            Text("Placement Test")
                .font(.headline).padding(.top, 12)
            ProgressView(value: 0.4).tint(AppColors.deepTeal).padding(.horizontal, 14)
            Text("A rectangle has length 8 and width 5. What is its area?")
                .font(.subheadline).padding(.horizontal, 14)
            Spacer()
            Button("Continue") {}
                .buttonStyle(.borderedProminent).padding(.bottom, 24)
        }
    }
}
