import SwiftUI
import SwiftData
import UserNotifications

// MARK: - Quiz model

enum CalmConcern: String, CaseIterable, Identifiable {
    case panic = "Panic Attacks"
    case anxiety = "General Anxiety"
    case stress = "Stress & Overwhelm"
    case sleep = "Sleep Trouble"
    case habits = "Building Calm Habits"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .panic: return "exclamationmark.triangle.fill"
        case .anxiety: return "wind"
        case .stress: return "bolt.fill"
        case .sleep: return "moon.zzz.fill"
        case .habits: return "leaf.fill"
        }
    }

    var subtitle: String {
        switch self {
        case .panic: return "Sudden, intense waves of fear"
        case .anxiety: return "Persistent worry or unease"
        case .stress: return "Too much, too fast"
        case .sleep: return "Mind racing at night"
        case .habits: return "Want a daily calm practice"
        }
    }
}

enum CalmFrequency: String, CaseIterable, Identifiable {
    case rarely = "Rarely"
    case weekly = "A few times a week"
    case daily = "Daily"
    case multiple = "Multiple times a day"

    var id: String { rawValue }

    var encouragement: String {
        switch self {
        case .rarely: return "Good — you're catching it early."
        case .weekly: return "A common pattern. The toolkit can help."
        case .daily: return "Daily? You're not alone — millions live with this."
        case .multiple: return "That's exhausting. Let's give your nervous system real tools."
        }
    }
}

enum CalmExperience: String, CaseIterable, Identifiable {
    case breathing = "Breathing exercises"
    case meditation = "Meditation"
    case cbt = "CBT or thought journals"
    case grounding = "Grounding techniques"
    case none = "I'm new to this"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .breathing: return "lungs.fill"
        case .meditation: return "moon.stars.fill"
        case .cbt: return "brain.head.profile"
        case .grounding: return "hand.raised.fill"
        case .none: return "sparkles"
        }
    }
}

@Observable
final class OnboardingProfile {
    var concern: CalmConcern?
    var frequency: CalmFrequency?
    var experience: Set<CalmExperience> = []
    var contactName: String = ""
    var contactPhone: String = ""

    func persist() {
        let d = UserDefaults.standard
        if let c = concern { d.set(c.rawValue, forKey: "calmnow.concern") }
        if let f = frequency { d.set(f.rawValue, forKey: "calmnow.frequency") }
        d.set(experience.map(\.rawValue).joined(separator: ","), forKey: "calmnow.experience")
    }

    var personalizedFeatures: [(icon: String, title: String, subtitle: String)] {
        guard let c = concern else {
            return [
                ("lungs.fill", "Guided Breathing", "Calm in 60 seconds"),
                ("hand.raised.fill", "Grounding", "Pull yourself back to now"),
                ("brain.head.profile", "CBT Thought Records", "Reframe anxious thoughts")
            ]
        }
        switch c {
        case .panic:
            return [
                ("lungs.fill", "SOS Breathing", "4-7-8 with haptic guidance"),
                ("snowflake", "Cold Exposure Timer", "Activate the dive reflex"),
                ("brain.head.profile", "CBT Thought Records", "Reframe panic thoughts"),
                ("phone.fill", "Emergency Contacts", "One tap to a trusted person")
            ]
        case .anxiety:
            return [
                ("brain.head.profile", "CBT Thought Records", "Spot & reframe distortions"),
                ("hand.raised.fill", "5-4-3-2-1 Grounding", "Pull yourself back to now"),
                ("lungs.fill", "Box Breathing", "Slow your nervous system"),
                ("stairs", "Fear Ladder", "Face fears one rung at a time")
            ]
        case .stress:
            return [
                ("lungs.fill", "Physiological Sigh", "Reset stress in 60 seconds"),
                ("figure.mind.and.body", "Body Scan", "Progressive muscle relaxation"),
                ("waveform", "Ambient Sounds", "Rain, ocean, white noise"),
                ("heart.text.square", "Daily Check-In", "Track patterns over time")
            ]
        case .sleep:
            return [
                ("waveform", "Ambient Sounds", "Sleep with rain, brown noise"),
                ("figure.mind.and.body", "Body Scan", "Wind down to sleep"),
                ("lungs.fill", "Simple Calm Breathing", "Slow exhale to drift off"),
                ("moon.zzz.fill", "Sleep Timer", "Auto-stop after you drift off")
            ]
        case .habits:
            return [
                ("heart.text.square", "Daily Check-In", "Two minutes a day"),
                ("lungs.fill", "All Breathing Patterns", "Build a daily practice"),
                ("graduationcap.fill", "Education Library", "Learn the science"),
                ("chart.line.uptrend.xyaxis", "Progress Stats", "See your trends")
            ]
        }
    }
}

// MARK: - Coordinator

struct OnboardingView: View {
    @Environment(\.modelContext) private var modelContext
    @Binding var isCompleted: Bool

    @State private var step: Int = 0
    @State private var profile = OnboardingProfile()
    @State private var showPaywall = false

    private let totalSteps = 11

    var body: some View {
        ZStack {
            AppColors.safetyWhite.ignoresSafeArea()

            VStack(spacing: 0) {
                // Hide progress bar on full-bleed steps (sneak preview + paywall)
                if step > 0 && step < totalSteps - 1 && step != 5 && step != 6 {
                    progressBar
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                }

                Group {
                    switch step {
                    case 0: BreathingDemoStep(onContinue: advance)
                    case 1: ConcernQuizStep(profile: profile, onContinue: advance)
                    case 2: FrequencyQuizStep(profile: profile, onContinue: advance)
                    case 3: ExperienceQuizStep(profile: profile, onContinue: advance)
                    case 4: PersonalizedPlanStep(profile: profile, onContinue: advance)
                    case 5: SneakPeekStep(onContinue: advance)
                    case 6: PaywallStep(onContinue: advance)
                    case 7: GuidedBreathingStep(onContinue: advance)
                    case 8: NotificationStep(onContinue: advance)
                    case 9: SetupStep(profile: profile, onContinue: advance)
                    default: CompletionStep(onComplete: completeOnboarding)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .transition(.asymmetric(
                    insertion: .move(edge: .trailing).combined(with: .opacity),
                    removal: .move(edge: .leading).combined(with: .opacity)
                ))
            }
        }
        .preferredColorScheme(.light)
    }

    private var progressBar: some View {
        HStack(spacing: 6) {
            if step > 0 {
                Button {
                    withAnimation(.easeInOut(duration: 0.25)) { step -= 1 }
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppColors.deepTeal)
                        .frame(width: 32, height: 32)
                        .background(AppColors.deepTeal.opacity(0.1))
                        .clipShape(Circle())
                }
            }

            ProgressView(value: Double(step + 1), total: Double(totalSteps))
                .tint(AppColors.deepTeal)
        }
    }

    private func advance() {
        HapticService.shared.playTap(intensity: 0.4)
        withAnimation(.easeInOut(duration: 0.3)) {
            if step + 1 >= totalSteps {
                completeOnboarding()
            } else {
                step += 1
            }
        }
    }

    private func completeOnboarding() {
        profile.persist()

        let descriptor = FetchDescriptor<UserSettings>()
        let results = (try? modelContext.fetch(descriptor)) ?? []
        let settings = results.first ?? UserSettings()
        if results.isEmpty { modelContext.insert(settings) }

        // Choose default breathing pattern based on concern
        if let c = profile.concern {
            switch c {
            case .panic: settings.defaultPattern = .fourSevenEight
            case .anxiety: settings.defaultPattern = .boxBreathing
            case .stress: settings.defaultPattern = .physiologicalSigh
            case .sleep, .habits: settings.defaultPattern = .simpleCalm
            }
        }
        settings.onboardingCompleted = true

        if !profile.contactName.isEmpty && !profile.contactPhone.isEmpty {
            let contact = EmergencyContact(
                name: profile.contactName,
                phoneNumber: profile.contactPhone,
                sortOrder: 0
            )
            modelContext.insert(contact)
        }

        try? modelContext.save()
        UserDefaults.standard.set(true, forKey: "acceptedCalmNowDisclaimer")
        HapticService.shared.playDoubleTap()
        isCompleted = true
    }
}

// MARK: - Step 1: Breathing demo

private struct BreathingDemoStep: View {
    let onContinue: () -> Void

    @State private var scale: CGFloat = 0.6
    @State private var phase: Phase = .inhale
    @State private var cycleComplete: Bool = false

    enum Phase { case inhale, hold, exhale
        var label: String {
            switch self {
            case .inhale: return "Breathe in"
            case .hold: return "Hold"
            case .exhale: return "Breathe out"
            }
        }
    }

    var body: some View {
        ZStack {
            AppColors.tealGradient.ignoresSafeArea()

            VStack(spacing: 32) {
                Spacer()

                Text(cycleComplete ? "How does that feel?" : "Take a deep breath")
                    .font(.title.bold())
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)

                ZStack {
                    Circle()
                        .fill(.white.opacity(0.18))
                        .frame(width: 280, height: 280)
                        .scaleEffect(scale)
                    Circle()
                        .stroke(.white.opacity(0.6), lineWidth: 2)
                        .frame(width: 280, height: 280)
                        .scaleEffect(scale)
                    Text(phase.label)
                        .font(.title2.bold())
                        .foregroundStyle(.white)
                }
                .frame(height: 320)

                Spacer()

                Button(action: onContinue) {
                    Text(cycleComplete ? "Continue" : "Skip")
                        .font(.headline)
                        .foregroundStyle(cycleComplete ? AppColors.deepTeal : .white.opacity(0.8))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(cycleComplete ? .white : .clear)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .padding(.horizontal, 30)
                .padding(.bottom, 40)
            }
        }
        .onAppear { runCycle() }
    }

    private func runCycle() {
        // 4 in, 4 hold, 6 out — total ~14s
        phase = .inhale
        withAnimation(.easeInOut(duration: 4)) { scale = 1.1 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
            phase = .hold
            DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
                phase = .exhale
                withAnimation(.easeInOut(duration: 6)) { scale = 0.6 }
                DispatchQueue.main.asyncAfter(deadline: .now() + 6) {
                    withAnimation { cycleComplete = true }
                }
            }
        }
    }
}

// MARK: - Step 2: Concern quiz

private struct ConcernQuizStep: View {
    let profile: OnboardingProfile
    let onContinue: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 8) {
                Text("What brings you to CalmNow?")
                    .font(.title2.bold())
                    .foregroundStyle(AppColors.deepTeal)
                Text("Pick the one that fits you best. We'll personalize the app around it.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 24)
            .padding(.top, 16)

            ScrollView {
                VStack(spacing: 12) {
                    ForEach(CalmConcern.allCases) { concern in
                        choiceCard(
                            icon: concern.icon,
                            title: concern.rawValue,
                            subtitle: concern.subtitle,
                            isSelected: profile.concern == concern
                        ) {
                            profile.concern = concern
                            HapticService.shared.playTap()
                        }
                    }
                }
                .padding(.horizontal, 24)
            }

            primaryButton("Continue", enabled: profile.concern != nil, action: onContinue)
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
        }
    }
}

// MARK: - Step 3: Frequency quiz

private struct FrequencyQuizStep: View {
    let profile: OnboardingProfile
    let onContinue: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 8) {
                Text("How often does this affect you?")
                    .font(.title2.bold())
                    .foregroundStyle(AppColors.deepTeal)
                Text("No judgment — this just tunes how often we'll check in.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 24)
            .padding(.top, 16)

            VStack(spacing: 12) {
                ForEach(CalmFrequency.allCases) { freq in
                    Button {
                        profile.frequency = freq
                        HapticService.shared.playTap()
                    } label: {
                        HStack {
                            Text(freq.rawValue)
                                .font(.body.weight(.medium))
                                .foregroundStyle(profile.frequency == freq ? .white : .primary)
                            Spacer()
                            if profile.frequency == freq {
                                Image(systemName: "checkmark")
                                    .font(.subheadline.bold())
                                    .foregroundStyle(.white)
                            }
                        }
                        .padding(16)
                        .background(profile.frequency == freq ? AnyShapeStyle(AppColors.deepTeal) : AnyShapeStyle(Color(.secondarySystemBackground)))
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 24)

            if let f = profile.frequency {
                HStack(spacing: 10) {
                    Image(systemName: "heart.fill")
                        .foregroundStyle(AppColors.warmCoral)
                    Text(f.encouragement)
                        .font(.subheadline)
                        .foregroundStyle(.primary)
                }
                .padding(14)
                .background(AppColors.softLavender.opacity(0.4))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .padding(.horizontal, 24)
                .transition(.opacity.combined(with: .scale))
            }

            Spacer()

            primaryButton("Continue", enabled: profile.frequency != nil, action: onContinue)
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
        }
        .animation(.easeInOut(duration: 0.25), value: profile.frequency)
    }
}

// MARK: - Step 4: Experience quiz

private struct ExperienceQuizStep: View {
    let profile: OnboardingProfile
    let onContinue: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Have you tried these before?")
                    .font(.title2.bold())
                    .foregroundStyle(AppColors.deepTeal)
                Text("Tap any that apply. We'll skip the basics if you already know them.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 24)
            .padding(.top, 16)

            ScrollView {
                VStack(spacing: 12) {
                    ForEach(CalmExperience.allCases) { exp in
                        choiceCard(
                            icon: exp.icon,
                            title: exp.rawValue,
                            subtitle: nil,
                            isSelected: profile.experience.contains(exp)
                        ) {
                            if profile.experience.contains(exp) {
                                profile.experience.remove(exp)
                            } else {
                                if exp == .none {
                                    profile.experience = [.none]
                                } else {
                                    profile.experience.remove(.none)
                                    profile.experience.insert(exp)
                                }
                            }
                            HapticService.shared.playTap()
                        }
                    }
                }
                .padding(.horizontal, 24)
            }

            primaryButton("Continue", enabled: !profile.experience.isEmpty, action: onContinue)
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
        }
    }
}

// MARK: - Step 5: Personalized plan

private struct PersonalizedPlanStep: View {
    let profile: OnboardingProfile
    let onContinue: () -> Void

    @State private var revealedCount: Int = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Your Calm Plan")
                    .font(.title2.bold())
                    .foregroundStyle(AppColors.deepTeal)
                if let c = profile.concern {
                    Text("Built for \(c.rawValue.lowercased()).")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 16)

            ScrollView {
                VStack(spacing: 12) {
                    ForEach(Array(profile.personalizedFeatures.enumerated()), id: \.offset) { idx, feat in
                        HStack(spacing: 14) {
                            ZStack {
                                Circle()
                                    .fill(AppColors.deepTeal.opacity(0.12))
                                    .frame(width: 44, height: 44)
                                Image(systemName: feat.icon)
                                    .font(.title3)
                                    .foregroundStyle(AppColors.deepTeal)
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                Text(feat.title).font(.subheadline.bold())
                                Text(feat.subtitle).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "checkmark.circle.fill")
                                .font(.title3)
                                .foregroundStyle(AppColors.deepTeal)
                                .opacity(idx < revealedCount ? 1 : 0)
                        }
                        .padding(14)
                        .background(Color(.secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .opacity(idx < revealedCount ? 1 : 0.3)
                        .offset(y: idx < revealedCount ? 0 : 10)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 16)
            }

            VStack(spacing: 6) {
                primaryButton("Unlock Your Plan", enabled: true, action: onContinue)
                Text("All matched to what you told us.")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .onAppear { animateReveal() }
    }

    private func animateReveal() {
        let count = profile.personalizedFeatures.count
        for i in 0..<count {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25 * Double(i + 1)) {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                    revealedCount = i + 1
                }
                HapticService.shared.playTap(intensity: 0.3)
            }
        }
    }
}

// MARK: - Step 6: Sneak preview (App Store-style framed screens)

private struct SneakPeekStep: View {
    let onContinue: () -> Void
    @State private var index: Int = 0

    private struct Page: Identifiable {
        let id = UUID()
        let headline: String
        let caption: String
        let palette: HeroPalette
        let screen: Kind
        enum Kind { case nervousReset, nocturnal, insights, breathing, heartCheck }
    }

    private let pages: [Page] = [
        Page(headline: "Stop A Panic Attack\nIn 90 Seconds",
             caption: "60-second vagal protocol",
             palette: .teal, screen: .nervousReset),
        Page(headline: "Wake Up\nPanicking?",
             caption: "Dedicated 3am Night Mode",
             palette: .lavender, screen: .nocturnal),
        Page(headline: "See Your\nProgress",
             caption: "Track panic frequency drop",
             palette: .warm, screen: .insights)
    ]

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $index) {
                ForEach(Array(pages.enumerated()), id: \.element.id) { i, p in
                    MarketingHero(
                        headline: p.headline,
                        caption: p.caption,
                        palette: p.palette,
                        statusBar: false
                    ) {
                        screenView(p.screen)
                    }
                    .tag(i)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .ignoresSafeArea()

            VStack(spacing: CalmSpace.md) {
                HStack(spacing: 6) {
                    ForEach(0..<pages.count, id: \.self) { i in
                        Capsule()
                            .fill(.white.opacity(i == index ? 1 : 0.4))
                            .frame(width: i == index ? 22 : 8, height: 6)
                            .animation(CalmAnim.spring, value: index)
                    }
                }

                Button {
                    if index < pages.count - 1 {
                        withAnimation(CalmAnim.standard) { index += 1 }
                    } else {
                        onContinue()
                    }
                } label: {
                    Text(index < pages.count - 1 ? "Next" : "See Your Plan")
                        .font(CalmType.headline)
                        .foregroundStyle(Color(red: 0.06, green: 0.18, blue: 0.22))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, CalmSpace.lg)
                        .background(.white)
                        .clipShape(RoundedRectangle(cornerRadius: CalmRadius.lg))
                        .shadow(color: .black.opacity(0.18), radius: 12, y: 6)
                }
                .buttonStyle(CalmPressStyle())
            }
            .padding(.horizontal, CalmSpace.xl)
            .padding(.bottom, CalmSpace.xl)
        }
    }

    @ViewBuilder
    private func screenView(_ kind: Page.Kind) -> some View {
        switch kind {
        case .nervousReset: MarketingScreens.NervousResetPreview()
        case .nocturnal: MarketingScreens.NocturnalPreview()
        case .insights: MarketingScreens.InsightsPreview()
        case .breathing: MarketingScreens.BreathingPreview()
        case .heartCheck: MarketingScreens.HeartCheckPreview()
        }
    }
}

// MARK: - Step 7: Paywall

private struct PaywallStep: View {
    let onContinue: () -> Void

    var body: some View {
        PaywallView(onDismissOverride: onContinue)
    }
}

// MARK: - Step 8: Guided breathing demo

private struct GuidedBreathingStep: View {
    let onContinue: () -> Void

    @State private var cycleIndex: Int = 0
    @State private var scale: CGFloat = 0.6
    @State private var phaseLabel: String = "Get ready"
    @State private var done: Bool = false

    private let totalCycles = 3

    var body: some View {
        ZStack {
            AppColors.tealGradient.ignoresSafeArea()
            VStack(spacing: 28) {
                Spacer()
                Text(done ? "Notice how you feel right now." : "One real breath together.")
                    .font(.title3.bold())
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 30)
                ZStack {
                    Circle()
                        .fill(.white.opacity(0.2))
                        .frame(width: 240, height: 240)
                        .scaleEffect(scale)
                    Text(phaseLabel)
                        .font(.title2.bold())
                        .foregroundStyle(.white)
                }
                Text("Cycle \(min(cycleIndex + 1, totalCycles)) of \(totalCycles)")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.8))
                Spacer()
                Button(action: onContinue) {
                    Text(done ? "Continue" : "Skip")
                        .font(.headline)
                        .foregroundStyle(done ? AppColors.deepTeal : .white.opacity(0.85))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(done ? .white : .clear)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .padding(.horizontal, 30)
                .padding(.bottom, 40)
            }
        }
        .onAppear { startCycle(0) }
    }

    private func startCycle(_ i: Int) {
        cycleIndex = i
        if i >= totalCycles {
            phaseLabel = "Done"
            withAnimation { done = true }
            return
        }
        phaseLabel = "Breathe in"
        withAnimation(.easeInOut(duration: 4)) { scale = 1.15 }
        HapticService.shared.playTap(intensity: 0.5)
        DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
            phaseLabel = "Hold"
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                phaseLabel = "Breathe out"
                withAnimation(.easeInOut(duration: 5)) { scale = 0.6 }
                DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
                    startCycle(i + 1)
                }
            }
        }
    }
}

// MARK: - Step 8: Notification permission

private struct NotificationStep: View {
    let onContinue: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            ZStack {
                Circle()
                    .fill(AppColors.deepTeal.opacity(0.12))
                    .frame(width: 120, height: 120)
                Image(systemName: "bell.badge.fill")
                    .font(.system(size: 50))
                    .foregroundStyle(AppColors.deepTeal)
            }

            VStack(spacing: 12) {
                Text("Stay on track")
                    .font(.title2.bold())
                    .foregroundStyle(AppColors.deepTeal)
                Text("A gentle daily reminder to check in — just two minutes. You can change or turn this off anytime.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 30)
            }

            Spacer()

            VStack(spacing: 12) {
                CalmPrimaryButton(title: "Enable Reminders", icon: "bell.fill") {
                    NotificationService.shared.requestPermission()
                    HapticService.shared.playDoubleTap()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                        onContinue()
                    }
                }

                CalmTextButton(title: "Not now", color: AppColors.textSecondary, action: onContinue)
            }
            .padding(.horizontal, 30)
            .padding(.bottom, 40)
        }
    }
}

// MARK: - Step 9: HealthKit + Emergency contact

private struct SetupStep: View {
    let profile: OnboardingProfile
    let onContinue: () -> Void

    @State private var healthGranted: Bool = false
    @State private var requestingHealth: Bool = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                VStack(spacing: 8) {
                    Text("Two quick optional setups")
                        .font(.title2.bold())
                        .foregroundStyle(AppColors.deepTeal)
                    Text("You can do these later in Settings.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 16)

                healthCard
                contactCard

                Spacer(minLength: 12)

                VStack(spacing: CalmSpace.md) {
                    CalmPrimaryButton(title: "Continue", action: onContinue)
                    CalmTextButton(title: "Skip both", color: AppColors.textSecondary, action: onContinue)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 30)
        }
    }

    private var healthCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Image(systemName: "heart.text.square.fill")
                    .font(.title2)
                    .foregroundStyle(.pink)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Apple Health").font(.subheadline.bold())
                    Text("Save sessions as Mindful Minutes")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
            }
            Button {
                Task {
                    requestingHealth = true
                    let granted = await HealthKitService.shared.requestAuthorization()
                    requestingHealth = false
                    healthGranted = granted
                }
            } label: {
                HStack {
                    if requestingHealth { ProgressView().scaleEffect(0.8) }
                    Text(healthGranted ? "Connected ✓" : "Connect to Apple Health")
                        .font(.subheadline.bold())
                }
                .foregroundStyle(healthGranted ? AppColors.deepTeal : .white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(healthGranted ? AppColors.deepTeal.opacity(0.12) : AppColors.deepTeal)
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            .disabled(healthGranted || requestingHealth)
        }
        .padding(16)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private var contactCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Image(systemName: "phone.circle.fill")
                    .font(.title2)
                    .foregroundStyle(AppColors.warmCoral)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Emergency Contact").font(.subheadline.bold())
                    Text("One tap to call during a panic attack")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
            }
            TextField("Name", text: Binding(
                get: { profile.contactName },
                set: { profile.contactName = $0 }
            ))
            .textFieldStyle(.roundedBorder)
            TextField("Phone number", text: Binding(
                get: { profile.contactPhone },
                set: { profile.contactPhone = $0 }
            ))
            .keyboardType(.phonePad)
            .textFieldStyle(.roundedBorder)
        }
        .padding(16)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

// MARK: - Step 10: Completion

private struct CompletionStep: View {
    let onComplete: () -> Void

    @State private var checkScale: CGFloat = 0.5
    @State private var checkOpacity: Double = 0

    var body: some View {
        ZStack {
            AppColors.tealGradient.ignoresSafeArea()
            VStack(spacing: 24) {
                Spacer()

                ZStack {
                    Circle().fill(.white.opacity(0.2)).frame(width: 140, height: 140)
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 100))
                        .foregroundStyle(.white)
                        .scaleEffect(checkScale)
                        .opacity(checkOpacity)
                }

                Text("You're all set")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)

                Text("Your toolkit is ready. Open it whenever you need to feel calmer — fast.")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 30)

                quickStartCards
                    .padding(.horizontal, 24)
                    .padding(.top, 8)

                Spacer()

                Button(action: onComplete) {
                    Text("Open CalmNow")
                        .font(CalmType.headline)
                        .foregroundStyle(AppColors.deepTeal)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, CalmSpace.lg)
                        .background(.white)
                        .clipShape(RoundedRectangle(cornerRadius: CalmRadius.lg))
                }
                .buttonStyle(CalmPressStyle())
                .padding(.horizontal, 30)

                VStack(spacing: 6) {
                    Text("By continuing you agree to our")
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.85))
                    HStack(spacing: 6) {
                        Link("Privacy Policy", destination: URL(string: "https://vertexlabsolutions.com/privacy")!)
                        Text("and").foregroundStyle(.white.opacity(0.85))
                        Link("Terms of Use", destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!)
                    }
                    .font(.caption2.bold())
                    .foregroundStyle(.white)
                    Text("Not medical advice — call 911 in an emergency.")
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.85))
                }
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
                .padding(.bottom, 24)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                checkScale = 1.0
                checkOpacity = 1.0
            }
            HapticService.shared.playDoubleTap()
        }
    }

    private var quickStartCards: some View {
        HStack(spacing: 10) {
            quickStartCard(icon: "lungs.fill", title: "SOS\nBreathing")
            quickStartCard(icon: "heart.text.square", title: "Daily\nCheck-In")
            quickStartCard(icon: "square.grid.2x2.fill", title: "All\nTools")
        }
    }

    private func quickStartCard(icon: String, title: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(.white)
            Text(title)
                .font(.caption.bold())
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, minHeight: 80)
        .background(.white.opacity(0.15))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Shared subviews

private func choiceCard(
    icon: String,
    title: String,
    subtitle: String?,
    isSelected: Bool,
    action: @escaping () -> Void
) -> some View {
    Button(action: action) {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(isSelected ? .white.opacity(0.25) : AppColors.deepTeal.opacity(0.1))
                    .frame(width: 44, height: 44)
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(isSelected ? .white : AppColors.deepTeal)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.bold())
                    .foregroundStyle(isSelected ? .white : .primary)
                if let s = subtitle {
                    Text(s)
                        .font(.caption)
                        .foregroundStyle(isSelected ? .white.opacity(0.85) : .secondary)
                }
            }
            Spacer()
            if isSelected {
                Image(systemName: "checkmark")
                    .font(.subheadline.bold())
                    .foregroundStyle(.white)
            }
        }
        .padding(14)
        .background(isSelected ? AnyShapeStyle(AppColors.deepTeal) : AnyShapeStyle(Color(.secondarySystemBackground)))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
    .buttonStyle(.plain)
}

private func primaryButton(_ title: String, enabled: Bool, action: @escaping () -> Void) -> some View {
    CalmPrimaryButton(title: title, enabled: enabled, action: action)
}
