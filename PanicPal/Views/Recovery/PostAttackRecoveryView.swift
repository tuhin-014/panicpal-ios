import SwiftUI

/// Post-Attack Recovery Guide — addresses the "panic attack hangover" empty market.
/// Every other app stops at "your attack is over." The 2-6 hours of exhaustion + shame are ignored.
/// This is a 5-step debrief: validate → hydrate/refuel → self-compassion → debrief → set intention.
struct PostAttackRecoveryView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var stepIndex: Int = 0
    @State private var compassionWord: String = "kind"

    private let steps: [RecoveryStep] = RecoveryStep.all

    var body: some View {
        ZStack {
            SessionBackground(theme: .lavender).ignoresSafeArea()

            VStack(spacing: 0) {
                topBar
                ScrollView {
                    VStack(spacing: CalmSpace.xl) {
                        progressDots
                        currentStep
                    }
                    .padding(.top, CalmSpace.lg)
                    .padding(.bottom, CalmSpace.xxl)
                }
                bottomBar
            }
        }
        .preferredColorScheme(.dark)
    }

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
            Text("AFTER THE ATTACK")
                .font(CalmType.label)
                .tracking(3)
                .foregroundStyle(.white.opacity(0.7))
            Spacer()
            Color.clear.frame(width: 36)
        }
        .padding(.horizontal, CalmSpace.xl)
        .padding(.top, CalmSpace.md)
    }

    private var progressDots: some View {
        HStack(spacing: 6) {
            ForEach(0..<steps.count, id: \.self) { i in
                Capsule()
                    .fill(i <= stepIndex ? .white : .white.opacity(0.25))
                    .frame(width: i == stepIndex ? 22 : 8, height: 6)
                    .animation(CalmAnim.spring, value: stepIndex)
            }
        }
        .padding(.horizontal, CalmSpace.xl)
    }

    private var currentStep: some View {
        let step = steps[stepIndex]
        return VStack(spacing: CalmSpace.lg) {
            ZStack {
                Circle()
                    .fill(.white.opacity(0.12))
                    .frame(width: 110, height: 110)
                Image(systemName: step.icon)
                    .font(.system(size: 50))
                    .foregroundStyle(.white)
            }

            VStack(spacing: CalmSpace.sm) {
                Text(step.title)
                    .font(.system(.title, design: .rounded, weight: .semibold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, CalmSpace.xl)

                Text(step.body)
                    .font(CalmType.subheadline)
                    .foregroundStyle(.white.opacity(0.85))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, CalmSpace.xxl)
            }

            // Special interactive blocks for certain steps
            if stepIndex == 2 { // self-compassion step
                compassionPicker
            }
            if stepIndex == 3 { // debrief — quick checklist
                debriefChecklist
            }
        }
    }

    private var compassionPicker: some View {
        VStack(spacing: CalmSpace.sm) {
            Text("Choose a word for yourself right now:")
                .font(CalmType.caption)
                .foregroundStyle(.white.opacity(0.7))
            HStack(spacing: CalmSpace.sm) {
                ForEach(["kind", "patient", "brave", "soft"], id: \.self) { word in
                    Button {
                        compassionWord = word
                        HapticService.shared.playTap(intensity: 0.4)
                    } label: {
                        Text(word)
                            .font(CalmType.captionBold)
                            .foregroundStyle(compassionWord == word ? Color(red: 0.04, green: 0.2, blue: 0.30) : .white)
                            .padding(.horizontal, CalmSpace.lg)
                            .padding(.vertical, CalmSpace.sm)
                            .background(compassionWord == word ? .white : .white.opacity(0.12))
                            .clipShape(Capsule())
                    }
                    .buttonStyle(CalmPressStyle(scale: 0.95))
                }
            }
            Text("\"I am being \(compassionWord) with myself.\"")
                .font(CalmType.subheadline.italic())
                .foregroundStyle(.white)
                .padding(.top, CalmSpace.sm)
        }
        .padding(CalmSpace.lg)
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: CalmRadius.lg))
        .padding(.horizontal, CalmSpace.xl)
    }

    private var debriefChecklist: some View {
        VStack(alignment: .leading, spacing: CalmSpace.sm) {
            ForEach(["Drink a glass of water", "Eat something warm", "Splash cool water on your face", "Step outside or open a window"], id: \.self) { task in
                HStack(spacing: CalmSpace.sm) {
                    Image(systemName: "circle")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.6))
                    Text(task)
                        .font(CalmType.subheadline)
                        .foregroundStyle(.white.opacity(0.9))
                    Spacer()
                }
            }
        }
        .padding(CalmSpace.lg)
        .background(.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: CalmRadius.lg))
        .padding(.horizontal, CalmSpace.xl)
    }

    private var bottomBar: some View {
        VStack(spacing: CalmSpace.sm) {
            Button {
                advance()
            } label: {
                Text(stepIndex == steps.count - 1 ? "I'm ready to go on with my day" : "Next")
                    .font(CalmType.headline)
                    .foregroundStyle(Color(red: 0.06, green: 0.04, blue: 0.14))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, CalmSpace.lg)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: CalmRadius.lg))
            }
            .buttonStyle(CalmPressStyle())

            if stepIndex > 0 && stepIndex < steps.count - 1 {
                Button("Back") {
                    withAnimation(CalmAnim.standard) { stepIndex -= 1 }
                }
                .font(CalmType.caption)
                .foregroundStyle(.white.opacity(0.7))
            }
        }
        .padding(.horizontal, CalmSpace.xl)
        .padding(.bottom, CalmSpace.xxl)
    }

    private func advance() {
        if stepIndex == steps.count - 1 {
            HapticService.shared.playDoubleTap()
            dismiss()
        } else {
            withAnimation(CalmAnim.standard) { stepIndex += 1 }
            HapticService.shared.playTap(intensity: 0.4)
        }
    }
}

private struct RecoveryStep {
    let icon: String
    let title: String
    let body: String

    static let all: [RecoveryStep] = [
        RecoveryStep(
            icon: "heart.fill",
            title: "What you just did was hard.",
            body: "You survived a panic attack. That is real and exhausting. Your nervous system flooded your body with adrenaline and cortisol — there is going to be a hangover. That is biology, not weakness."
        ),
        RecoveryStep(
            icon: "drop.fill",
            title: "Refuel your body.",
            body: "Adrenaline burns through your blood sugar. Most people skip this step and wonder why they feel awful for hours. Drink water. Eat something warm and salty. Your hands may shake — that is normal."
        ),
        RecoveryStep(
            icon: "hands.sparkles.fill",
            title: "Now, self-compassion.",
            body: "You will be tempted to feel shame, embarrassment, or anger at yourself for \"being weak.\" That is a story your brain is telling you, not a fact. The same brain that just panicked is now judging the panic."
        ),
        RecoveryStep(
            icon: "checklist",
            title: "Quick body debrief.",
            body: "Tend to the body before the mind catches up. These small acts signal safety to your nervous system."
        ),
        RecoveryStep(
            icon: "arrow.up.heart.fill",
            title: "Set one tiny intention.",
            body: "You don't need to crush the rest of your day. One small thing. Make a cup of tea. Walk to the mailbox. Reply to one text. The smallest step out of survival mode is enough."
        )
    ]
}
