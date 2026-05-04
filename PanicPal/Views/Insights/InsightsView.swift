import SwiftUI
import SwiftData
import Charts

struct InsightsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Query(sort: \PanicEntry.timestamp, order: .reverse) private var panics: [PanicEntry]
    @Query private var breathing: [BreathingSession]
    @Query private var checkIns: [DailyCheckIn]
    @Query private var thoughts: [ThoughtRecord]

    private var insights: InsightsService {
        InsightsService(panics: panics, breathing: breathing, checkIns: checkIns, thoughts: thoughts)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                if !insights.hasMinimumDataForInsights {
                    emptyState
                        .frame(maxWidth: .infinity, minHeight: 500)
                } else {
                    VStack(spacing: CalmSpace.lg) {
                        headlineCard
                        streakRow
                        anxietyTrendCard
                        dayOfWeekCard
                        timeOfDayCard
                        techniqueEffectivenessCard
                        cbtImpactCard
                        triggersCard
                    }
                    .padding(.horizontal, CalmSpace.xl)
                    .padding(.bottom, CalmSpace.xxxl)
                    .padding(.top, CalmSpace.md)
                }
            }
            .background(AppColors.safetyWhite)
            .navigationTitle("Insights")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss() } label: { Image(systemName: "xmark") }
                }
            }
            .onAppear {
                #if DEBUG
                // Opt-in via UserDefaults. To trigger from the simulator:
                //   xcrun simctl spawn <udid> defaults write com.vertexlabsolutions.panicpal calmnow.seedDemo -bool YES
                if UserDefaults.standard.bool(forKey: "calmnow.seedDemo") {
                    seedDemoDataIfNeeded()
                }
                #endif
            }
        }
    }

    #if DEBUG
    /// Seeds realistic demo data once so the Insights cards show meaningful patterns.
    /// Triggered automatically when there is no data and the DEBUG flag is set.
    /// REMOVE before shipping.
    private func seedDemoDataIfNeeded() {
        guard panics.isEmpty, checkIns.isEmpty, thoughts.isEmpty else { return }
        let cal = Calendar.current
        let now = Date()

        // 8 panic entries clustered on Sunday evenings + Wednesday afternoons
        let panicTimes: [(daysAgo: Int, hour: Int)] = [
            (1, 19), (8, 20), (15, 21), (22, 18),    // Sundays evening
            (4, 14), (11, 15), (18, 13),              // Wednesdays afternoon
            (12, 9)                                   // morning outlier
        ]
        let triggers = ["Work", "Public place", "Health worry", "Caffeine", "Poor sleep"]
        let techniques = ["Box Breathing", "Grounding", "Reassurance cards", "Body scan"]
        for (i, t) in panicTimes.enumerated() {
            let date = cal.date(byAdding: .day, value: -t.daysAgo, to: now) ?? now
            let withHour = cal.date(bySettingHour: t.hour, minute: Int.random(in: 0..<60), second: 0, of: date) ?? date
            let entry = PanicEntry(
                intensity: [3, 4, 5, 6, 7, 8].randomElement() ?? 5,
                durationMinutes: [5, 10, 15, 20].randomElement() ?? 10,
                triggerTags: [triggers.randomElement() ?? "Work"],
                techniquesUsed: [techniques[i % techniques.count]]
            )
            entry.timestamp = withHour
            modelContext.insert(entry)
        }

        // 12 daily check-ins, recent week trending lower
        for daysAgo in 0..<12 {
            let level: Int
            if daysAgo < 7 { level = [1, 2, 2, 3, 3].randomElement() ?? 2 }     // recent week: lower
            else { level = [3, 4, 4, 5, 5].randomElement() ?? 4 }                // prior week: higher
            let day = cal.date(byAdding: .day, value: -daysAgo, to: now) ?? now
            let checkIn = DailyCheckIn(anxietyLevel: level)
            checkIn.date = cal.startOfDay(for: day)
            modelContext.insert(checkIn)
        }

        // 4 thought records with intensity drops
        for daysAgo in [2, 6, 10, 14] {
            let date = cal.date(byAdding: .day, value: -daysAgo, to: now) ?? now
            let record = ThoughtRecord(
                situation: "Heart racing during a meeting",
                anxiousThought: "I'm having a heart attack",
                emotion: "Anxious",
                emotionIntensityBefore: 8,
                distortions: ["Catastrophizing", "Mind Reading"],
                evidenceFor: "Chest feels tight",
                evidenceAgainst: "Recent check-up was clear",
                balancedThought: "This is panic, not danger.",
                emotionIntensityAfter: 4
            )
            record.createdAt = date
            modelContext.insert(record)
        }

        // A few breathing sessions for streak + minutes
        for daysAgo in 0..<5 {
            let day = cal.date(byAdding: .day, value: -daysAgo, to: now) ?? now
            let session = BreathingSession(pattern: .fourSevenEight, durationSeconds: 300, completed: true)
            session.completedAt = day
            modelContext.insert(session)
        }

        try? modelContext.save()
    }
    #endif

    // MARK: - Empty state

    private var emptyState: some View {
        VStack(spacing: CalmSpace.lg) {
            Image(systemName: "chart.line.uptrend.xyaxis")
                .font(.system(size: 56))
                .foregroundStyle(AppColors.deepTeal)
            CalmSectionHeader(
                title: "Patterns appear here",
                subtitle: "Log a few panic entries or daily check-ins, and CalmNow will surface what triggers you, when, and what helps most.",
                alignment: .center
            )
            .padding(.horizontal, CalmSpace.xxl)
            .multilineTextAlignment(.center)
            CalmPrimaryButton(title: "Got it", fullWidth: false) { dismiss() }
        }
    }

    // MARK: - Headline (the killer "narrative" card)

    private var headlineCard: some View {
        let h = insights.headline
        return VStack(alignment: .leading, spacing: CalmSpace.md) {
            HStack(alignment: .top, spacing: CalmSpace.md) {
                ZStack {
                    Circle().fill(.white.opacity(0.18)).frame(width: 48, height: 48)
                    Image(systemName: h.icon)
                        .font(.title3)
                        .foregroundStyle(.white)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(h.title)
                        .font(CalmType.titleSmall)
                        .foregroundStyle(.white)
                    Text(h.detail)
                        .font(CalmType.subheadline)
                        .foregroundStyle(.white.opacity(0.9))
                }
            }
            if let s = h.suggestion {
                HStack(alignment: .top, spacing: CalmSpace.sm) {
                    Image(systemName: "lightbulb.fill")
                        .foregroundStyle(.yellow)
                    Text(s)
                        .font(CalmType.subheadline)
                        .foregroundStyle(.white)
                }
                .padding(CalmSpace.md)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.white.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: CalmRadius.md))
            }
        }
        .padding(CalmSpace.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.tealGradient)
        .clipShape(RoundedRectangle(cornerRadius: CalmRadius.xl))
    }

    // MARK: - Streak / practice row

    private var streakRow: some View {
        HStack(spacing: CalmSpace.md) {
            metricTile(
                icon: "flame.fill",
                iconColor: AppColors.warmCoral,
                value: "\(insights.currentStreak)",
                label: insights.currentStreak == 1 ? "day streak" : "day streak"
            )
            metricTile(
                icon: "lungs.fill",
                iconColor: AppColors.deepTeal,
                value: "\(insights.totalPracticeMinutes)",
                label: "minutes practiced"
            )
            metricTile(
                icon: "checkmark.circle.fill",
                iconColor: AppColors.deepTeal,
                value: "\(insights.sessionsThisWeek)",
                label: "sessions this week"
            )
        }
    }

    private func metricTile(icon: String, iconColor: Color, value: String, label: String) -> some View {
        VStack(spacing: CalmSpace.xs) {
            Image(systemName: icon)
                .font(.subheadline)
                .foregroundStyle(iconColor)
            Text(value)
                .font(.system(size: 40, weight: .ultraLight, design: .rounded))
                .foregroundStyle(.primary)
                .contentTransition(.numericText())
                .monospacedDigit()
            Text(label.uppercased())
                .font(.system(.caption2, design: .default, weight: .semibold))
                .tracking(1)
                .foregroundStyle(AppColors.textSecondary)
                .multilineTextAlignment(.center)
                .lineLimit(2, reservesSpace: true)
        }
        .frame(maxWidth: .infinity)
        .padding(CalmSpace.md)
        .background(AppColors.surface)
        .clipShape(RoundedRectangle(cornerRadius: CalmRadius.lg))
        .overlay(
            RoundedRectangle(cornerRadius: CalmRadius.lg)
                .stroke(.white.opacity(0.5), lineWidth: 1)
                .blendMode(.overlay)
        )
        .shadow(color: AppColors.deepTeal.opacity(0.06), radius: 10, x: 0, y: 4)
        .shadow(color: .black.opacity(0.03), radius: 1, x: 0, y: 1)
    }

    // MARK: - Anxiety trend chart

    private var anxietyTrendCard: some View {
        let data = insights.anxietyLast14Days
        let hasAny = data.contains { $0.score != nil }
        return CalmCard {
            VStack(alignment: .leading, spacing: CalmSpace.md) {
                cardHeader(icon: "waveform.path.ecg", title: "Anxiety, last 14 days")
                if hasAny {
                    Chart {
                        ForEach(Array(data.enumerated()), id: \.offset) { _, point in
                            if let score = point.score {
                                BarMark(
                                    x: .value("Day", point.date, unit: .day),
                                    y: .value("Anxiety", score)
                                )
                                .foregroundStyle(barColor(score))
                                .cornerRadius(4)
                            }
                        }
                    }
                    .chartYScale(domain: 0...5)
                    .chartXAxis {
                        AxisMarks(values: .stride(by: .day, count: 3)) { _ in
                            AxisValueLabel(format: .dateTime.weekday(.abbreviated))
                        }
                    }
                    .chartYAxis(.hidden)
                    .frame(height: 140)
                } else {
                    Text("Log a daily check-in to see your trend.")
                        .font(CalmType.caption)
                        .foregroundStyle(AppColors.textSecondary)
                }
            }
        }
    }

    private func barColor(_ level: Int) -> Color {
        switch level {
        case 1: return .green
        case 2: return Color.green.opacity(0.7)
        case 3: return .yellow
        case 4: return .orange
        default: return AppColors.warmCoral
        }
    }

    // MARK: - Day of week heatmap

    private var dayOfWeekCard: some View {
        let dist = insights.dayOfWeekDistribution
        let peak = dist.map(\.count).max() ?? 0
        let total = dist.reduce(0) { $0 + $1.count }
        return CalmCard {
            VStack(alignment: .leading, spacing: CalmSpace.md) {
                cardHeader(icon: "calendar", title: "Panic by day of week")
                if total == 0 {
                    Text("No panic entries logged yet.")
                        .font(CalmType.caption)
                        .foregroundStyle(AppColors.textSecondary)
                } else {
                    HStack(alignment: .bottom, spacing: 6) {
                        ForEach(dist, id: \.weekday) { d in
                            VStack(spacing: 4) {
                                Text("\(d.count)")
                                    .font(.caption2.monospacedDigit())
                                    .foregroundStyle(AppColors.textSecondary)
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(intensityColor(count: d.count, peak: peak))
                                    .frame(height: peak > 0 ? Swift.max(6, CGFloat(d.count) / CGFloat(peak) * 80) : 6)
                                Text(d.weekdayShort.prefix(1))
                                    .font(.caption2)
                                    .foregroundStyle(AppColors.textSecondary)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                }
            }
        }
    }

    private func intensityColor(count: Int, peak: Int) -> Color {
        guard peak > 0 else { return AppColors.deepTeal.opacity(0.15) }
        let pct = Double(count) / Double(peak)
        return AppColors.deepTeal.opacity(0.2 + 0.6 * pct)
    }

    // MARK: - Time of day

    private var timeOfDayCard: some View {
        let dist = insights.hourBucketDistribution
        let total = dist.reduce(0) { $0 + $1.count }
        return CalmCard {
            VStack(alignment: .leading, spacing: CalmSpace.md) {
                cardHeader(icon: "clock", title: "Time of day")
                if total == 0 {
                    Text("Log a panic entry to see when they happen.")
                        .font(CalmType.caption)
                        .foregroundStyle(AppColors.textSecondary)
                } else {
                    VStack(spacing: CalmSpace.sm) {
                        ForEach(dist, id: \.bucket) { bucket in
                            HStack(spacing: CalmSpace.md) {
                                Text(bucket.range)
                                    .font(CalmType.caption)
                                    .foregroundStyle(AppColors.textSecondary)
                                    .frame(width: 90, alignment: .leading)
                                GeometryReader { geo in
                                    ZStack(alignment: .leading) {
                                        Capsule()
                                            .fill(AppColors.deepTeal.opacity(0.1))
                                            .frame(height: 10)
                                        Capsule()
                                            .fill(AppColors.deepTeal)
                                            .frame(width: geo.size.width * (Double(bucket.count) / Double(max(total, 1))), height: 10)
                                    }
                                }
                                .frame(height: 10)
                                Text("\(bucket.count)")
                                    .font(CalmType.captionBold)
                                    .foregroundStyle(.primary)
                                    .monospacedDigit()
                                    .frame(width: 24, alignment: .trailing)
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: - Technique effectiveness

    private var techniqueEffectivenessCard: some View {
        let list = insights.techniqueEffectiveness
        return CalmCard {
            VStack(alignment: .leading, spacing: CalmSpace.md) {
                cardHeader(icon: "wand.and.stars", title: "Most effective for you")
                if list.isEmpty {
                    Text("Log which techniques you use during panic entries to see what works best.")
                        .font(CalmType.caption)
                        .foregroundStyle(AppColors.textSecondary)
                } else {
                    ForEach(Array(list.prefix(3).enumerated()), id: \.offset) { idx, item in
                        HStack {
                            Text("\(idx + 1).")
                                .font(CalmType.caption)
                                .foregroundStyle(AppColors.textSecondary)
                                .frame(width: 18, alignment: .leading)
                            Text(item.name)
                                .font(CalmType.bodyMedium)
                            Spacer()
                            HStack(spacing: 4) {
                                Image(systemName: "flame.fill")
                                    .font(.caption2)
                                    .foregroundStyle(AppColors.warmCoral)
                                Text(String(format: "%.1f", item.avgIntensity))
                                    .font(CalmType.captionBold)
                                    .monospacedDigit()
                                Text("avg")
                                    .font(CalmType.caption)
                                    .foregroundStyle(AppColors.textSecondary)
                            }
                        }
                        if idx < list.prefix(3).count - 1 { Divider() }
                    }
                    Text("Lower intensity = the technique helped more often.")
                        .font(.caption2)
                        .foregroundStyle(AppColors.textSecondary)
                        .padding(.top, 2)
                }
            }
        }
    }

    // MARK: - CBT impact

    private var cbtImpactCard: some View {
        return CalmCard {
            VStack(alignment: .leading, spacing: CalmSpace.md) {
                cardHeader(icon: "brain.head.profile", title: "CBT impact")
                if insights.cbtRecordsCount == 0 {
                    Text("Complete a Thought Record to see how reframing reduces your anxiety.")
                        .font(CalmType.caption)
                        .foregroundStyle(AppColors.textSecondary)
                } else if let drop = insights.cbtAverageDrop {
                    HStack(alignment: .firstTextBaseline, spacing: CalmSpace.sm) {
                        Text(String(format: "−%.1f", drop))
                            .font(.system(.largeTitle, design: .rounded, weight: .bold))
                            .foregroundStyle(AppColors.deepTeal)
                        VStack(alignment: .leading, spacing: 0) {
                            Text("avg intensity drop")
                                .font(CalmType.subheadline)
                            Text("across \(insights.cbtRecordsCount) thought record\(insights.cbtRecordsCount == 1 ? "" : "s")")
                                .font(CalmType.caption)
                                .foregroundStyle(AppColors.textSecondary)
                        }
                    }
                } else {
                    Text("\(insights.cbtRecordsCount) thought record\(insights.cbtRecordsCount == 1 ? "" : "s") logged.")
                        .font(CalmType.subheadline)
                }
            }
        }
    }

    // MARK: - Top triggers

    private var triggersCard: some View {
        let triggers = insights.topTriggers
        return CalmCard {
            VStack(alignment: .leading, spacing: CalmSpace.md) {
                cardHeader(icon: "tag.fill", title: "Top triggers")
                if triggers.isEmpty {
                    Text("Tag triggers in your panic journal to see which come up most.")
                        .font(CalmType.caption)
                        .foregroundStyle(AppColors.textSecondary)
                } else {
                    HStack(spacing: CalmSpace.sm) {
                        ForEach(triggers, id: \.name) { t in
                            HStack(spacing: 6) {
                                Text(t.name)
                                    .font(CalmType.captionBold)
                                Text("·")
                                    .foregroundStyle(AppColors.textSecondary)
                                Text("\(t.count)")
                                    .font(.caption.monospacedDigit())
                                    .foregroundStyle(AppColors.textSecondary)
                            }
                            .padding(.horizontal, CalmSpace.md)
                            .padding(.vertical, CalmSpace.xs)
                            .background(AppColors.deepTeal.opacity(0.1))
                            .clipShape(Capsule())
                        }
                    }
                }
            }
        }
    }

    // MARK: - Helpers

    private func cardHeader(icon: String, title: String) -> some View {
        HStack(spacing: CalmSpace.sm) {
            Image(systemName: icon)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AppColors.deepTeal)
            Text(title)
                .font(CalmType.headline)
                .foregroundStyle(.primary)
        }
    }
}
