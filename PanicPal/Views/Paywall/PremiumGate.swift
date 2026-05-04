import SwiftUI

/// Wraps a destination so it auto-presents the paywall when the user lacks premium.
/// Usage:
///   .fullScreenCover(isPresented: $showColdExposure) {
///       PremiumGate { ColdExposureView() }
///   }
struct PremiumGate<Content: View>: View {
    @State private var entitlement = EntitlementService.shared
    @State private var showPaywall = false
    @Environment(\.dismiss) private var dismiss
    let content: () -> Content

    init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }

    var body: some View {
        Group {
            if entitlement.isPremium {
                content()
            } else {
                PremiumLockedPlaceholder(showPaywall: $showPaywall, onCancel: { dismiss() })
            }
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
        .onAppear {
            if !entitlement.isPremium { showPaywall = true }
        }
        .onChange(of: showPaywall) { _, newValue in
            if !newValue && !entitlement.isPremium {
                dismiss()
            }
        }
    }
}

private struct PremiumLockedPlaceholder: View {
    @Binding var showPaywall: Bool
    var onCancel: () -> Void

    var body: some View {
        ZStack {
            AppColors.tealGradient.ignoresSafeArea()
            VStack(spacing: 18) {
                Image(systemName: "lock.fill")
                    .font(.system(size: 50))
                    .foregroundStyle(.white)
                Text("Premium Feature")
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                Button("Unlock CalmNow Premium") {
                    showPaywall = true
                }
                .padding(.horizontal, 24).padding(.vertical, 12)
                .background(.white)
                .foregroundStyle(AppColors.deepTeal)
                .clipShape(Capsule())
                Button("Not now") { onCancel() }
                    .foregroundStyle(.white.opacity(0.85))
            }
        }
    }
}

/// Lightweight inline lock badge for tappable list rows that should preview-then-paywall.
/// Muted teal — coral is reserved for genuine emergencies (911, alerts), not for premium gates.
struct PremiumBadge: View {
    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: "lock.fill")
                .font(.system(size: 9, weight: .semibold))
            Text("PRO")
                .font(.system(size: 9, weight: .bold, design: .rounded))
                .tracking(0.5)
        }
        .foregroundStyle(AppColors.deepTeal)
        .padding(.horizontal, 6).padding(.vertical, 3)
        .background(AppColors.deepTeal.opacity(0.12))
        .overlay(
            Capsule().stroke(AppColors.deepTeal.opacity(0.25), lineWidth: 0.5)
        )
        .clipShape(Capsule())
    }
}
