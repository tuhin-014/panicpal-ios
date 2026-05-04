import Foundation
#if canImport(ActivityKit)
import ActivityKit
#endif

/// Wraps ActivityKit lifecycle for breathing sessions.
/// Compiles on iOS 16+ (ActivityKit), no-op when ActivityKit is unavailable.
@MainActor
final class LiveActivityService {
    static let shared = LiveActivityService()

    #if canImport(ActivityKit)
    private var activity: Activity<BreathingActivityAttributes>?
    #endif

    private init() {}

    func start(patternName: String, totalSeconds: Int) {
        #if canImport(ActivityKit)
        guard #available(iOS 16.1, *) else { return }
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        end()  // ensure no stale activity

        let attributes = BreathingActivityAttributes(patternName: patternName, startedAt: Date())
        let initialState = BreathingActivityAttributes.ContentState(
            phaseLabel: "Get ready",
            phaseSecondsRemaining: 0,
            totalSecondsRemaining: totalSeconds,
            totalSeconds: totalSeconds,
            scale: 0
        )
        do {
            activity = try Activity.request(
                attributes: attributes,
                content: .init(state: initialState, staleDate: Date().addingTimeInterval(Double(totalSeconds + 60))),
                pushType: nil
            )
        } catch {
            // Activity request fails silently — most common cause is OS toggle off
        }
        #endif
    }

    func update(phaseLabel: String, phaseSecondsRemaining: Int, totalSecondsRemaining: Int, totalSeconds: Int, scale: Double) {
        #if canImport(ActivityKit)
        guard #available(iOS 16.1, *), let activity else { return }
        let state = BreathingActivityAttributes.ContentState(
            phaseLabel: phaseLabel,
            phaseSecondsRemaining: phaseSecondsRemaining,
            totalSecondsRemaining: totalSecondsRemaining,
            totalSeconds: totalSeconds,
            scale: scale
        )
        Task {
            await activity.update(.init(state: state, staleDate: nil))
        }
        #endif
    }

    func end() {
        #if canImport(ActivityKit)
        guard #available(iOS 16.1, *) else { return }
        let current = activity
        activity = nil
        Task {
            await current?.end(nil, dismissalPolicy: .immediate)
        }
        #endif
    }
}
