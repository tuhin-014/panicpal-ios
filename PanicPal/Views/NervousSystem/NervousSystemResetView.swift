import SwiftUI

/// Composite "Nervous System Reset" flow that bundles existing techniques
/// under the trending vagal/somatic terminology:
///   Physiological Sigh (vagal brake) → Cold Splash cue (dive reflex) → Box Breathing (vagal tone)
/// Targets the high-opportunity ASO keywords: nervous system regulation, vagus nerve, somatic.
struct NervousSystemResetView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var step: Step = .intro
    @State private var phaseScale: CGFloat = 0.6
    @State private var phaseLabel: String = "Get ready"
    @State private var phaseRemaining: Double = 0
    @State private var phaseTimer: Timer?

    enum Step: Int, CaseIterable {
        case intro
        case sigh1
        case sigh2
        case exhale
        case dive
        case box
        case done

        var title: String {
            switch self {
            case .intro:  return "Nervous System Reset"
            case .sigh1:  return "Inhale slowly"
            case .sigh2:  return "Top up — second inhale"
            case .exhale: return "Long exhale"
            case .dive:   return "Splash cold water"
            case .box:    return "Box breathe to settle"
            case .done:   return "Reset complete"
            }
        }

        var subtitle: String {
            switch self {
            case .intro:  return "A 60-second protocol from Stanford research. Activates your vagal brake to drop heart rate fast."
            case .sigh1:  return "Through your nose. Fill 80% of your lungs."
            case .sigh2:  return "Sharp small inhale on top of the first. This is the physiological sigh."
            case .exhale: return "Slow, long exhale through the mouth. Twice as long as the inhale."
            case .dive:   return "Optional but powerful. Cold on the face triggers the mammalian dive reflex — instant vagal stimulation."
            case .box:    return "4 in. 4 hold. 4 out. 4 hold. Three rounds."
            case .done:   return "Your parasympathetic nervous system is now in the driver's seat. You can return to your day."
            }
        }
    }

    var body: some View {
        ZStack {
            SessionBackground(theme: .teal).ignoresSafeArea()

            VStack(spacing: 0) {
                topBar
                Spacer(minLength: 0)
                content
                Spacer(minLength: 0)
                bottomBar
            }
        }
        .preferredColorScheme(.dark)
        .onDisappear { phaseTimer?.invalidate() }
    }

    // MARK: - Top bar

    private var topBar: some View {
        HStack {
            Button { dismiss() } label: {
                Image(systemName: "xmark")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.7))
                    .padding(8)
                    .background(.white.opacity(0.10))
                    .clipShape(Circle())
            }
            Spacer()
            if step != .intro && step != .done {
                Text("Step \(step.rawValue) of \(Step.allCases.count - 2)")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.white.opacity(0.7))
            }
        }
        .padding(.horizontal, CalmSpace.xl)
        .padding(.top, CalmSpace.md)
    }

    // MARK: - Content

    @ViewBuilder
    private var content: some View {
        VStack(spacing: CalmSpace.xl) {
            // Animated visual that maps to each step
            visual
                .frame(width: 280, height: 280)

            VStack(spacing: CalmSpace.sm) {
                Text(step.title)
                    .font(.system(.title, design: .rounded, weight: .semibold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                Text(step.subtitle)
                    .font(CalmType.subheadline)
                    .foregroundStyle(.white.opacity(0.85))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, CalmSpace.xl)
            }

            if step != .intro && step != .done {
                Text("\(Int(ceil(phaseRemaining)))")
                    .font(.system(size: 56, weight: .ultraLight, design: .rounded))
                    .foregroundStyle(.white)
                    .contentTransition(.numericText())
                    .monospacedDigit()
            }
        }
    }

    @ViewBuilder
    private var visual: some View {
        ZStack {
            switch step {
            case .intro:
                Image(systemName: "waveform.path.ecg.rectangle.fill")
                    .font(.system(size: 70))
                    .foregroundStyle(.white)
                    .symbolRenderingMode(.hierarchical)
            case .sigh1, .sigh2, .exhale, .box:
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [.cyan.opacity(0.5), Color(red: 0.04, green: 0.40, blue: 0.45), .clear],
                            center: .center, startRadius: 10, endRadius: 140
                        )
                    )
                    .scaleEffect(phaseScale)
                    .blur(radius: 10)
                Circle()
                    .stroke(.white.opacity(0.7), lineWidth: 2)
                    .frame(width: 200, height: 200)
                    .scaleEffect(phaseScale)
            case .dive:
                Image(systemName: "drop.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(.cyan)
                    .symbolEffect(.bounce, value: phaseRemaining)
            case .done:
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(.white)
            }
        }
    }

    // MARK: - Bottom bar

    private var bottomBar: some View {
        VStack(spacing: CalmSpace.sm) {
            primaryButton
            if step != .intro && step != .done {
                Button("Skip step") {
                    advanceStep()
                }
                .font(.caption)
                .foregroundStyle(.white.opacity(0.6))
            }
        }
        .padding(.horizontal, CalmSpace.xl)
        .padding(.bottom, CalmSpace.xxl)
    }

    @ViewBuilder
    private var primaryButton: some View {
        switch step {
        case .intro:
            Button {
                start()
            } label: {
                Text("Begin 60-Second Reset")
                    .font(CalmType.headline)
                    .foregroundStyle(Color(red: 0.04, green: 0.25, blue: 0.30))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, CalmSpace.lg)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: CalmRadius.lg))
            }
            .buttonStyle(CalmPressStyle())
        case .done:
            Button {
                dismiss()
            } label: {
                Text("Done")
                    .font(CalmType.headline)
                    .foregroundStyle(Color(red: 0.04, green: 0.25, blue: 0.30))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, CalmSpace.lg)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: CalmRadius.lg))
            }
            .buttonStyle(CalmPressStyle())
        case .dive:
            Button {
                advanceStep()
            } label: {
                Text("Done — Continue")
                    .font(CalmType.headline)
                    .foregroundStyle(Color(red: 0.04, green: 0.25, blue: 0.30))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, CalmSpace.lg)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: CalmRadius.lg))
            }
            .buttonStyle(CalmPressStyle())
        default:
            EmptyView()
        }
    }

    // MARK: - Step engine

    private func start() {
        runStep(.sigh1)
    }

    private func runStep(_ next: Step) {
        phaseTimer?.invalidate()
        step = next

        let duration: Double
        let target: CGFloat
        let haptic: () -> Void

        switch next {
        case .intro: return
        case .sigh1:
            duration = 4
            target = 1.0
            haptic = { HapticService.shared.playTap(intensity: 0.5) }
        case .sigh2:
            duration = 1.5
            target = 1.15
            haptic = { HapticService.shared.playTap(intensity: 0.7) }
        case .exhale:
            duration = 6
            target = 0.5
            haptic = { HapticService.shared.playTap(intensity: 0.4) }
        case .dive:
            // No timer — wait for user to tap "Done — Continue"
            phaseRemaining = 0
            HapticService.shared.playDoubleTap()
            return
        case .box:
            // Simple combined countdown (run 3 rounds of 4-4-4-4 = 48s)
            duration = 48
            target = 1.0
            haptic = { HapticService.shared.playTap(intensity: 0.5) }
        case .done:
            HapticService.shared.playDoubleTap()
            return
        }

        haptic()
        phaseRemaining = duration
        withAnimation(.easeInOut(duration: duration)) {
            phaseScale = target
        }

        phaseTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            Task { @MainActor in
                phaseRemaining -= 0.1
                if phaseRemaining <= 0 {
                    phaseTimer?.invalidate()
                    advanceStep()
                }
            }
        }
    }

    private func advanceStep() {
        phaseTimer?.invalidate()
        let order: [Step] = [.intro, .sigh1, .sigh2, .exhale, .dive, .box, .done]
        guard let i = order.firstIndex(of: step), i + 1 < order.count else { return }
        runStep(order[i + 1])
    }
}
