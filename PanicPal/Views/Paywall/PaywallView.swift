import SwiftUI

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var entitlement = EntitlementService.shared
    @State private var selectedProduct: PaywallProduct?
    @State private var showRestoreAlert = false
    @State private var restoreSucceeded = false

    /// Optional override for the close button — used when embedded in flows like onboarding
    /// where the standard sheet dismiss doesn't apply.
    var onDismissOverride: (() -> Void)?

    private func performDismiss() {
        if let onDismissOverride { onDismissOverride() } else { dismiss() }
    }

    private var annual: PaywallProduct? { entitlement.products.first { $0.period == .annual } }
    private var monthly: PaywallProduct? { entitlement.products.first { $0.period == .monthly } }
    private var lifetime: PaywallProduct? { entitlement.products.first { $0.period == .lifetime } }

    var body: some View {
        ZStack {
            AppColors.tealGradient.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 0) {
                    // Hero is full-bleed so the framed phone reads big
                    header
                        .padding(.bottom, 24)

                    VStack(spacing: 24) {
                        benefitsList
                        socialProof
                        productCards
                        ctaButton
                        footerLinks
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)
                }
            }
        }
        .overlay(alignment: .topTrailing) {
            Button {
                performDismiss()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.title2)
                    .foregroundStyle(.white.opacity(0.8))
                    .padding()
            }
        }
        .task {
            if entitlement.products.isEmpty {
                await entitlement.loadProducts()
            }
            if selectedProduct == nil {
                selectedProduct = annual ?? entitlement.products.first
            }
        }
        .alert(restoreSucceeded ? "Purchases restored" : "Nothing to restore",
               isPresented: $showRestoreAlert) {
            Button("OK") { if restoreSucceeded { performDismiss() } }
        } message: {
            Text(restoreSucceeded ? "Your premium access is active." : "We couldn't find any prior purchases for this Apple ID.")
        }
    }

    private var header: some View {
        // App Store-style hero: bold outlined headline above an iPhone-shaped
        // frame previewing the Nervous System Reset (the "10x" feature).
        // paintsBackground: false because PaywallView already paints the
        // teal gradient — the hero just sits on top of it.
        MarketingHero(
            headline: "Unlock The\nFull Toolkit",
            caption: "7-day free trial · Cancel anytime",
            palette: .teal,
            statusBar: false,
            paintsBackground: false
        ) {
            MarketingScreens.NervousResetPreview()
        }
        .frame(height: 460)
    }

    private var benefitsList: some View {
        VStack(alignment: .leading, spacing: 14) {
            benefitRow(icon: "brain.head.profile", title: "CBT Thought Records", subtitle: "Reframe anxious thoughts with proven techniques")
            benefitRow(icon: "applewatch", title: "Apple Watch SOS", subtitle: "Panic relief on your wrist")
            benefitRow(icon: "waveform", title: "Ambient Sound Library", subtitle: "Rain, ocean, brown noise — for sleep & calm")
            benefitRow(icon: "snowflake", title: "Cold Exposure Timer", subtitle: "Activate the dive reflex to stop panic fast")
            benefitRow(icon: "figure.mind.and.body", title: "Body Scan & PMR", subtitle: "Full guided 7-minute relaxation")
            benefitRow(icon: "map", title: "All Situation Guides", subtitle: "Driving, work, public, night & more")
            benefitRow(icon: "chart.line.uptrend.xyaxis", title: "Full Stats & Trends", subtitle: "Unlimited journal, weekly insights")
        }
        .padding(20)
        .background(.white.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func benefitRow(icon: String, title: String, subtitle: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.white)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.subheadline.bold()).foregroundStyle(.white)
                Text(subtitle).font(.caption).foregroundStyle(.white.opacity(0.85))
            }
        }
    }

    private var socialProof: some View {
        VStack(spacing: CalmSpace.sm) {
            HStack(spacing: 8) {
                ForEach(0..<5, id: \.self) { _ in
                    Image(systemName: "star.fill")
                        .font(.caption)
                        .foregroundStyle(.yellow)
                }
                Text("4.9").font(.subheadline.bold()).foregroundStyle(.white)
                Text("·").foregroundStyle(.white.opacity(0.6))
                Text("Built with input from 200+ early users")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.85))
            }
            Text("\u{201C}Stopped my panic in under 2 minutes. Worth every cent.\u{201D}")
                .font(.subheadline.italic())
                .foregroundStyle(.white.opacity(0.95))
                .multilineTextAlignment(.center)
            Text("— Sarah M., daily user")
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.7))
        }
        .padding(CalmSpace.md)
        .frame(maxWidth: .infinity)
        .background(.white.opacity(0.10))
        .clipShape(RoundedRectangle(cornerRadius: CalmRadius.md))
    }

    private var productCards: some View {
        VStack(spacing: 12) {
            if let annual {
                productCard(annual, badge: annualSavingsBadge(annual: annual, monthly: monthly), subtitle: perDayCopy(for: annual))
            }
            if let monthly { productCard(monthly, badge: nil, subtitle: "7-day free trial") }
            if let lifetime { productCard(lifetime, badge: "PAY ONCE", subtitle: "Forever access · Family Sharing for 5") }
            if entitlement.products.isEmpty {
                if entitlement.isLoadingProducts {
                    ProgressView().tint(.white).padding()
                } else {
                    productsUnavailableView
                }
            }
        }
        // Always retry on appear so a cold paywall doesn't show stale empty state
        .task { await entitlement.loadProducts() }
    }

    /// Shown when StoreKit returns no products — usually caused by the Paid Apps
    /// Agreement not being accepted, the device not signed into a sandbox account,
    /// or the IAPs not yet propagated. Replaces the infinite spinner Apple flagged.
    private var productsUnavailableView: some View {
        VStack(spacing: CalmSpace.sm) {
            Text("Plans temporarily unavailable")
                .font(CalmType.headline)
                .foregroundStyle(.white)
            Text("This usually clears in a moment. Tap retry, or check your internet connection.")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.85))
                .multilineTextAlignment(.center)
            Button {
                Task { await entitlement.loadProducts() }
            } label: {
                Text("Retry")
                    .font(CalmType.headline)
                    .foregroundStyle(AppColors.deepTeal)
                    .padding(.horizontal, CalmSpace.xl)
                    .padding(.vertical, CalmSpace.md)
                    .background(.white)
                    .clipShape(Capsule())
            }
            if let err = entitlement.lastError {
                Text(err)
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .padding(.top, 4)
            }
        }
        .padding()
    }

    /// Computes "SAVE NN%" based on actual annual vs monthly × 12 prices.
    private func annualSavingsBadge(annual: PaywallProduct, monthly: PaywallProduct?) -> String {
        guard let monthly else { return "BEST VALUE" }
        let annualPrice = numericPrice(annual.displayPrice)
        let monthlyPrice = numericPrice(monthly.displayPrice)
        guard annualPrice > 0, monthlyPrice > 0 else { return "BEST VALUE" }
        let annualEquiv = monthlyPrice * 12
        let savings = (annualEquiv - annualPrice) / annualEquiv
        let pct = Int((savings * 100).rounded())
        return pct >= 5 ? "SAVE \(pct)%" : "BEST VALUE"
    }

    /// "Just $0.04/day" framing — Adapty data shows 20-40% lift over /month framing on annual.
    private func perDayCopy(for annual: PaywallProduct) -> String {
        let value = numericPrice(annual.displayPrice)
        guard value > 0 else { return "7-day free trial" }
        let perDay = value / 365.0
        let symbol = annual.displayPrice.first { !$0.isNumber && $0 != "." }.map(String.init) ?? "$"
        return String(format: "Just %@%.2f/day · 7-day free trial", symbol, perDay)
    }

    private func numericPrice(_ display: String) -> Double {
        Double(display.filter { "0123456789.".contains($0) }) ?? 0
    }

    private func productCard(_ product: PaywallProduct, badge: String?, subtitle: String) -> some View {
        let isSelected = selectedProduct?.id == product.id
        return Button {
            selectedProduct = product
            HapticService.shared.playTap()
        } label: {
            HStack(spacing: 14) {
                Image(systemName: isSelected ? "largecircle.fill.circle" : "circle")
                    .font(.title2)
                    .foregroundStyle(isSelected ? .white : .white.opacity(0.5))
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 8) {
                        Text(product.period.label)
                            .font(.headline)
                            .foregroundStyle(.white)
                        if let badge {
                            Text(badge)
                                .font(.caption2.bold())
                                .padding(.horizontal, 8).padding(.vertical, 3)
                                .background(AppColors.warmCoral)
                                .foregroundStyle(.white)
                                .clipShape(Capsule())
                        }
                    }
                    Text(subtitle).font(.caption).foregroundStyle(.white.opacity(0.85))
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text(product.displayPrice)
                        .font(.headline.bold())
                        .foregroundStyle(.white)
                    Text(product.period.perUnit)
                        .font(.caption2).foregroundStyle(.white.opacity(0.8))
                }
            }
            .padding(16)
            .background(.white.opacity(isSelected ? 0.25 : 0.12))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(.white.opacity(isSelected ? 0.9 : 0), lineWidth: 2)
            )
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
    }

    private var ctaButton: some View {
        VStack(spacing: CalmSpace.sm) {
            Button {
                guard let product = selectedProduct else { return }
                Task {
                    let ok = await entitlement.purchase(product)
                    if ok { performDismiss() }
                }
            } label: {
                HStack {
                    if entitlement.isPurchasing { ProgressView().tint(AppColors.deepTeal) }
                    Text(ctaTitle)
                        .font(CalmType.headline)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, CalmSpace.lg)
                .background(.white)
                .foregroundStyle(AppColors.deepTeal)
                .clipShape(RoundedRectangle(cornerRadius: CalmRadius.lg))
            }
            .disabled(selectedProduct == nil || entitlement.isPurchasing)
            .buttonStyle(CalmPressStyle())

            Text(disclaimer)
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.85))
                .multilineTextAlignment(.center)
        }
    }

    private var footerLinks: some View {
        VStack(spacing: CalmSpace.sm) {
            HStack(spacing: 24) {
                Button("Restore") {
                    Task {
                        restoreSucceeded = await entitlement.restore()
                        showRestoreAlert = true
                    }
                }
                Link("Privacy Policy", destination: URL(string: "https://vertexlabsolutions.com/privacy")!)
                Link("Terms of Use (EULA)", destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!)
            }
            .font(.caption)
            .foregroundStyle(.white.opacity(0.85))

            RedeemCodeRow(compact: true)
        }
    }

    private var ctaTitle: String {
        guard let p = selectedProduct else { return "Continue" }
        switch p.period {
        case .monthly: return "Start 7-Day Free Trial"
        case .annual: return "Start Free Trial — \(p.displayPrice)/yr"
        case .lifetime: return "Get Lifetime — \(p.displayPrice)"
        case .unknown: return "Continue"
        }
    }

    private var disclaimer: String {
        guard let p = selectedProduct else { return "Cancel anytime in Settings." }
        let renewalDisclosure = "Payment is charged to your Apple ID at confirmation of purchase. Subscription auto-renews unless canceled at least 24 hours before the end of the current period. Manage or cancel anytime in iOS Settings → Apple ID → Subscriptions."
        switch p.period {
        case .monthly: return "7-day free trial, then \(p.displayPrice)/month. \(renewalDisclosure)"
        case .annual: return "7-day free trial, then \(p.displayPrice)/year. \(renewalDisclosure)"
        case .lifetime: return "One-time purchase of \(p.displayPrice). No recurring charges. Family Sharing for up to 5 family members."
        case .unknown: return ""
        }
    }

    private func monthlyEquivalent(for annual: PaywallProduct) -> String {
        let cleaned = annual.displayPrice.filter { "0123456789.".contains($0) }
        guard let value = Double(cleaned) else { return "7-day free trial" }
        let perMonth = value / 12.0
        let symbol = annual.displayPrice.first { !$0.isNumber && $0 != "." }.map(String.init) ?? "$"
        return String(format: "Just %@%.2f/month — 7-day free trial", symbol, perMonth)
    }
}
