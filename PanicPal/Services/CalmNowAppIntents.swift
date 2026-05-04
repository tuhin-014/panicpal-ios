import AppIntents
import SwiftUI

// MARK: - Individual intents

struct StartBreathingIntent: AppIntent {
    static var title: LocalizedStringResource = "Start Breathing"
    static var description = IntentDescription(
        "Begin a guided breathing session for panic or anxiety relief."
    )
    static var openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult {
        if let url = URL(string: "calmnow://breathe") {
            await UIApplication.shared.open(url)
        }
        return .result()
    }
}

struct PanicSOSIntent: AppIntent {
    static var title: LocalizedStringResource = "Panic SOS"
    static var description = IntentDescription(
        "Open CalmNow's emergency SOS breathing flow — fastest path to relief."
    )
    static var openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult {
        if let url = URL(string: "calmnow://sos") {
            await UIApplication.shared.open(url)
        }
        return .result()
    }
}

struct NervousSystemResetIntent: AppIntent {
    static var title: LocalizedStringResource = "Nervous System Reset"
    static var description = IntentDescription(
        "Run the 60-second vagal protocol to drop heart rate fast."
    )
    static var openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult {
        if let url = URL(string: "calmnow://reset") {
            await UIApplication.shared.open(url)
        }
        return .result()
    }
}

struct LogCheckInIntent: AppIntent {
    static var title: LocalizedStringResource = "Log Daily Check-In"
    static var description = IntentDescription(
        "Open the daily anxiety check-in to log how you're feeling."
    )
    static var openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult {
        if let url = URL(string: "calmnow://checkin") {
            await UIApplication.shared.open(url)
        }
        return .result()
    }
}

struct GroundingIntent: AppIntent {
    static var title: LocalizedStringResource = "5-4-3-2-1 Grounding"
    static var description = IntentDescription(
        "Open the 5-4-3-2-1 grounding exercise to anchor yourself in the present."
    )
    static var openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult {
        if let url = URL(string: "calmnow://ground") {
            await UIApplication.shared.open(url)
        }
        return .result()
    }
}

struct HeartCheckIntent: AppIntent {
    static var title: LocalizedStringResource = "Heart Check"
    static var description = IntentDescription(
        "Open the panic-vs-cardiac symptom check to reassure yourself it's anxiety, not your heart."
    )
    static var openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult {
        if let url = URL(string: "calmnow://heartcheck") {
            await UIApplication.shared.open(url)
        }
        return .result()
    }
}

// MARK: - App Shortcuts (auto-discovered by Siri / Spotlight / Shortcuts.app)

struct CalmNowAppShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: PanicSOSIntent(),
            phrases: [
                "Panic mode in \(.applicationName)",
                "I'm panicking, open \(.applicationName)",
                "SOS in \(.applicationName)",
                "Calm me down with \(.applicationName)"
            ],
            shortTitle: "Panic SOS",
            systemImageName: "exclamationmark.triangle.fill"
        )
        AppShortcut(
            intent: StartBreathingIntent(),
            phrases: [
                "Start breathing in \(.applicationName)",
                "Open breathing in \(.applicationName)",
                "Help me breathe with \(.applicationName)"
            ],
            shortTitle: "Breathe",
            systemImageName: "lungs.fill"
        )
        AppShortcut(
            intent: NervousSystemResetIntent(),
            phrases: [
                "Reset my nervous system with \(.applicationName)",
                "Vagal reset in \(.applicationName)",
                "Sixty second reset in \(.applicationName)"
            ],
            shortTitle: "Nervous Reset",
            systemImageName: "waveform.path.ecg"
        )
        AppShortcut(
            intent: GroundingIntent(),
            phrases: [
                "Ground me in \(.applicationName)",
                "Grounding exercise in \(.applicationName)",
                "Five four three two one in \(.applicationName)"
            ],
            shortTitle: "Grounding",
            systemImageName: "hand.raised.fill"
        )
        AppShortcut(
            intent: LogCheckInIntent(),
            phrases: [
                "Log check in with \(.applicationName)",
                "Daily check in in \(.applicationName)",
                "Track my mood in \(.applicationName)"
            ],
            shortTitle: "Check In",
            systemImageName: "heart.text.square"
        )
        AppShortcut(
            intent: HeartCheckIntent(),
            phrases: [
                "Heart check in \(.applicationName)",
                "Am I having a heart attack in \(.applicationName)",
                "Panic vs heart attack in \(.applicationName)"
            ],
            shortTitle: "Heart Check",
            systemImageName: "heart.text.square.fill"
        )
    }
}
