import Foundation

/// Pure compute layer for pattern detection over user data.
/// All work is on-device; no network, no ML. Just heuristics over SwiftData arrays.
struct InsightsService {

    // MARK: - Inputs

    let panics: [PanicEntry]
    let breathing: [BreathingSession]
    let checkIns: [DailyCheckIn]
    let thoughts: [ThoughtRecord]
    let now: Date

    init(panics: [PanicEntry] = [],
         breathing: [BreathingSession] = [],
         checkIns: [DailyCheckIn] = [],
         thoughts: [ThoughtRecord] = [],
         now: Date = Date()) {
        self.panics = panics
        self.breathing = breathing
        self.checkIns = checkIns
        self.thoughts = thoughts
        self.now = now
    }

    // MARK: - Headline insight (narrative pattern detection)

    struct HeadlineInsight {
        let icon: String
        let title: String
        let detail: String
        let suggestion: String?
    }

    /// Picks the most "interesting" insight to surface at the top.
    /// Priority: peak day pattern > peak hour pattern > trend > generic encouragement.
    var headline: HeadlineInsight {
        if let peakDay = peakDayOfWeek, peakDay.count >= 2 {
            return HeadlineInsight(
                icon: "calendar.badge.exclamationmark",
                title: "Your panic peaks on \(peakDay.weekdayName)s",
                detail: "\(peakDay.count) of your \(panics.count) logged attacks happened on \(peakDay.weekdayName).",
                suggestion: "Try a 5-minute Body Scan or Box Breathing the evening before."
            )
        }
        if let peakHour = peakHourBucket, peakHour.count >= 2 {
            return HeadlineInsight(
                icon: "clock.badge.exclamationmark",
                title: "Most attacks happen \(peakHour.label)",
                detail: "\(peakHour.count) of your attacks occurred between \(peakHour.range).",
                suggestion: "Schedule a 3-minute breathing session 30 minutes before this window."
            )
        }
        if let direction = anxietyTrendDirection {
            switch direction {
            case .down(let pct):
                return HeadlineInsight(
                    icon: "arrow.down.right.circle.fill",
                    title: "Anxiety is trending down \(pct)%",
                    detail: "Your average daily anxiety score is lower than the previous week.",
                    suggestion: "Whatever you're doing — keep going."
                )
            case .up(let pct):
                return HeadlineInsight(
                    icon: "arrow.up.right.circle.fill",
                    title: "Anxiety is trending up \(pct)%",
                    detail: "Your average is higher than the previous week.",
                    suggestion: "Try the Fear Ladder or schedule a CBT thought record."
                )
            case .flat:
                return HeadlineInsight(
                    icon: "minus.circle.fill",
                    title: "Anxiety is holding steady",
                    detail: "Your average is roughly the same as last week.",
                    suggestion: "Consistency matters. Keep showing up."
                )
            }
        }
        return HeadlineInsight(
            icon: "sparkles",
            title: "Patterns will appear here",
            detail: "Log a few panic entries or daily check-ins for a week and we'll find patterns.",
            suggestion: nil
        )
    }

    // MARK: - Day-of-week pattern

    struct DayOfWeekBucket {
        let weekday: Int      // 1 = Sunday ... 7 = Saturday
        let weekdayName: String
        let weekdayShort: String
        let count: Int
    }

    /// Distribution of panic entries by day of week.
    var dayOfWeekDistribution: [DayOfWeekBucket] {
        var counts: [Int: Int] = [:]
        for p in panics {
            let wd = Calendar.current.component(.weekday, from: p.timestamp)
            counts[wd, default: 0] += 1
        }
        let cal = Calendar.current
        return (1...7).map { wd in
            DayOfWeekBucket(
                weekday: wd,
                weekdayName: cal.weekdaySymbols[wd - 1],
                weekdayShort: cal.shortWeekdaySymbols[wd - 1],
                count: counts[wd] ?? 0
            )
        }
    }

    var peakDayOfWeek: DayOfWeekBucket? {
        dayOfWeekDistribution.max { $0.count < $1.count }
    }

    // MARK: - Time-of-day pattern (4 buckets)

    enum TimeBucket: Int, CaseIterable {
        case earlyMorning = 0   // 0-6
        case morning             // 6-12
        case afternoon           // 12-18
        case evening             // 18-24

        var label: String {
            switch self {
            case .earlyMorning: return "in the early morning"
            case .morning: return "in the morning"
            case .afternoon: return "in the afternoon"
            case .evening: return "in the evening"
            }
        }
        var range: String {
            switch self {
            case .earlyMorning: return "12am–6am"
            case .morning: return "6am–noon"
            case .afternoon: return "noon–6pm"
            case .evening: return "6pm–midnight"
            }
        }
    }

    struct HourBucket { let bucket: TimeBucket; let count: Int; var label: String { bucket.label }; var range: String { bucket.range } }

    var hourBucketDistribution: [HourBucket] {
        var counts: [TimeBucket: Int] = [:]
        for p in panics {
            let hour = Calendar.current.component(.hour, from: p.timestamp)
            let bucket: TimeBucket = {
                switch hour {
                case 0..<6: return .earlyMorning
                case 6..<12: return .morning
                case 12..<18: return .afternoon
                default: return .evening
                }
            }()
            counts[bucket, default: 0] += 1
        }
        return TimeBucket.allCases.map { HourBucket(bucket: $0, count: counts[$0] ?? 0) }
    }

    var peakHourBucket: HourBucket? {
        hourBucketDistribution.max { $0.count < $1.count }
    }

    // MARK: - Triggers

    var topTriggers: [(name: String, count: Int)] {
        var counts: [String: Int] = [:]
        for p in panics {
            for tag in p.triggerTags { counts[tag, default: 0] += 1 }
        }
        return counts.sorted { $0.value > $1.value }
            .prefix(3)
            .map { (name: $0.key, count: $0.value) }
    }

    // MARK: - Technique effectiveness

    /// For each technique that appears in journal entries, the average panic intensity
    /// of entries where it was used. Lower = more effective.
    /// Requires at least 2 uses to be considered.
    var techniqueEffectiveness: [(name: String, avgIntensity: Double, uses: Int)] {
        var grouped: [String: [Int]] = [:]
        for entry in panics {
            for t in entry.techniquesUsed {
                grouped[t, default: []].append(entry.intensity)
            }
        }
        return grouped
            .filter { $0.value.count >= 2 }
            .map { (name: $0.key, avgIntensity: Double($0.value.reduce(0, +)) / Double($0.value.count), uses: $0.value.count) }
            .sorted { $0.avgIntensity < $1.avgIntensity }
    }

    var mostEffectiveTechnique: (name: String, avgIntensity: Double, uses: Int)? {
        techniqueEffectiveness.first
    }

    // MARK: - CBT impact

    var cbtAverageDrop: Double? {
        let drops = thoughts
            .filter { $0.emotionIntensityAfter < $0.emotionIntensityBefore }
            .map { Double($0.emotionIntensityBefore - $0.emotionIntensityAfter) }
        guard !drops.isEmpty else { return nil }
        return drops.reduce(0, +) / Double(drops.count)
    }

    var cbtRecordsCount: Int { thoughts.count }

    // MARK: - Anxiety trend

    enum TrendDirection {
        case up(Int)   // percent change rounded
        case down(Int)
        case flat
    }

    /// Compares average anxiety level of last 7 daily check-ins vs the prior 7.
    var anxietyTrendDirection: TrendDirection? {
        let sorted = checkIns.sorted { $0.date > $1.date }
        guard sorted.count >= 6 else { return nil }
        let recent = Array(sorted.prefix(7))
        let prior = Array(sorted.dropFirst(7).prefix(7))
        guard !prior.isEmpty else { return nil }

        let recentAvg = Double(recent.reduce(0) { $0 + $1.anxietyLevel }) / Double(recent.count)
        let priorAvg = Double(prior.reduce(0) { $0 + $1.anxietyLevel }) / Double(prior.count)
        guard priorAvg > 0 else { return nil }

        let pct = Int(((recentAvg - priorAvg) / priorAvg) * 100)
        if pct <= -5 { return .down(abs(pct)) }
        if pct >= 5 { return .up(pct) }
        return .flat
    }

    /// Last 14 daily check-in scores in chronological order (oldest first), padded with nil.
    var anxietyLast14Days: [(date: Date, score: Int?)] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: now)
        return (0..<14).reversed().map { offset in
            let day = cal.date(byAdding: .day, value: -offset, to: today)!
            let match = checkIns.first { cal.isDate($0.date, inSameDayAs: day) }
            return (date: day, score: match?.anxietyLevel)
        }
    }

    // MARK: - Practice & streak

    var totalPracticeMinutes: Int {
        breathing.reduce(0) { $0 + $1.durationSeconds } / 60
    }

    var sessionsThisWeek: Int {
        let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: now) ?? now
        return breathing.filter { $0.completedAt >= weekAgo }.count
    }

    /// Longest consecutive day streak of either a check-in or completed breathing session.
    var currentStreak: Int {
        let cal = Calendar.current
        var activeDays: Set<Date> = []
        for c in checkIns { activeDays.insert(cal.startOfDay(for: c.date)) }
        for b in breathing where b.completed {
            activeDays.insert(cal.startOfDay(for: b.completedAt))
        }
        var streak = 0
        var cursor = cal.startOfDay(for: now)
        while activeDays.contains(cursor) {
            streak += 1
            guard let prev = cal.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = prev
        }
        return streak
    }

    // MARK: - Empty-state heuristics

    var hasMinimumDataForInsights: Bool {
        panics.count + checkIns.count + thoughts.count >= 3
    }
}
