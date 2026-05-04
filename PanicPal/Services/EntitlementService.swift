import Foundation
import StoreKit
import SwiftUI
import UIKit

/// Single source of truth for premium entitlement state — StoreKit 2 backed.
///
/// Why StoreKit 2 (not RevenueCat): single-platform iOS launch, three products,
/// no need for a SaaS dashboard or 1% fee. The IAPs in App Store Connect are
/// the source of truth; this service caches the active state in shared
/// UserDefaults so the widget/watch app can read it without re-querying.
@MainActor
@Observable
final class EntitlementService {
    static let shared = EntitlementService()

    static let monthlyProductID = "calmnow.monthly"
    static let annualProductID = "calmnow.annual"
    static let lifetimeProductID = "calmnow.lifetime"
    static let allProductIDs = [monthlyProductID, annualProductID, lifetimeProductID]

    static let appGroupID = "group.com.vertexlabsolutions.panicpal"
    private static let isPremiumKey = "calmnow.isPremium"

    var isPremium: Bool = false
    var isLoadingProducts: Bool = false
    var isPurchasing: Bool = false
    var lastError: String?
    var products: [PaywallProduct] = []
    var didLoadInitialState: Bool = false

    private var transactionListener: Task<Void, Never>?

    private init() {
        if let groupDefaults = UserDefaults(suiteName: Self.appGroupID) {
            isPremium = groupDefaults.bool(forKey: Self.isPremiumKey)
        }
    }

    /// Called once at app launch from PanicPalApp.
    /// Starts a long-running listener for transactions completed outside the app
    /// (renewals, family-shared lifetime grants, App Store account changes) so
    /// `isPremium` stays current without requiring the user to reopen the paywall.
    func configure() {
        transactionListener?.cancel()
        transactionListener = Task.detached { [weak self] in
            for await result in Transaction.updates {
                if case .verified(let transaction) = result {
                    await transaction.finish()
                    await self?.refreshEntitlement()
                }
            }
        }
        Task { await refreshEntitlement() }
        Task { await loadProducts() }
    }

    func refreshEntitlement() async {
        var active = false
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result,
               Self.allProductIDs.contains(transaction.productID),
               transaction.revocationDate == nil {
                active = true
                break
            }
        }
        updatePremium(active)
        didLoadInitialState = true
    }

    func loadProducts() async {
        isLoadingProducts = true
        defer { isLoadingProducts = false }
        do {
            let storeProducts = try await Product.products(for: Self.allProductIDs)
            products = storeProducts.map { p in
                PaywallProduct(
                    id: p.id,
                    displayPrice: p.displayPrice,
                    period: PaywallProduct.period(from: p.id),
                    storeProduct: p
                )
            }.sorted { lhs, rhs in
                // Annual first (default-selected on the paywall), then monthly, then lifetime
                func order(_ p: PaywallProduct.Period) -> Int {
                    switch p { case .annual: 0; case .monthly: 1; case .lifetime: 2; case .unknown: 3 }
                }
                return order(lhs.period) < order(rhs.period)
            }
        } catch {
            lastError = error.localizedDescription
        }
    }

    func purchase(_ product: PaywallProduct) async -> Bool {
        guard let store = product.storeProduct else { return false }
        isPurchasing = true
        defer { isPurchasing = false }
        do {
            let result = try await store.purchase()
            switch result {
            case .success(.verified(let transaction)):
                await transaction.finish()
                await refreshEntitlement()
                return isPremium
            case .success(.unverified(_, let error)):
                lastError = "Purchase verification failed: \(error.localizedDescription)"
                return false
            case .userCancelled, .pending:
                return false
            @unknown default:
                return false
            }
        } catch {
            lastError = error.localizedDescription
            return false
        }
    }

    func restore() async -> Bool {
        isPurchasing = true
        defer { isPurchasing = false }
        do {
            try await AppStore.sync()
            await refreshEntitlement()
            return isPremium
        } catch {
            lastError = error.localizedDescription
            return false
        }
    }

    func openManageSubscriptions() {
        if let url = URL(string: "https://apps.apple.com/account/subscriptions") {
            UIApplication.shared.open(url)
        }
    }

    private func updatePremium(_ value: Bool) {
        isPremium = value
        UserDefaults(suiteName: Self.appGroupID)?.set(value, forKey: Self.isPremiumKey)
    }
}

struct PaywallProduct: Identifiable, Hashable {
    enum Period: String { case monthly, annual, lifetime, unknown
        var label: String {
            switch self {
            case .monthly: return "Monthly"
            case .annual: return "Annual"
            case .lifetime: return "Lifetime"
            case .unknown: return ""
            }
        }
        var perUnit: String {
            switch self {
            case .monthly: return "/month"
            case .annual: return "/year"
            case .lifetime: return "one-time"
            case .unknown: return ""
            }
        }
    }

    let id: String
    let displayPrice: String
    let period: Period
    let storeProduct: Product?

    static func period(from productID: String) -> Period {
        if productID.contains("annual") { return .annual }
        if productID.contains("monthly") { return .monthly }
        if productID.contains("lifetime") { return .lifetime }
        return .unknown
    }

    static func == (lhs: PaywallProduct, rhs: PaywallProduct) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}
