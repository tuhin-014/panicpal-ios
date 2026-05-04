import SwiftUI
import WatchKit

struct WatchBreathingView: View {
    enum Pattern { case sos, calm
        var phases: [(label: String, seconds: Int, isInhale: Bool, isExhale: Bool)] {
            switch self {
            case .sos:
                return [("Inhale", 4, true, false),
                        ("Hold", 7, false, false),
                        ("Exhale", 8, false, true)]
            case .calm:
                return [("Inhale", 4, true, false),
                        ("Exhale", 6, false, true)]
            }
        }
        var title: String { self == .sos ? "4-7-8 SOS" : "Quick Calm" }
    }

    @Environment(\.dismiss) private var dismiss
    let pattern: Pattern

    @State private var phaseIndex = 0
    @State private var phaseRemaining: Double = 0
    @State private var totalRemaining: Double = 180
    @State private var scale: CGFloat = 0.5
    @State private var timer: Timer?
    @State private var phaseTimer: Timer?

    private var currentPhase: (label: String, seconds: Int, isInhale: Bool, isExhale: Bool) {
        pattern.phases[phaseIndex % pattern.phases.count]
    }

    var body: some View {
        ZStack {
            LinearGradient(colors: [.teal.opacity(0.4), .black],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            VStack(spacing: 8) {
                Spacer()
                ZStack {
                    Circle()
                        .fill(Color.teal.opacity(0.3))
                        .frame(width: 120, height: 120)
                        .scaleEffect(scale)
                    Text(currentPhase.label.uppercased())
                        .font(.headline.bold())
                        .foregroundStyle(.white)
                }
                Text("\(Int(ceil(phaseRemaining)))")
                    .font(.system(size: 28, weight: .light, design: .rounded))
                    .foregroundStyle(.white.opacity(0.9))
                Spacer()
                Text("Total: \(Int(totalRemaining))s")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.7))
                Button("Stop") { stop(); dismiss() }
                    .buttonStyle(.bordered)
                    .tint(.red)
            }
            .padding()
        }
        .onAppear { start() }
        .onDisappear { stop() }
    }

    private func start() {
        startPhase(0)
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            Task { @MainActor in
                totalRemaining -= 0.1
                if totalRemaining <= 0 {
                    WKInterfaceDevice.current().play(.success)
                    stop()
                    dismiss()
                }
            }
        }
    }

    private func startPhase(_ idx: Int) {
        phaseIndex = idx
        let p = currentPhase
        phaseRemaining = Double(p.seconds)
        let target: CGFloat = p.isInhale ? 1.4 : (p.isExhale ? 0.6 : scale)
        withAnimation(.easeInOut(duration: Double(p.seconds))) {
            scale = target
        }
        if p.isInhale {
            WKInterfaceDevice.current().play(.start)
        } else if p.isExhale {
            WKInterfaceDevice.current().play(.stop)
        } else {
            WKInterfaceDevice.current().play(.click)
        }
        phaseTimer?.invalidate()
        phaseTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            Task { @MainActor in
                phaseRemaining -= 0.1
                if phaseRemaining <= 0 {
                    phaseTimer?.invalidate()
                    startPhase(idx + 1)
                }
            }
        }
    }

    private func stop() {
        timer?.invalidate()
        timer = nil
        phaseTimer?.invalidate()
        phaseTimer = nil
    }
}
