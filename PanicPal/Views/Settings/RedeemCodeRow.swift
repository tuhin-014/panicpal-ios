import SwiftUI
import StoreKit

/// Settings/Paywall row that opens Apple's Offer Code redemption sheet.
/// Works for App Store Connect promo codes and subscription offer codes —
/// after redemption, the StoreKit transaction listener picks up the new
/// entitlement automatically.
struct RedeemCodeRow: View {
    @State private var showSheet: Bool = false
    var compact: Bool = false

    var body: some View {
        Group {
            if compact {
                Button {
                    showSheet = true
                    HapticService.shared.playTap(intensity: 0.4)
                } label: {
                    Text("Have a code?")
                        .font(CalmType.subheadline)
                        .underline()
                        .foregroundStyle(.white.opacity(0.9))
                }
                .buttonStyle(.plain)
            } else {
                Button {
                    showSheet = true
                    HapticService.shared.playTap(intensity: 0.4)
                } label: {
                    Label("Redeem Code or Promo", systemImage: "qrcode.viewfinder")
                }
            }
        }
        .offerCodeRedemption(isPresented: $showSheet) { result in
            // The StoreKit Transaction.updates listener in EntitlementService
            // picks up the new entitlement automatically. Belt-and-suspenders refresh:
            Task { await EntitlementService.shared.refreshEntitlement() }
        }
    }
}
