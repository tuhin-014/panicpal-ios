import SwiftUI

/// Library of body-based (somatic) exercises that activate the parasympathetic nervous system.
/// Free feature — drives discovery for the high-opportunity "somatic exercises app" keyword cluster.
struct SomaticExercisesView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedExercise: SomaticExercise?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: CalmSpace.lg) {
                    intro
                    LazyVStack(spacing: CalmSpace.md) {
                        ForEach(SomaticExercise.all) { exercise in
                            Button {
                                selectedExercise = exercise
                            } label: {
                                exerciseRow(exercise)
                            }
                            .buttonStyle(CalmPressStyle(scale: 0.98))
                        }
                    }
                }
                .padding(.horizontal, CalmSpace.xl)
                .padding(.bottom, CalmSpace.xxxl)
            }
            .background(AppColors.safetyWhite)
            .navigationTitle("Somatic Exercises")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss() } label: { Image(systemName: "xmark") }
                }
            }
            .fullScreenCover(item: $selectedExercise) { exercise in
                SomaticExercisePlayerView(exercise: exercise)
            }
        }
    }

    private var intro: some View {
        VStack(alignment: .leading, spacing: CalmSpace.sm) {
            Text("Body-based techniques that activate your parasympathetic nervous system. Faster than thinking your way out of anxiety.")
                .font(CalmType.subheadline)
                .foregroundStyle(AppColors.textSecondary)
        }
        .padding(.top, CalmSpace.sm)
    }

    private func exerciseRow(_ exercise: SomaticExercise) -> some View {
        HStack(spacing: CalmSpace.md) {
            ZStack {
                Circle()
                    .fill(exercise.theme.accent.opacity(0.18))
                    .frame(width: 56, height: 56)
                Image(systemName: exercise.icon)
                    .font(.title2)
                    .foregroundStyle(exercise.theme.accent)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(exercise.name)
                    .font(CalmType.headline)
                    .foregroundStyle(.primary)
                Text(exercise.shortDescription)
                    .font(CalmType.caption)
                    .foregroundStyle(AppColors.textSecondary)
                    .lineLimit(2)
            }
            Spacer(minLength: 0)
            VStack(spacing: 2) {
                Text("\(exercise.durationSeconds)s")
                    .font(.caption.monospacedDigit().bold())
                    .foregroundStyle(AppColors.deepTeal)
                Image(systemName: "chevron.right")
                    .font(.caption2)
                    .foregroundStyle(AppColors.textSecondary)
            }
        }
        .padding(CalmSpace.lg)
        .background(AppColors.surface)
        .clipShape(RoundedRectangle(cornerRadius: CalmRadius.lg))
        .shadow(color: .black.opacity(0.04), radius: 4)
    }
}

// MARK: - Model

struct SomaticExercise: Identifiable, Hashable {
    let id: String
    let name: String
    let icon: String
    let shortDescription: String
    let benefit: String
    let instructions: [String]
    let durationSeconds: Int
    let beatSeconds: Double      // tempo of guided pulses
    let theme: SessionBackground.Theme

    static let all: [SomaticExercise] = [
        SomaticExercise(
            id: "butterfly_hug",
            name: "Butterfly Hug",
            icon: "person.2.crop.square.stack",
            shortDescription: "Bilateral tapping to settle a flooded nervous system",
            benefit: "Used in EMDR therapy. Alternating left/right stimulation calms the threat-response system.",
            instructions: [
                "Cross your arms over your chest.",
                "Place each hand on the opposite shoulder.",
                "Slowly tap left, then right, then left — like butterfly wings."
            ],
            durationSeconds: 60,
            beatSeconds: 1.0,
            theme: .lavender
        ),
        SomaticExercise(
            id: "body_shake",
            name: "Body Shake",
            icon: "wind",
            shortDescription: "Discharge stored tension your body is holding",
            benefit: "Animals shake to discharge fight/flight chemicals after a threat. Same biology in humans.",
            instructions: [
                "Stand up. Plant your feet.",
                "Start shaking your hands, then arms, then your whole body.",
                "Loose jaw. Loose shoulders. Let it be silly."
            ],
            durationSeconds: 60,
            beatSeconds: 0.4,
            theme: .coral
        ),
        SomaticExercise(
            id: "jaw_release",
            name: "Jaw Release",
            icon: "face.smiling",
            shortDescription: "Unclench the jaw — anxiety lives here",
            benefit: "The jaw stores chronic tension. Releasing it sends a 'safe' signal up the vagus nerve.",
            instructions: [
                "Drop your jaw open as far as comfortable.",
                "Wiggle it side to side gently.",
                "Then let it hang loose. Tongue rests on the floor of your mouth."
            ],
            durationSeconds: 45,
            beatSeconds: 1.5,
            theme: .teal
        ),
        SomaticExercise(
            id: "vagus_hum",
            name: "Vagus Hum",
            icon: "waveform",
            shortDescription: "Humming directly stimulates the vagus nerve",
            benefit: "Vibration in the throat tones the vagus nerve. Lowers heart rate and blood pressure within seconds.",
            instructions: [
                "Inhale through your nose for 3 seconds.",
                "Exhale humming any low note — feel the vibration in your chest and skull.",
                "Repeat. Each hum should last as long as your exhale."
            ],
            durationSeconds: 60,
            beatSeconds: 5.0,
            theme: .teal
        ),
        SomaticExercise(
            id: "self_holding",
            name: "Self-Holding",
            icon: "hand.raised.app",
            shortDescription: "Containment when you feel scattered",
            benefit: "Touch on the heart and belly creates the sensation of being held. Releases oxytocin.",
            instructions: [
                "Place one hand on your heart.",
                "Place the other hand on your lower belly.",
                "Feel the warmth. Notice your breath rising and falling under your hands."
            ],
            durationSeconds: 90,
            beatSeconds: 4.0,
            theme: .lavender
        )
    ]
}

// MARK: - Player

struct SomaticExercisePlayerView: View {
    @Environment(\.dismiss) private var dismiss
    let exercise: SomaticExercise

    @State private var remaining: Double
    @State private var pulse: CGFloat = 1.0
    @State private var leftActive: Bool = true   // for bilateral animations
    @State private var sessionTimer: Timer?
    @State private var beatTimer: Timer?
    @State private var done: Bool = false

    init(exercise: SomaticExercise) {
        self.exercise = exercise
        self._remaining = State(initialValue: Double(exercise.durationSeconds))
    }

    var body: some View {
        ZStack {
            SessionBackground(theme: exercise.theme).ignoresSafeArea()

            VStack(spacing: 0) {
                topBar
                Spacer(minLength: 0)
                if done {
                    completionContent
                } else {
                    activeContent
                }
                Spacer(minLength: 0)
                bottomBar
            }
        }
        .preferredColorScheme(.dark)
        .onAppear { start() }
        .onDisappear {
            sessionTimer?.invalidate()
            beatTimer?.invalidate()
        }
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
            Text(exercise.name)
                .font(CalmType.headline)
                .foregroundStyle(.white)
            Spacer()
            // Spacer-balance for the left button
            Color.clear.frame(width: 36)
        }
        .padding(.horizontal, CalmSpace.xl)
        .padding(.top, CalmSpace.md)
    }

    private var activeContent: some View {
        VStack(spacing: CalmSpace.xl) {
            visual
                .frame(width: 280, height: 280)

            Text("\(Int(ceil(remaining)))")
                .font(.system(size: 64, weight: .ultraLight, design: .rounded))
                .foregroundStyle(.white)
                .contentTransition(.numericText())
                .monospacedDigit()

            VStack(spacing: CalmSpace.sm) {
                ForEach(exercise.instructions, id: \.self) { line in
                    Text(line)
                        .font(CalmType.subheadline)
                        .foregroundStyle(.white.opacity(0.9))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, CalmSpace.xl)
                }
            }
        }
    }

    @ViewBuilder
    private var visual: some View {
        switch exercise.id {
        case "butterfly_hug":
            HStack(spacing: 80) {
                pulseCircle(active: leftActive, color: exercise.theme.accent)
                pulseCircle(active: !leftActive, color: exercise.theme.accent)
            }
        case "body_shake":
            ZStack {
                ForEach(0..<5, id: \.self) { i in
                    Circle()
                        .stroke(exercise.theme.accent.opacity(0.4), lineWidth: 2)
                        .frame(width: 100 + CGFloat(i) * 30, height: 100 + CGFloat(i) * 30)
                        .scaleEffect(pulse)
                }
                Image(systemName: "wind")
                    .font(.system(size: 60))
                    .foregroundStyle(.white)
                    .scaleEffect(pulse)
            }
        case "jaw_release":
            Image(systemName: "face.smiling")
                .font(.system(size: 100))
                .foregroundStyle(.white)
                .scaleEffect(pulse)
        case "vagus_hum":
            ZStack {
                ForEach(0..<3, id: \.self) { i in
                    Circle()
                        .fill(exercise.theme.accent.opacity(0.3 - Double(i) * 0.08))
                        .frame(width: 200, height: 200)
                        .scaleEffect(pulse + CGFloat(i) * 0.1)
                        .blur(radius: 6)
                }
                Image(systemName: "waveform")
                    .font(.system(size: 60))
                    .foregroundStyle(.white)
            }
        case "self_holding":
            VStack(spacing: 0) {
                Image(systemName: "hand.raised.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(.white)
                    .scaleEffect(pulse)
                Image(systemName: "heart.fill")
                    .font(.system(size: 30))
                    .foregroundStyle(exercise.theme.accent)
                    .offset(y: -45)
                    .scaleEffect(pulse)
            }
        default:
            Circle()
                .fill(exercise.theme.accent.opacity(0.5))
                .frame(width: 200, height: 200)
                .scaleEffect(pulse)
        }
    }

    private func pulseCircle(active: Bool, color: Color) -> some View {
        Circle()
            .fill(color.opacity(active ? 0.7 : 0.2))
            .frame(width: active ? 90 : 70, height: active ? 90 : 70)
            .shadow(color: active ? color.opacity(0.6) : .clear, radius: 16)
    }

    private var completionContent: some View {
        VStack(spacing: CalmSpace.lg) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 80))
                .foregroundStyle(.white)
            Text("Nicely done.")
                .font(.system(.largeTitle, design: .rounded, weight: .medium))
                .foregroundStyle(.white)
            Text(exercise.benefit)
                .font(CalmType.subheadline)
                .foregroundStyle(.white.opacity(0.85))
                .multilineTextAlignment(.center)
                .padding(.horizontal, CalmSpace.xxl)
        }
    }

    private var bottomBar: some View {
        VStack(spacing: CalmSpace.sm) {
            Button {
                if done { dismiss() } else { done = true; sessionTimer?.invalidate(); beatTimer?.invalidate(); HapticService.shared.playDoubleTap() }
            } label: {
                Text(done ? "Done" : "End Session")
                    .font(CalmType.headline)
                    .foregroundStyle(Color(red: 0.04, green: 0.20, blue: 0.24))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, CalmSpace.lg)
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: CalmRadius.lg))
            }
            .buttonStyle(CalmPressStyle())
        }
        .padding(.horizontal, CalmSpace.xl)
        .padding(.bottom, CalmSpace.xxl)
    }

    private func start() {
        // Pulse animation
        withAnimation(.easeInOut(duration: exercise.beatSeconds).repeatForever(autoreverses: true)) {
            pulse = 1.15
        }

        // Beat haptics + bilateral toggle
        beatTimer = Timer.scheduledTimer(withTimeInterval: exercise.beatSeconds, repeats: true) { _ in
            Task { @MainActor in
                HapticService.shared.playTap(intensity: 0.45)
                leftActive.toggle()
            }
        }

        // Session countdown
        sessionTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            Task { @MainActor in
                remaining -= 0.1
                if remaining <= 0 {
                    sessionTimer?.invalidate()
                    beatTimer?.invalidate()
                    withAnimation { done = true }
                    HapticService.shared.playDoubleTap()
                }
            }
        }
    }
}
