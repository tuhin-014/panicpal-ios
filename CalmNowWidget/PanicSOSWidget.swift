import WidgetKit
import SwiftUI

struct PanicSOSWidget: Widget {
    let kind: String = "PanicSOSWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SOSProvider()) { entry in
            PanicSOSWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Panic SOS")
        .description("One tap to start guided breathing.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular, .accessoryRectangular])
    }
}

struct SOSEntry: TimelineEntry {
    let date: Date
}

struct SOSProvider: TimelineProvider {
    func placeholder(in context: Context) -> SOSEntry { SOSEntry(date: Date()) }
    func getSnapshot(in context: Context, completion: @escaping (SOSEntry) -> Void) {
        completion(SOSEntry(date: Date()))
    }
    func getTimeline(in context: Context, completion: @escaping (Timeline<SOSEntry>) -> Void) {
        completion(Timeline(entries: [SOSEntry(date: Date())], policy: .never))
    }
}

struct PanicSOSWidgetView: View {
    let entry: SOSEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        switch family {
        case .accessoryCircular: circular
        case .accessoryRectangular: rectangular
        default: standard
        }
    }

    private var standard: some View {
        Link(destination: URL(string: "calmnow://sos")!) {
            VStack(spacing: 8) {
                Image(systemName: "lungs.fill")
                    .font(.system(size: 36))
                    .foregroundStyle(.white)
                Text("SOS Breathe")
                    .font(.headline.bold())
                    .foregroundStyle(.white)
                Text("Tap to start")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.85))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding()
            .background(
                LinearGradient(colors: [Color(red: 0.05, green: 0.45, blue: 0.47),
                                        Color(red: 0.05, green: 0.45, blue: 0.47).opacity(0.7)],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
            )
        }
    }

    private var circular: some View {
        Link(destination: URL(string: "calmnow://sos")!) {
            ZStack {
                AccessoryWidgetBackground()
                Image(systemName: "lungs.fill")
            }
        }
    }

    private var rectangular: some View {
        Link(destination: URL(string: "calmnow://sos")!) {
            HStack {
                Image(systemName: "lungs.fill")
                VStack(alignment: .leading) {
                    Text("SOS Breathe").font(.headline)
                    Text("Start guided breathing").font(.caption)
                }
            }
        }
    }
}
