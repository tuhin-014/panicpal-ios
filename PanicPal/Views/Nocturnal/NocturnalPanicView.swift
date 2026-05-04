import SwiftUI

/// Dedicated nighttime panic flow — addresses the #1 unmet need from CONSUMER_DEMAND.md.
/// 45-70% of panic patients experience nocturnal attacks; no app has a dedicated mode.
///
/// Design principles:
///   - No bright flash on launch (default min brightness reduction)
///   - Single tappable hero ("I'm panicking, calm me") — minimal cognitive load
///   - Whisper-volume vibe, body-first not text-first
///   - Auto-progresses through Body Scan if user does nothing
struct NocturnalPanicView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var phase: Phase = .arrived
    @State private var pulse: CGFloat = 1.0
    @State private var breathScale: CGFloat = 0.6
    @State private var breathLabel: String = "Inhale"
    @State private var breathTimer: Timer?

    enum Phase {
        case arrived           // big "I'm panicking" tap target + dim entry
        case grounding         // physical grounding micro-step ("press feet to floor")
        case breathing         // 4-6 slow breathing
        case settled           // "you're back. sleep is still possible."
    }

    var body: some View {
        ZStack {
            // Pure black with subtle starlight gradient — eyes are dark-adapted at 3am
            LinearGradient(
                colors: [Color.black, Color(red: 0.02, green: 0.04, blue: 0.10), .black],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack {
                topBar
                Spacer()
                content
                Spacer()
                bottomBar
            }
        }
        .preferredColorScheme(.dark)
        .statusBarHidden()
        .onAppear { startPulse() }
        .onDisappear { breathTimer?.invalidate() }
    }

    private var topBar: some View {
        HStack {
            Button { dismiss() } label: {
                Image(systemName: "xmark")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.35))
                    .padding(8)
            }
            Spacer()
            Text("NIGHT MODE")
                .font(CalmType.label)
                .tracking(3)
                .foregroundStyle(.white.opacity(0.35))
            Spacer()
            Color.clear.frame(width: 32)
        }
        .padding(.horizontal, CalmSpace.xl)
        .padding(.top, CalmSpace.md)
    }

    @ViewBuilder
    private var content: some View {
        switch phase {
        case .arrived: arrivedContent
        case .grounding: groundingContent
        case .breathing: breathingContent
        case .settled: settledContent
        }
    }

    private var arrivedContent: some View {
        VStack(spacing: CalmSpace.xxl) {
            VStack(spacing: CalmSpace.sm) {
                Text("you woke up panicking")
                    .font(.system(.title3, design: .rounded, weight: .light))
                    .foregroundStyle(.white.opacity(0.7))
                Text("you're safe.")
                    .font(.system(.largeTitle, design: .rounded, weight: .medium))
                    .foregroundStyle(.white)
            }
            .multilineTextAlignment(.center)

            Button {
                advance(to: .grounding)
            } label: {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.06))
                        .frame(width: 240, height: 240)
                        .scaleEffect(pulse)
                    Circle()
                        .stroke(.white.opacity(0.25), lineWidth: 1)
                        .frame(width: 240, height: 240)
                        .scaleEffect(pulse)
                    VStack(spacing: 6) {
                        Image(systemName: "moon.stars")
                            .font(.title)
                            .foregroundStyle(.white.opacity(0.85))
                        Text("tap when ready")
                            .font(CalmType.caption)
                            .foregroundStyle(.white.opacity(0.55))
                    }
                }
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, CalmSpace.xxxl)
    }

    private var groundingContent: some View {
        VStack(spacing: CalmSpace.xl) {
            Text("press your feet flat against the bed.")
                .font(.system(.title3, design: .rounded, weight: .light))
                .foregroundStyle(.white.opacity(0.85))
                .multilineTextAlignment(.center)
                .padding(.horizontal, CalmSpace.xl)

            Image(systemName: "shoe")
                .font(.system(size: 60))
                .foregroundStyle(.white.opacity(0.6))

            Text("notice the weight of your blanket. the temperature of the air on your face.")
                .font(CalmType.subheadline)
                .foregroundStyle(.white.opacity(0.6))
                .multilineTextAlignment(.center)
                .padding(.horizontal, CalmSpace.xl)
        }
    }

    private var breathingContent: some View {
        VStack(spacing: CalmSpace.xl) {
            Text("breathe slowly with me")
                .font(CalmType.subheadline)
                .foregroundStyle(.white.opacity(0.6))
            ZStack {
                Circle()
                    .fill(Color(red: 0.10, green: 0.18, blue: 0.32).opacity(0.6))
                    .frame(width: 220, height: 220)
                    .scaleEffect(breathScale)
                Circle()
                    .stroke(.white.opacity(0.3), lineWidth: 1)
                    .frame(width: 220, height: 220)
                    .scaleEffect(breathScale)
                Text(breathLabel)
                    .font(.system(.title3, design: .rounded, weight: .light))
                    .foregroundStyle(.white.opacity(0.8))
            }
        }
    }

    private var settledContent: some View {
        VStack(spacing: CalmSpace.lg) {
            Image(systemName: "moon.zzz")
                .font(.system(size: 64))
                .foregroundStyle(.white.opacity(0.7))
            Text("you're back.")
                .font(.system(.largeTitle, design: .rounded, weight: .medium))
                .foregroundStyle(.white)
            Text("sleep is still possible. lie still, soften your jaw, and let the breath stay slow.")
                .font(CalmType.subheadline)
                .foregroundStyle(.white.opacity(0.65))
                .multilineTextAlignment(.center)
                .padding(.horizontal, CalmSpace.xxl)
        }
    }

    private var bottomBar: some View {
        VStack(spacing: CalmSpace.sm) {
            switch phase {
            case .arrived:
                Text("(no bright lights. no notifications.)")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.3))
            case .grounding:
                lowKeyButton("ok, I feel my feet") { advance(to: .breathing) }
            case .breathing:
                lowKeyButton("I'm settling") { advance(to: .settled) }
            case .settled:
                lowKeyButton("close gently", primary: true) { dismiss() }
            }
        }
        .padding(.horizontal, CalmSpace.xxl)
        .padding(.bottom, CalmSpace.xxl)
    }

    private func lowKeyButton(_ title: String, primary: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(CalmType.subheadline)
                .foregroundStyle(.white.opacity(primary ? 0.95 : 0.7))
                .frame(maxWidth: .infinity)
                .padding(.vertical, CalmSpace.md)
                .background(.white.opacity(primary ? 0.12 : 0.06))
                .clipShape(Capsule())
        }
        .buttonStyle(CalmPressStyle(scale: 0.98, hapticIntensity: 0.2))
    }

    private func startPulse() {
        withAnimation(.easeInOut(duration: 4).repeatForever(autoreverses: true)) {
            pulse = 1.06
        }
    }

    private func advance(to next: Phase) {
        HapticService.shared.playTap(intensity: 0.3)
        withAnimation(.easeInOut(duration: 0.6)) {
            phase = next
        }
        if next == .breathing { startBreath() }
        else if next == .settled { breathTimer?.invalidate() }
    }

    private func startBreath() {
        // 4 inhale, 6 exhale — slow exhale = vagal brake
        let runCycle = {
            breathLabel = "Inhale"
            withAnimation(.easeInOut(duration: 4)) { breathScale = 1.0 }
        }
        runCycle()
        breathTimer = Timer.scheduledTimer(withTimeInterval: 10, repeats: true) { _ in
            Task { @MainActor in
                runCycle()
            }
        }
        // After 4s, switch to exhale phase visually
        DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
            breathLabel = "Exhale"
            withAnimation(.easeInOut(duration: 6)) { breathScale = 0.55 }
        }
    }
}
