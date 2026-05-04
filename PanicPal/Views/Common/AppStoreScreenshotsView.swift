import SwiftUI

/// Developer view for capturing App Store screenshots. Each page is a
/// full-bleed `MarketingHero` sized to the device. Run on the iPhone 17
/// Pro Max simulator (1320 × 2868) and use `xcrun simctl io booted screenshot`
/// (or Cmd-S in the simulator) to grab each page.
///
/// Captions match the ASO recommendations in `APP_STORE_LISTING.md`:
/// they're keyword-rich because Apple OCR-indexes screenshot text for search.
struct AppStoreScreenshotsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var index: Int = 0

    private struct Slide: Identifiable {
        let id = UUID()
        let headline: String
        let caption: String
        let palette: HeroPalette
        let kind: Kind
        enum Kind { case nervousReset, home, nocturnal, breathing, heartCheck, insights }
    }

    private let slides: [Slide] = [
        Slide(headline: "Stop Panic\nIn 60 Seconds",
              caption: "Nervous System Reset",
              palette: .teal,
              kind: .nervousReset),
        Slide(headline: "Wake Up\nPanicking?",
              caption: "Dedicated 3am Night Mode",
              palette: .lavender,
              kind: .nocturnal),
        Slide(headline: "Panic Or\nHeart Attack?",
              caption: "Symptom check in 60 seconds",
              palette: .coral,
              kind: .heartCheck),
        Slide(headline: "Guided\nBreathing",
              caption: "4-7-8, Box, Physiological Sigh",
              palette: .teal,
              kind: .breathing),
        Slide(headline: "Track\nYour Progress",
              caption: "Watch panic frequency drop",
              palette: .warm,
              kind: .insights),
        Slide(headline: "Everything\nIn One App",
              caption: "Built for panic & anxiety relief",
              palette: .teal,
              kind: .home)
    ]

    var body: some View {
        ZStack(alignment: .topTrailing) {
            TabView(selection: $index) {
                ForEach(Array(slides.enumerated()), id: \.element.id) { i, s in
                    MarketingHero(
                        headline: s.headline,
                        caption: s.caption,
                        palette: s.palette,
                        statusBar: false
                    ) {
                        screenContent(s.kind)
                    }
                    .ignoresSafeArea()
                    .tag(i)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .ignoresSafeArea()

            controls
        }
    }

    @ViewBuilder
    private func screenContent(_ kind: Slide.Kind) -> some View {
        switch kind {
        case .nervousReset: MarketingScreens.NervousResetPreview()
        case .home: MarketingScreens.HomePreview()
        case .nocturnal: MarketingScreens.NocturnalPreview()
        case .breathing: MarketingScreens.BreathingPreview()
        case .heartCheck: MarketingScreens.HeartCheckPreview()
        case .insights: MarketingScreens.InsightsPreview()
        }
    }

    private var controls: some View {
        HStack(spacing: 8) {
            Text("\(index + 1) / \(slides.count)")
                .font(.caption2.bold())
                .foregroundStyle(.white)
                .padding(.horizontal, 10).padding(.vertical, 6)
                .background(.black.opacity(0.45))
                .clipShape(Capsule())

            Button { dismiss() } label: {
                Image(systemName: "xmark")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(8)
                    .background(.black.opacity(0.45))
                    .clipShape(Circle())
            }
        }
        .padding(.top, 12)
        .padding(.trailing, 12)
    }
}

#Preview { AppStoreScreenshotsView() }
