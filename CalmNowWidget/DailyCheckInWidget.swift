import WidgetKit
import SwiftUI

struct DailyCheckInWidget: Widget {
    let kind: String = "DailyCheckInWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: CheckInProvider()) { entry in
            DailyCheckInWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Daily Check-In")
        .description("Log your anxiety level each day.")
        .supportedFamilies([.systemSmall, .accessoryRectangular])
    }
}

struct CheckInEntry: TimelineEntry {
    let date: Date
    let didCheckInToday: Bool
}

struct CheckInProvider: TimelineProvider {
    func placeholder(in context: Context) -> CheckInEntry {
        CheckInEntry(date: Date(), didCheckInToday: false)
    }
    func getSnapshot(in context: Context, completion: @escaping (CheckInEntry) -> Void) {
        completion(CheckInEntry(date: Date(), didCheckInToday: false))
    }
    func getTimeline(in context: Context, completion: @escaping (Timeline<CheckInEntry>) -> Void) {
        let nextRefresh = Calendar.current.startOfDay(for: Date()).addingTimeInterval(60 * 60 * 24)
        let entry = CheckInEntry(date: Date(), didCheckInToday: hasCheckedInToday())
        completion(Timeline(entries: [entry], policy: .after(nextRefresh)))
    }

    private func hasCheckedInToday() -> Bool {
        // Reads a flag the main app writes via App Group when a check-in is saved.
        let groupID = "group.com.vertexlabsolutions.panicpal"
        let key = "calmnow.lastCheckInDay"
        guard let defaults = UserDefaults(suiteName: groupID) else { return false }
        let today = Calendar.current.startOfDay(for: Date())
        let stored = defaults.double(forKey: key)
        return stored > 0 && Calendar.current.isDate(Date(timeIntervalSince1970: stored), inSameDayAs: today)
    }
}

struct DailyCheckInWidgetView: View {
    let entry: CheckInEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        switch family {
        case .accessoryRectangular: rectangular
        default: standard
        }
    }

    private var standard: some View {
        Link(destination: URL(string: "calmnow://checkin")!) {
            VStack(spacing: 6) {
                Image(systemName: entry.didCheckInToday ? "checkmark.circle.fill" : "heart.text.square")
                    .font(.system(size: 32))
                    .foregroundStyle(.white)
                Text(entry.didCheckInToday ? "Checked In" : "Daily Check-In")
                    .font(.subheadline.bold())
                    .foregroundStyle(.white)
                Text(entry.didCheckInToday ? "See you tomorrow" : "Tap to log mood")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.85))
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding()
            .background(
                LinearGradient(
                    colors: [Color(red: 0.91, green: 0.84, blue: 0.96),
                             Color(red: 0.05, green: 0.45, blue: 0.47)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                )
            )
        }
    }

    private var rectangular: some View {
        Link(destination: URL(string: "calmnow://checkin")!) {
            HStack {
                Image(systemName: entry.didCheckInToday ? "checkmark.circle.fill" : "heart.text.square")
                VStack(alignment: .leading) {
                    Text(entry.didCheckInToday ? "Checked In" : "Daily Check-In")
                        .font(.headline)
                    Text(entry.didCheckInToday ? "Tomorrow's prompt soon" : "Tap to log today's anxiety")
                        .font(.caption)
                }
            }
        }
    }
}
