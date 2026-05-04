import SwiftUI
import SwiftData

struct BreathingView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel = BreathingViewModel()
    @State private var showJournalPrompt = false

    var initialPattern: BreathingPattern = .fourSevenEight
    var sessionDuration: Double = 300
    var hapticEnabled: Bool = true
    var hapticIntensity: HapticLevel = .medium

    var body: some View {
        ZStack {
            BreathingBackground(scale: viewModel.circleScale, phase: viewModel.phaseName)
                .ignoresSafeArea()

            if viewModel.showCompletion {
                completionView
            } else {
                breathingContent
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            viewModel.start(
                pattern: initialPattern,
                duration: sessionDuration,
                haptic: hapticEnabled,
                intensity: hapticIntensity
            )
        }
        .onDisappear {
            viewModel.stop()
        }
        .sheet(isPresented: $showJournalPrompt) {
            JournalEntryView(technique: "Breathing")
        }
    }

    private var breathingContent: some View {
        VStack(spacing: 0) {
            topBar
            Spacer()
            BreathingOrb(
                scale: viewModel.circleScale,
                phaseName: viewModel.phaseName,
                phaseTimeRemaining: viewModel.phaseTimeRemaining,
                phaseProgress: phaseProgress
            )
            .gesture(
                DragGesture(minimumDistance: 50)
                    .onEnded { value in
                        if value.translation.width < -50 {
                            viewModel.switchPattern(direction: 1)
                            HapticService.shared.playTap(intensity: 0.5)
                        } else if value.translation.width > 50 {
                            viewModel.switchPattern(direction: -1)
                            HapticService.shared.playTap(intensity: 0.5)
                        }
                    }
            )
            Spacer()
            bottomBar
        }
    }

    private var topBar: some View {
        VStack(spacing: 6) {
            Button {
                viewModel.complete()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "xmark")
                        .font(.subheadline.weight(.semibold))
                }
                .foregroundStyle(.white.opacity(0.6))
                .padding(8)
                .background(.white.opacity(0.1))
                .clipShape(Circle())
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
            .padding(.horizontal, 20)
            .padding(.top, 12)

            Text(viewModel.currentPattern.displayName)
                .font(.system(.title3, design: .rounded, weight: .medium))
                .foregroundStyle(.white)
                .padding(.top, 4)

            Text(viewModel.currentPattern.description)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.65))
        }
    }

    private var bottomBar: some View {
        VStack(spacing: 14) {
            HStack(spacing: 6) {
                Image(systemName: "clock")
                    .font(.caption2)
                Text(formatTime(viewModel.totalTimeRemaining))
                    .font(.caption.monospacedDigit())
            }
            .foregroundStyle(.white.opacity(0.7))

            Text("Swipe ← → to change pattern")
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.4))

            Button {
                viewModel.complete()
                HapticService.shared.playDoubleTap()
            } label: {
                Text("End Session")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 22).padding(.vertical, 10)
                    .background(.white.opacity(0.12))
                    .clipShape(Capsule())
            }
            .padding(.bottom, 30)
        }
    }

    private var phaseProgress: Double {
        guard viewModel.phases.indices.contains(viewModel.currentPhaseIndex) else { return 0 }
        let phase = viewModel.phases[viewModel.currentPhaseIndex]
        guard phase.duration > 0 else { return 0 }
        return 1.0 - (viewModel.phaseTimeRemaining / phase.duration)
    }

    private var completionView: some View {
        CompletionView(
            sessionSeconds: Int(viewModel.sessionDuration - viewModel.totalTimeRemaining),
            patternName: viewModel.currentPattern.displayName,
            onLog: {
                logSession()
                showJournalPrompt = true
            },
            onDone: {
                logSession()
                dismiss()
            }
        )
    }

    private func logSession() {
        let session = BreathingSession(
            pattern: viewModel.currentPattern,
            durationSeconds: Int(viewModel.sessionDuration - viewModel.totalTimeRemaining),
            completed: viewModel.totalTimeRemaining <= 0
        )
        modelContext.insert(session)
        try? modelContext.save()
    }

    private func formatTime(_ seconds: Double) -> String {
        let mins = Int(max(0, seconds)) / 60
        let secs = Int(max(0, seconds)) % 60
        return String(format: "%d:%02d", mins, secs)
    }
}

// MARK: - Background

private struct BreathingBackground: View {
    let scale: CGFloat
    let phase: String

    var body: some View {
        ZStack {
            // Base gradient — subtly shifts depending on phase
            LinearGradient(
                colors: gradientColors,
                startPoint: .top,
                endPoint: .bottom
            )

            // Soft radial glow behind the orb that breathes with it
            RadialGradient(
                colors: [Color.white.opacity(0.18), Color.white.opacity(0)],
                center: .center,
                startRadius: 0,
                endRadius: 280 * scale
            )
            .blur(radius: 40)
            .blendMode(.plusLighter)
            .animation(.easeInOut(duration: 2), value: scale)
        }
    }

    private var gradientColors: [Color] {
        switch phase {
        case "Inhale":
            return [
                Color(red: 0.07, green: 0.27, blue: 0.30),
                Color(red: 0.04, green: 0.15, blue: 0.18)
            ]
        case "Exhale":
            return [
                Color(red: 0.10, green: 0.20, blue: 0.32),
                Color(red: 0.05, green: 0.12, blue: 0.20)
            ]
        default:
            return [
                Color(red: 0.06, green: 0.22, blue: 0.26),
                Color(red: 0.03, green: 0.10, blue: 0.14)
            ]
        }
    }
}

// MARK: - The Orb

private struct BreathingOrb: View {
    let scale: CGFloat
    let phaseName: String
    let phaseTimeRemaining: Double
    let phaseProgress: Double

    var body: some View {
        ZStack {
            particleRing
            outerGlow
            middleHalo
            mainOrb
            highlight
            progressRing
            phaseLabel
        }
        .frame(width: 320, height: 320)
    }

    // 8 small dots arranged around the orb, scaling with the breath
    private var particleRing: some View {
        ForEach(0..<8, id: \.self) { i in
            let angle = Double(i) / 8.0 * 2 * .pi
            let radius: CGFloat = 175
            Circle()
                .fill(Color.white.opacity(0.5))
                .frame(width: 5, height: 5)
                .offset(
                    x: cos(angle) * radius * scale,
                    y: sin(angle) * radius * scale
                )
                .opacity(0.3 + 0.5 * scale)
        }
    }

    private var outerGlow: some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [Color.cyan.opacity(0.55), .clear],
                    center: .center,
                    startRadius: 60,
                    endRadius: 200
                )
            )
            .frame(width: 320, height: 320)
            .blur(radius: 40)
            .scaleEffect(scale * 1.05)
            .opacity(0.7)
    }

    private var middleHalo: some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [Color.teal.opacity(0.5), Color.purple.opacity(0.25), .clear],
                    center: .center,
                    startRadius: 30,
                    endRadius: 160
                )
            )
            .frame(width: 280, height: 280)
            .blur(radius: 18)
            .scaleEffect(scale * 1.0)
    }

    private var mainOrb: some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [
                        Color(red: 0.32, green: 0.78, blue: 0.78),
                        Color(red: 0.07, green: 0.45, blue: 0.47),
                        Color(red: 0.04, green: 0.25, blue: 0.30)
                    ],
                    center: UnitPoint(x: 0.4, y: 0.35),
                    startRadius: 5,
                    endRadius: 130
                )
            )
            .frame(width: 220, height: 220)
            .scaleEffect(scale)
            .shadow(color: Color.teal.opacity(0.6), radius: 30, x: 0, y: 0)
    }

    // Inner highlight for 3D-ish glass feel
    private var highlight: some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [Color.white.opacity(0.45), .clear],
                    center: .center,
                    startRadius: 0,
                    endRadius: 50
                )
            )
            .frame(width: 80, height: 80)
            .offset(x: -40, y: -50)
            .scaleEffect(scale)
            .blur(radius: 4)
    }

    private var progressRing: some View {
        Circle()
            .trim(from: 0, to: max(0.001, min(phaseProgress, 1.0)))
            .stroke(
                Color.white.opacity(0.85),
                style: StrokeStyle(lineWidth: 3, lineCap: .round)
            )
            .frame(width: 250, height: 250)
            .rotationEffect(.degrees(-90))
            .scaleEffect(scale)
            .animation(.linear(duration: 0.1), value: phaseProgress)
    }

    private var phaseLabel: some View {
        VStack(spacing: 6) {
            Text(phaseName.uppercased())
                .font(.system(.subheadline, design: .rounded, weight: .semibold))
                .tracking(3)
                .foregroundStyle(.white.opacity(0.85))

            Text("\(Int(ceil(max(0, phaseTimeRemaining))))")
                .font(.system(size: 80, weight: .ultraLight, design: .rounded))
                .foregroundStyle(.white)
                .contentTransition(.numericText())
                .animation(.easeOut(duration: 0.2), value: Int(ceil(phaseTimeRemaining)))
        }
    }
}

// MARK: - Completion

private struct CompletionView: View {
    let sessionSeconds: Int
    let patternName: String
    let onLog: () -> Void
    let onDone: () -> Void

    @State private var revealed = false

    var body: some View {
        VStack(spacing: 28) {
            Spacer()

            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [.teal.opacity(0.4), .clear],
                            center: .center,
                            startRadius: 10,
                            endRadius: 140
                        )
                    )
                    .frame(width: 220, height: 220)
                    .blur(radius: 20)
                    .scaleEffect(revealed ? 1.0 : 0.4)

                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 92))
                    .foregroundStyle(.white)
                    .shadow(color: .teal.opacity(0.5), radius: 20)
                    .scaleEffect(revealed ? 1.0 : 0.4)
                    .opacity(revealed ? 1.0 : 0.0)
            }

            VStack(spacing: 8) {
                Text("Nicely done.")
                    .font(.system(.largeTitle, design: .rounded, weight: .medium))
                    .foregroundStyle(.white)
                Text("\(formatMinutes(sessionSeconds)) of \(patternName)")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.75))
            }
            .opacity(revealed ? 1.0 : 0.0)
            .offset(y: revealed ? 0 : 12)

            Spacer()

            VStack(spacing: 10) {
                Button(action: onLog) {
                    Text("Log in Journal")
                        .font(.headline)
                        .foregroundStyle(Color(red: 0.04, green: 0.25, blue: 0.30))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                Button(action: onDone) {
                    Text("Done")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.8))
                        .padding(.vertical, 8)
                }
            }
            .padding(.horizontal, 30)
            .padding(.bottom, 30)
            .opacity(revealed ? 1.0 : 0.0)
        }
        .onAppear {
            withAnimation(.spring(response: 0.55, dampingFraction: 0.7)) {
                revealed = true
            }
            HapticService.shared.playDoubleTap()
        }
    }

    private func formatMinutes(_ seconds: Int) -> String {
        if seconds < 60 { return "\(seconds)s" }
        let m = seconds / 60
        let s = seconds % 60
        return s == 0 ? "\(m) min" : "\(m) min \(s)s"
    }
}
