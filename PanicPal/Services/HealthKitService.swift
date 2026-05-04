import Foundation
#if canImport(HealthKit)
import HealthKit
#endif

/// Writes Mindful Minutes to Apple Health on session completion.
/// Read-only fallback if HealthKit is unavailable.
@MainActor
final class HealthKitService {
    static let shared = HealthKitService()

    #if canImport(HealthKit)
    private let store = HKHealthStore()
    private var mindfulType: HKCategoryType? {
        HKObjectType.categoryType(forIdentifier: .mindfulSession)
    }
    #endif

    private static let preferenceKey = "calmnow.healthkit.enabled"

    private init() {}

    var userOptedIn: Bool {
        get { UserDefaults.standard.bool(forKey: Self.preferenceKey) }
        set { UserDefaults.standard.set(newValue, forKey: Self.preferenceKey) }
    }

    func isAuthorized() -> Bool {
        #if canImport(HealthKit)
        guard HKHealthStore.isHealthDataAvailable(), let type = mindfulType else { return false }
        return userOptedIn && store.authorizationStatus(for: type) == .sharingAuthorized
        #else
        return false
        #endif
    }

    func requestAuthorization() async -> Bool {
        #if canImport(HealthKit)
        guard HKHealthStore.isHealthDataAvailable(), let type = mindfulType else { return false }
        do {
            try await store.requestAuthorization(toShare: [type], read: [type])
            let granted = store.authorizationStatus(for: type) == .sharingAuthorized
            userOptedIn = granted
            return granted
        } catch {
            return false
        }
        #else
        return false
        #endif
    }

    /// Logs a mindful session ending now with the given duration.
    func logMindfulMinutes(seconds: Int, source: String = "CalmNow") {
        #if canImport(HealthKit)
        guard isAuthorized(), let type = mindfulType, seconds > 0 else { return }
        let end = Date()
        let start = end.addingTimeInterval(-Double(seconds))
        let sample = HKCategorySample(
            type: type,
            value: HKCategoryValue.notApplicable.rawValue,
            start: start,
            end: end,
            metadata: [HKMetadataKeyWasUserEntered: true, "Source": source]
        )
        store.save(sample) { _, _ in }
        #endif
    }
}
