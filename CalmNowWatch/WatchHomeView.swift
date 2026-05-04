import SwiftUI
import WatchKit

struct WatchHomeView: View {
    @State private var showSOS = false
    @State private var showBreathing = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 10) {
                    Button {
                        showSOS = true
                        WKInterfaceDevice.current().play(.notification)
                    } label: {
                        VStack(spacing: 6) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.title2)
                            Text("Panic SOS")
                                .font(.headline.bold())
                            Text("4-7-8 with haptics")
                                .font(.caption2)
                                .opacity(0.85)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.red)

                    Button {
                        showBreathing = true
                    } label: {
                        Label("Quick Calm", systemImage: "lungs.fill")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                    }
                    .buttonStyle(.bordered)
                    .tint(.teal)

                    NavigationLink {
                        WatchReassureView()
                    } label: {
                        Label("Reassure", systemImage: "quote.bubble.fill")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                    }
                    .buttonStyle(.bordered)
                }
                .padding(.horizontal, 4)
            }
            .navigationTitle("CalmNow")
        }
        .fullScreenCover(isPresented: $showSOS) {
            WatchBreathingView(pattern: .sos)
        }
        .fullScreenCover(isPresented: $showBreathing) {
            WatchBreathingView(pattern: .calm)
        }
    }
}
