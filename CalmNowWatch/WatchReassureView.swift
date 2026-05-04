import SwiftUI

struct WatchReassureView: View {
    @State private var index: Int = Int.random(in: 0..<WatchReassuranceMessages.all.count)

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                Image(systemName: "quote.bubble.fill")
                    .font(.title3)
                    .foregroundStyle(.teal)
                Text(WatchReassuranceMessages.all[index])
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 4)
                Button {
                    var next = Int.random(in: 0..<WatchReassuranceMessages.all.count)
                    if next == index { next = (next + 1) % WatchReassuranceMessages.all.count }
                    index = next
                } label: {
                    Label("Next", systemImage: "arrow.right")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .tint(.teal)
            }
            .padding(.vertical, 4)
        }
        .navigationTitle("Reassure")
    }
}

enum WatchReassuranceMessages {
    /// Subset of the iOS app's reassurance messages, kept short for watch screens.
    static let all: [String] = [
        "This will pass. It always does.",
        "You are safe right now.",
        "Adrenaline, not danger.",
        "In 10 minutes, this is a memory.",
        "Your body is not in danger.",
        "Float through it. Don't fight.",
        "You've survived 100% of these.",
        "Breathe. You've got this.",
        "Panic is uncomfortable, never dangerous.",
        "Your heart is strong. It's doing its job."
    ]
}
