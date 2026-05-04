import SwiftUI

/// Hold-to-call button for emergency / crisis numbers.
/// Prevents accidental dials (a real complaint we found in panic-app reviews).
/// Tap shows a confirmation. Long-press (~1.0s) calls directly with a progress ring.
struct SOSCallButton: View {
    let title: String
    let subtitle: String?
    var icon: String = "phone.fill"
    var background: Color = AppColors.warmCoral
    var foreground: Color = .white
    /// The phone number to dial (digits only or formatted — sanitized internally)
    let number: String

    @State private var holdProgress: CGFloat = 0
    @State private var isPressing: Bool = false
    @State private var holdTimer: Timer?
    @State private var showTapConfirm: Bool = false

    private let holdDuration: Double = 1.0

    var body: some View {
        Button {
            // Tap fallback shows alert — accessible path
            showTapConfirm = true
        } label: {
            buttonContent
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            LongPressGesture(minimumDuration: holdDuration)
                .onChanged { _ in
                    startHold()
                }
                .onEnded { _ in
                    completeHold()
                }
        )
        .onChange(of: isPressing) { _, newValue in
            if !newValue { cancelHold() }
        }
        .alert("\(title)?", isPresented: $showTapConfirm) {
            Button("Cancel", role: .cancel) { }
            Button("Call", role: .destructive) {
                EmergencyNumbers.dial(number)
            }
        } message: {
            Text("This will dial \(number). For accidental taps, use the cancel button. To call directly, hold the button next time.")
        }
    }

    private var buttonContent: some View {
        ZStack {
            RoundedRectangle(cornerRadius: CalmRadius.lg)
                .fill(background.opacity(0.18))
                .overlay(
                    GeometryReader { geo in
                        RoundedRectangle(cornerRadius: CalmRadius.lg)
                            .fill(background)
                            .frame(width: geo.size.width * holdProgress)
                    }
                )

            HStack(spacing: CalmSpace.md) {
                Image(systemName: icon)
                    .font(.title3)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(CalmType.headline)
                    if let subtitle {
                        Text(holdProgress > 0.05 ? "Hold to call…" : subtitle)
                            .font(CalmType.caption)
                            .opacity(0.85)
                    }
                }
                Spacer()
                if holdProgress > 0.05 {
                    Text("\(Int(holdProgress * 100))%")
                        .font(.caption.monospacedDigit())
                        .opacity(0.85)
                }
            }
            .foregroundStyle(foreground)
            .padding(CalmSpace.lg)
        }
        .clipShape(RoundedRectangle(cornerRadius: CalmRadius.lg))
        .scaleEffect(holdProgress > 0.05 ? 0.985 : 1.0)
        .animation(.easeOut(duration: 0.12), value: holdProgress)
    }

    // MARK: - Hold lifecycle

    private func startHold() {
        guard !isPressing else { return }
        isPressing = true
        holdProgress = 0
        HapticService.shared.playTap(intensity: 0.5)

        holdTimer?.invalidate()
        let tickInterval = 0.05
        holdTimer = Timer.scheduledTimer(withTimeInterval: tickInterval, repeats: true) { _ in
            Task { @MainActor in
                holdProgress += CGFloat(tickInterval / holdDuration)
                if holdProgress >= 1.0 {
                    holdProgress = 1.0
                    holdTimer?.invalidate()
                    holdTimer = nil
                    completeHold()
                }
            }
        }
    }

    private func completeHold() {
        isPressing = false
        if holdProgress >= 1.0 {
            HapticService.shared.playDoubleTap()
            EmergencyNumbers.dial(number)
        }
        holdProgress = 0
    }

    private func cancelHold() {
        holdTimer?.invalidate()
        holdTimer = nil
        withAnimation(.easeOut(duration: 0.18)) { holdProgress = 0 }
    }
}
