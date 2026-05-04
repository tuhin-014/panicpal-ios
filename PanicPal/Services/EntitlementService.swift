import Foundation
import SwiftUI
#if canImport(RevenueCat)
import RevenueCat
#endif

/// Single source of truth for premium entitlement state.
/// RevenueCat-backed when SDK is present; otherwise a no-op stub so the app still builds.
@MainActor
@Observable
final class EntitlementService {
    static let shared = EntitlementService()

    static let premiumEntitlementID = "premium"
    static let monthlyProductID = "calmnow.monthly"
    static let annualProductID = "calmnow.annual"
    static let lifetimeProductID = "calmnow.lifetime"

    static let appGroupID = "group.com.vertexlabsolutions.panicpal"
    private static let isPremiumKey = "calmnow.isPremium"

    var isPremium: Bool = false
    var isLoadingProducts: Bool = false
    var isPurchasing: Bool = false
    var lastError: String?
    var products: [PaywallProduct] = []
    var didLoadInitialState: Bool = false

    private init() {
        if let groupDefaults = UserDefaults(suiteName: Self.appGroupID) {
            isPremium = groupDefaults.bool(forKey: Self.isPremiumKey)
        }
    }

    func configure(apiKey: String) {
        #if canImport(RevenueCat)
        Purchases.logLevel = .warn
        Purchases.configure(withAPIKey: apiKey)
        Task { await refreshCustomerInfo() }
        Task { await loadProducts() }
        #endif
    }

    func refreshCustomerInfo() async {
        #if canImport(RevenueCat)
        do {
            let info = try await Purchases.shared.customerInfo()
            updatePremium(info.entitlements[Self.premiumEntitlementID]?.isActive == true)
        } catch {
            lastError = error.localizedDescription
        }
        didLoadInitialState = true
        #else
        didLoadInitialState = true
        #endif
    }

    func loadProducts() async {
        #if canImport(RevenueCat)
        isLoadingProducts = true
        defer { isLoadingProducts = false }
        do {
            let offerings = try await Purchases.shared.offerings()
            guard let offering = offerings.current else { return }
            products = offering.availablePackages.compactMap { pkg in
                PaywallProduct(
                    id: pkg.storeProduct.productIdentifier,
                    displayPrice: pkg.storeProduct.localizedPriceString,
                    period: PaywallProduct.period(from: pkg.storeProduct.productIdentifier),
                    rcPackage: pkg
                )
            }
        } catch {
            lastError = error.localizedDescription
        }
        #else
        // Stub products so the paywall UI is testable before RevenueCat is wired
        products = [
            PaywallProduct(id: Self.annualProductID, displayPrice: "$14.99", period: .annual, rcPackage: nil),
            PaywallProduct(id: Self.monthlyProductID, displayPrice: "$2.99", period: .monthly, rcPackage: nil),
            PaywallProduct(id: Self.lifetimeProductID, displayPrice: "$29.99", period: .lifetime, rcPackage: nil)
        ]
        #endif
    }

    func purchase(_ product: PaywallProduct) async -> Bool {
        #if canImport(RevenueCat)
        guard let pkg = product.rcPackage else { return false }
        isPurchasing = true
        defer { isPurchasing = false }
        do {
            let result = try await Purchases.shared.purchase(package: pkg)
            let active = result.customerInfo.entitlements[Self.premiumEntitlementID]?.isActive == true
            updatePremium(active)
            return active
        } catch {
            lastError = error.localizedDescription
            return false
        }
        #else
        // In stub mode, "purchase" instantly grants premium so other features can be tested.
        updatePremium(true)
        return true
        #endif
    }

    func restore() async -> Bool {
        #if canImport(RevenueCat)
        isPurchasing = true
        defer { isPurchasing = false }
        do {
            let info = try await Purchases.shared.restorePurchases()
            let active = info.entitlements[Self.premiumEntitlementID]?.isActive == true
            updatePremium(active)
            return active
        } catch {
            lastError = error.localizedDescription
            return false
        }
        #else
        return isPremium
        #endif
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
    #if canImport(RevenueCat)
    let rcPackage: Package?
    #else
    let rcPackage: AnyObject?
    #endif

    static func period(from productID: String) -> Period {
        if productID.contains("annual") { return .annual }
        if productID.contains("monthly") { return .monthly }
        if productID.contains("lifetime") { return .lifetime }
        return .unknown
    }

    static func == (lhs: PaywallProduct, rhs: PaywallProduct) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}
