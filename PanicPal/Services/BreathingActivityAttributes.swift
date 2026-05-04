import Foundation
#if canImport(ActivityKit)
import ActivityKit
#endif

/// Shared attributes for the breathing Live Activity.
/// Attributes are static for the lifetime of the activity; ContentState updates each phase.
#if canImport(ActivityKit)
struct BreathingActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var phaseLabel: String       // "Inhale", "Hold", "Exhale"
        var phaseSecondsRemaining: Int
        var totalSecondsRemaining: Int
        var totalSeconds: Int
        var scale: Double            // 0.0 - 1.0 progress within current phase

        var totalProgress: Double {
            guard totalSeconds > 0 else { return 0 }
            return 1.0 - (Double(totalSecondsRemaining) / Double(totalSeconds))
        }
    }

    var patternName: String          // "4-7-8 Breathing"
    var startedAt: Date
}
#endif
