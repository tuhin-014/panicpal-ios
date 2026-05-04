import WidgetKit
import SwiftUI
#if canImport(ActivityKit)
import ActivityKit

struct BreathingLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: BreathingActivityAttributes.self) { context in
            // Lock screen / banner
            lockScreenView(context: context)
                .activityBackgroundTint(Color(red: 0.05, green: 0.45, blue: 0.47))
                .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: "lungs.fill")
                        .font(.title2)
                        .foregroundStyle(.white)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(formatRemaining(context.state.totalSecondsRemaining))
                        .font(.title3.monospacedDigit())
                        .foregroundStyle(.white)
                }
                DynamicIslandExpandedRegion(.center) {
                    Text(context.state.phaseLabel)
                        .font(.headline)
                        .foregroundStyle(.white)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    ProgressView(value: context.state.totalProgress)
                        .tint(.white)
                }
            } compactLeading: {
                Image(systemName: "lungs.fill").foregroundStyle(.teal)
            } compactTrailing: {
                Text(formatRemaining(context.state.totalSecondsRemaining))
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.teal)
            } minimal: {
                Image(systemName: "lungs.fill").foregroundStyle(.teal)
            }
            .keylineTint(.teal)
        }
    }

    @ViewBuilder
    private func lockScreenView(context: ActivityViewContext<BreathingActivityAttributes>) -> some View {
        VStack(spacing: 10) {
            HStack {
                Image(systemName: "lungs.fill")
                    .foregroundStyle(.white)
                Text(context.attributes.patternName)
                    .font(.subheadline.bold())
                    .foregroundStyle(.white)
                Spacer()
                Text(formatRemaining(context.state.totalSecondsRemaining))
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(.white.opacity(0.9))
            }

            Text(context.state.phaseLabel.uppercased())
                .font(.title2.bold())
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, alignment: .center)

            ProgressView(value: context.state.totalProgress)
                .tint(.white)
        }
        .padding()
    }

    private func formatRemaining(_ seconds: Int) -> String {
        let s = max(0, seconds)
        let m = s / 60
        let r = s % 60
        return String(format: "%d:%02d", m, r)
    }
}
#endif
