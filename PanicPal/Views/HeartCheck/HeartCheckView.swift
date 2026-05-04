import SwiftUI

/// "Am I having a heart attack?" reassurance flow.
/// Addresses the #1 informational search cluster from CONSUMER_DEMAND.md ("panic vs heart attack").
/// Calm step-by-step symptom differentiator with cited reassurance.
///
/// CRITICAL: This is general wellness information, not medical advice.
/// Always surfaces the 911 escape hatch and the always-call-911 disclaimer.
struct HeartCheckView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var answers: [SymptomQuestion.ID: Answer] = [:]
    @State private var showResult: Bool = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: CalmSpace.xl) {
                    if showResult {
                        resultBlock
                    } else {
                        intro
                        questionsList
                        callTo911Card
                    }
                    citationsBlock
                }
                .padding(.horizontal, CalmSpace.xl)
                .padding(.bottom, CalmSpace.xxxl)
                .padding(.top, CalmSpace.md)
            }
            .background(AppColors.safetyWhite)
            .navigationTitle("Heart Check")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss() } label: { Image(systemName: "xmark") }
                }
                if showResult {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Restart") {
                            answers.removeAll()
                            withAnimation { showResult = false }
                        }
                    }
                }
            }
        }
    }

    // MARK: - Intro

    private var intro: some View {
        VStack(alignment: .leading, spacing: CalmSpace.sm) {
            CalmSectionHeader(
                title: "Am I having a heart attack?",
                subtitle: "Answer a few questions. We'll help you compare what you're feeling to typical panic vs. cardiac patterns."
            )
            warningBanner
        }
    }

    private var warningBanner: some View {
        HStack(alignment: .top, spacing: CalmSpace.sm) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.subheadline.bold())
                .foregroundStyle(AppColors.warmCoral)
            VStack(alignment: .leading, spacing: 2) {
                Text("If you have any doubt, call \(EmergencyNumbers.primaryEmergencyNumber).")
                    .font(CalmType.captionBold)
                Text("This is reassurance content, not medical advice. When in doubt, get checked.")
                    .font(.caption2)
                    .foregroundStyle(AppColors.textSecondary)
            }
        }
        .padding(CalmSpace.md)
        .background(AppColors.warmCoral.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: CalmRadius.md))
    }

    // MARK: - Questions

    private var questionsList: some View {
        VStack(spacing: CalmSpace.md) {
            ForEach(SymptomQuestion.all) { q in
                questionCard(q)
            }
            CalmPrimaryButton(
                title: "Show me what this likely is",
                enabled: answers.count == SymptomQuestion.all.count
            ) {
                withAnimation(.easeInOut) { showResult = true }
            }
        }
    }

    private func questionCard(_ q: SymptomQuestion) -> some View {
        VStack(alignment: .leading, spacing: CalmSpace.sm) {
            HStack(alignment: .top, spacing: CalmSpace.sm) {
                Image(systemName: q.icon)
                    .font(.subheadline)
                    .foregroundStyle(AppColors.deepTeal)
                    .frame(width: 24)
                Text(q.prompt)
                    .font(CalmType.subheadline)
            }
            HStack(spacing: CalmSpace.sm) {
                ForEach(Answer.allCases) { a in
                    let selected = answers[q.id] == a
                    Button {
                        answers[q.id] = a
                        HapticService.shared.playTap(intensity: 0.4)
                    } label: {
                        Text(a.label)
                            .font(CalmType.captionBold)
                            .foregroundStyle(selected ? .white : .primary)
                            .padding(.vertical, CalmSpace.sm)
                            .frame(maxWidth: .infinity)
                            .background(selected ? AppColors.deepTeal : AppColors.deepTeal.opacity(0.08))
                            .clipShape(Capsule())
                    }
                    .buttonStyle(CalmPressStyle(scale: 0.97))
                }
            }
        }
        .padding(CalmSpace.md)
        .background(AppColors.surface)
        .clipShape(RoundedRectangle(cornerRadius: CalmRadius.lg))
        .shadow(color: .black.opacity(0.04), radius: 4)
    }

    // MARK: - Result

    private var resultBlock: some View {
        let assessment = score()
        return VStack(alignment: .leading, spacing: CalmSpace.lg) {
            VStack(alignment: .leading, spacing: CalmSpace.sm) {
                HStack(spacing: CalmSpace.sm) {
                    Image(systemName: assessment.icon)
                        .font(.title)
                        .foregroundStyle(assessment.color)
                    Text(assessment.headline)
                        .font(CalmType.title)
                        .foregroundStyle(AppColors.deepTeal)
                }
                Text(assessment.detail)
                    .font(CalmType.subheadline)
                    .foregroundStyle(AppColors.textSecondary)
            }

            comparisonTable

            if assessment.severity == .seekCare {
                callTo911Card
            } else {
                whatHelpsCard
            }

            Button {
                EmergencyNumbers.dial(EmergencyNumbers.primaryEmergencyNumber)
            } label: {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                    Text("Still worried? Call \(EmergencyNumbers.primaryEmergencyNumber)")
                        .fontWeight(.bold)
                }
                .font(CalmType.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, CalmSpace.lg)
                .background(AppColors.warmCoral)
                .clipShape(RoundedRectangle(cornerRadius: CalmRadius.lg))
            }
            .buttonStyle(CalmPressStyle())
        }
    }

    private var comparisonTable: some View {
        CalmCard {
            VStack(alignment: .leading, spacing: CalmSpace.md) {
                Text("Panic vs heart attack — typical patterns")
                    .font(CalmType.headline)
                Text("(General patterns. Symptoms vary, especially in women. Always trust your gut and seek care if uncertain.)")
                    .font(CalmType.caption)
                    .foregroundStyle(AppColors.textSecondary)
                Divider()
                ForEach(comparisonRows, id: \.label) { row in
                    HStack(alignment: .top, spacing: CalmSpace.md) {
                        Text(row.label)
                            .font(CalmType.captionBold)
                            .frame(width: 120, alignment: .leading)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Panic: \(row.panic)")
                                .font(CalmType.caption)
                                .foregroundStyle(AppColors.deepTeal)
                            Text("Cardiac: \(row.cardiac)")
                                .font(CalmType.caption)
                                .foregroundStyle(AppColors.warmCoral)
                        }
                    }
                    if row.label != comparisonRows.last?.label { Divider() }
                }
            }
        }
    }

    private var whatHelpsCard: some View {
        CalmCard(background: AppColors.deepTeal.opacity(0.08)) {
            VStack(alignment: .leading, spacing: CalmSpace.sm) {
                HStack {
                    Image(systemName: "lightbulb.fill")
                        .foregroundStyle(AppColors.deepTeal)
                    Text("What can help right now")
                        .font(CalmType.headline)
                }
                Text("• Splash cold water on your face (dive reflex)\n• 4-7-8 breathing for two cycles\n• Press your feet flat to the floor — feel the pressure\n• Remind yourself: panic peaks in 10 minutes, then fades.")
                    .font(CalmType.subheadline)
            }
        }
    }

    private var callTo911Card: some View {
        VStack(alignment: .leading, spacing: CalmSpace.sm) {
            HStack {
                Image(systemName: "phone.fill")
                    .foregroundStyle(.white)
                Text("Don't hesitate")
                    .font(CalmType.headline)
                    .foregroundStyle(.white)
            }
            Text("Anyone with chest pain, shortness of breath, or who isn't sure should call \(EmergencyNumbers.primaryEmergencyNumber). ER doctors would much rather check and reassure you than miss a real cardiac event.")
                .font(CalmType.subheadline)
                .foregroundStyle(.white)
            Button {
                EmergencyNumbers.dial(EmergencyNumbers.primaryEmergencyNumber)
            } label: {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                    Text("Call \(EmergencyNumbers.primaryEmergencyNumber) now").fontWeight(.bold)
                }
                .font(CalmType.headline)
                .foregroundStyle(AppColors.warmCoral)
                .frame(maxWidth: .infinity)
                .padding(.vertical, CalmSpace.md)
                .background(.white)
                .clipShape(RoundedRectangle(cornerRadius: CalmRadius.md))
            }
        }
        .padding(CalmSpace.lg)
        .background(AppColors.warmCoral)
        .clipShape(RoundedRectangle(cornerRadius: CalmRadius.lg))
    }

    private var citationsBlock: some View {
        VStack(alignment: .leading, spacing: CalmSpace.xs) {
            Text("Sources")
                .font(CalmType.captionBold)
                .foregroundStyle(AppColors.textSecondary)
            Text("• Cleveland Clinic — Panic Attacks vs Heart Attacks\n• American Heart Association — Heart Attack Symptoms\n• Mayo Clinic — Panic Attacks and Panic Disorder\n• Harvard Health — Anxiety and chest pain\n\nIf chest pain lasts > 20 min, radiates down the arm or to the jaw, is accompanied by sweating + nausea, or you have known cardiac risk factors, treat it as cardiac and call 911.")
                .font(.caption2)
                .foregroundStyle(AppColors.textSecondary)
        }
        .padding(.top, CalmSpace.lg)
    }

    // MARK: - Logic

    enum Severity { case likelyPanic, mixed, seekCare }
    struct Assessment {
        let severity: Severity
        let headline: String
        let detail: String
        let icon: String
        let color: Color
    }

    private func score() -> Assessment {
        var cardiacWeight = 0
        var panicWeight = 0

        for q in SymptomQuestion.all {
            guard let a = answers[q.id] else { continue }
            switch a {
            case .yes:
                cardiacWeight += q.cardiacScoreYes
                panicWeight += q.panicScoreYes
            case .no:
                cardiacWeight += q.cardiacScoreNo
                panicWeight += q.panicScoreNo
            case .unsure:
                cardiacWeight += 1; panicWeight += 1
            }
        }

        if cardiacWeight >= 4 || cardiacWeight > panicWeight + 1 {
            return Assessment(
                severity: .seekCare,
                headline: "Please get evaluated",
                detail: "Your symptoms include patterns that overlap with cardiac warning signs. Don't try to self-diagnose — call 911 or get to an ER. Doctors expect this and would rather rule it out.",
                icon: "exclamationmark.triangle.fill",
                color: AppColors.warmCoral
            )
        }
        if cardiacWeight >= 2 {
            return Assessment(
                severity: .mixed,
                headline: "Mixed signal — when in doubt, check",
                detail: "Some answers suggest panic, some could fit cardiac. The safe move is to get evaluated. Anxiety doesn't preclude having a heart issue too.",
                icon: "questionmark.circle.fill",
                color: .orange
            )
        }
        return Assessment(
            severity: .likelyPanic,
            headline: "This pattern looks like panic",
            detail: "Your answers strongly match panic symptoms (sharp not crushing pain, peaks then fades, comes with fear or unreality, no exertion trigger). Panic is uncomfortable but not dangerous. The techniques below can interrupt it.",
            icon: "checkmark.seal.fill",
            color: AppColors.deepTeal
        )
    }

    // MARK: - Static comparison content

    struct ComparisonRow { let label: String; let panic: String; let cardiac: String }
    private var comparisonRows: [ComparisonRow] {
        [
            ComparisonRow(label: "Pain quality",
                          panic: "sharp, stabbing, often shifting location",
                          cardiac: "crushing, squeezing, like an elephant on chest"),
            ComparisonRow(label: "Pain location",
                          panic: "any spot on chest, often shifting",
                          cardiac: "central chest, may radiate to jaw, arm, back"),
            ComparisonRow(label: "Onset trigger",
                          panic: "no exertion needed — can be at rest",
                          cardiac: "often follows exertion or emotional stress"),
            ComparisonRow(label: "Duration",
                          panic: "peaks in ~10 min, fades in 20–30 min",
                          cardiac: "persists, may worsen, doesn't fade"),
            ComparisonRow(label: "Other symptoms",
                          panic: "tingling, derealization, fear of dying",
                          cardiac: "cold sweat, nausea, shortness of breath, faintness")
        ]
    }
}

// MARK: - Question model

struct SymptomQuestion: Identifiable {
    let id: String
    let prompt: String
    let icon: String
    let cardiacScoreYes: Int
    let cardiacScoreNo: Int
    let panicScoreYes: Int
    let panicScoreNo: Int

    static let all: [SymptomQuestion] = [
        .init(id: "crushing", prompt: "Does the pain feel CRUSHING or like pressure (vs. sharp/stabbing)?",
              icon: "bandage.fill",
              cardiacScoreYes: 2, cardiacScoreNo: 0,
              panicScoreYes: 0, panicScoreNo: 1),
        .init(id: "radiates", prompt: "Does the pain spread to your jaw, left arm, or back?",
              icon: "arrow.up.and.down.and.arrow.left.and.right",
              cardiacScoreYes: 2, cardiacScoreNo: 0,
              panicScoreYes: 0, panicScoreNo: 1),
        .init(id: "exertion", prompt: "Did this start during physical exertion (climbing stairs, exercise)?",
              icon: "figure.run",
              cardiacScoreYes: 2, cardiacScoreNo: 0,
              panicScoreYes: 0, panicScoreNo: 1),
        .init(id: "sweat_nausea", prompt: "Do you have cold sweat AND nausea or feeling faint?",
              icon: "drop.fill",
              cardiacScoreYes: 2, cardiacScoreNo: 0,
              panicScoreYes: 0, panicScoreNo: 1),
        .init(id: "fear", prompt: "Are you also feeling intense fear, unreality, or fear of dying?",
              icon: "brain.head.profile",
              cardiacScoreYes: 0, cardiacScoreNo: 0,
              panicScoreYes: 2, panicScoreNo: 0),
        .init(id: "tingling", prompt: "Do you have tingling around your mouth, hands, or feet?",
              icon: "hand.tap.fill",
              cardiacScoreYes: 0, cardiacScoreNo: 0,
              panicScoreYes: 2, panicScoreNo: 0),
        .init(id: "happened_before", prompt: "Has this exact pattern happened to you before — and you were OK after?",
              icon: "clock.arrow.circlepath",
              cardiacScoreYes: 0, cardiacScoreNo: 1,
              panicScoreYes: 2, panicScoreNo: 0)
    ]
}

enum Answer: String, CaseIterable, Identifiable {
    case yes, no, unsure
    var id: String { rawValue }
    var label: String {
        switch self {
        case .yes: return "Yes"
        case .no: return "No"
        case .unsure: return "Unsure"
        }
    }
}
