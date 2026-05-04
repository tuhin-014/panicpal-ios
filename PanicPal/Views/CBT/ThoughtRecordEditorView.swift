import SwiftUI
import SwiftData

struct ThoughtRecordEditorView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let existing: ThoughtRecord?

    @State private var step: Int = 0
    @State private var situation: String = ""
    @State private var anxiousThought: String = ""
    @State private var emotion: String = "Anxious"
    @State private var intensityBefore: Double = 7
    @State private var selectedDistortions: Set<String> = []
    @State private var evidenceFor: String = ""
    @State private var evidenceAgainst: String = ""
    @State private var balancedThought: String = ""
    @State private var intensityAfter: Double = 5
    @State private var showSummary = false

    private let stepCount = 5

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ProgressView(value: Double(step + 1), total: Double(stepCount))
                    .tint(AppColors.deepTeal)
                    .padding(.horizontal)
                    .padding(.top, 8)

                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        switch step {
                        case 0: stepSituation
                        case 1: stepThought
                        case 2: stepDistortions
                        case 3: stepEvidence
                        case 4: stepReframe
                        default: stepSummary
                        }
                    }
                    .padding()
                }

                navButtons
                    .padding()
                    .background(.bar)
            }
            .navigationTitle(existing == nil ? "New Thought Record" : "Edit Record")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
            .onAppear { loadExisting() }
        }
    }

    private var stepSituation: some View {
        section(title: "What happened?", subtitle: "Briefly describe the situation that triggered the thought.") {
            TextField("e.g., Heart skipped a beat at work", text: $situation, axis: .vertical)
                .lineLimit(3...6)
                .textFieldStyle(.roundedBorder)
        }
    }

    private var stepThought: some View {
        section(title: "What went through your mind?", subtitle: "The exact anxious thought, in your own words.") {
            TextField("e.g., I'm having a heart attack", text: $anxiousThought, axis: .vertical)
                .lineLimit(3...6)
                .textFieldStyle(.roundedBorder)

            VStack(alignment: .leading, spacing: 8) {
                Text("Primary emotion").font(.subheadline.bold())
                Picker("Emotion", selection: $emotion) {
                    ForEach(EmotionOptions.all, id: \.self) { Text($0).tag($0) }
                }
                .pickerStyle(.menu)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Intensity: \(Int(intensityBefore))/10").font(.subheadline.bold())
                Slider(value: $intensityBefore, in: 0...10, step: 1)
                    .tint(AppColors.warmCoral)
            }
        }
    }

    private var stepDistortions: some View {
        section(title: "Spot the distortions", subtitle: "Which thinking traps fit this thought? Tap all that apply.") {
            VStack(spacing: 10) {
                ForEach(CognitiveDistortion.allCases) { d in
                    DistortionRow(distortion: d, isSelected: selectedDistortions.contains(d.title)) {
                        if selectedDistortions.contains(d.title) {
                            selectedDistortions.remove(d.title)
                        } else {
                            selectedDistortions.insert(d.title)
                        }
                    }
                }
            }
        }
    }

    private var stepEvidence: some View {
        section(title: "Look at the evidence", subtitle: "What facts support and contradict this thought?") {
            VStack(alignment: .leading, spacing: 6) {
                Text("Evidence FOR the thought").font(.subheadline.bold())
                TextField("e.g., My chest feels tight", text: $evidenceFor, axis: .vertical)
                    .lineLimit(2...4)
                    .textFieldStyle(.roundedBorder)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text("Evidence AGAINST the thought").font(.subheadline.bold())
                TextField("e.g., I had a check-up last month and was fine. This has happened before and I was fine.",
                          text: $evidenceAgainst, axis: .vertical)
                    .lineLimit(3...6)
                    .textFieldStyle(.roundedBorder)
            }
        }
    }

    private var stepReframe: some View {
        section(title: "Find a balanced thought", subtitle: "Given the evidence, what's a more accurate, helpful view?") {
            TextField("e.g., This is uncomfortable but it's panic, not danger. It will pass.",
                      text: $balancedThought, axis: .vertical)
                .lineLimit(3...8)
                .textFieldStyle(.roundedBorder)

            VStack(alignment: .leading, spacing: 8) {
                Text("Intensity now: \(Int(intensityAfter))/10").font(.subheadline.bold())
                Slider(value: $intensityAfter, in: 0...10, step: 1)
                    .tint(AppColors.deepTeal)
                if intensityAfter < intensityBefore {
                    Label("Down \(Int(intensityBefore - intensityAfter)) points — nice work.",
                          systemImage: "arrow.down.circle.fill")
                        .font(.caption)
                        .foregroundStyle(AppColors.deepTeal)
                }
            }
        }
    }

    private var stepSummary: some View {
        EmptyView()
    }

    private var navButtons: some View {
        HStack(spacing: CalmSpace.md) {
            if step > 0 {
                Button("Back") { step -= 1 }
                    .buttonStyle(.bordered)
                    .controlSize(.large)
            }
            Spacer()
            Button(step == stepCount - 1 ? "Save" : "Next") {
                if step == stepCount - 1 {
                    save()
                } else {
                    withAnimation(CalmAnim.standard) { step += 1 }
                }
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .tint(AppColors.deepTeal)
            .disabled(!canAdvance)
        }
    }

    private var canAdvance: Bool {
        switch step {
        case 0: return !situation.trimmingCharacters(in: .whitespaces).isEmpty
        case 1: return !anxiousThought.trimmingCharacters(in: .whitespaces).isEmpty
        case 4: return !balancedThought.trimmingCharacters(in: .whitespaces).isEmpty
        default: return true
        }
    }

    private func section<Content: View>(title: String, subtitle: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text(title).font(.title3.bold()).foregroundStyle(AppColors.deepTeal)
                Text(subtitle).font(.subheadline).foregroundStyle(.secondary)
            }
            content()
        }
    }

    private func loadExisting() {
        guard let r = existing else { return }
        situation = r.situation
        anxiousThought = r.anxiousThought
        emotion = r.emotion
        intensityBefore = Double(r.emotionIntensityBefore)
        selectedDistortions = Set(r.distortions)
        evidenceFor = r.evidenceFor
        evidenceAgainst = r.evidenceAgainst
        balancedThought = r.balancedThought
        intensityAfter = Double(r.emotionIntensityAfter)
    }

    private func save() {
        if let r = existing {
            r.situation = situation
            r.anxiousThought = anxiousThought
            r.emotion = emotion
            r.emotionIntensityBefore = Int(intensityBefore)
            r.distortions = Array(selectedDistortions)
            r.evidenceFor = evidenceFor
            r.evidenceAgainst = evidenceAgainst
            r.balancedThought = balancedThought
            r.emotionIntensityAfter = Int(intensityAfter)
        } else {
            let r = ThoughtRecord(
                situation: situation,
                anxiousThought: anxiousThought,
                emotion: emotion,
                emotionIntensityBefore: Int(intensityBefore),
                distortions: Array(selectedDistortions),
                evidenceFor: evidenceFor,
                evidenceAgainst: evidenceAgainst,
                balancedThought: balancedThought,
                emotionIntensityAfter: Int(intensityAfter)
            )
            modelContext.insert(r)
        }
        try? modelContext.save()
        HapticService.shared.playDoubleTap()
        dismiss()
    }
}

private struct DistortionRow: View {
    let distortion: CognitiveDistortion
    let isSelected: Bool
    let toggle: () -> Void

    var body: some View {
        Button(action: toggle) {
            HStack(alignment: .top, spacing: CalmSpace.md) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isSelected ? AppColors.deepTeal : AppColors.textSecondary)
                    .scaleEffect(isSelected ? 1.1 : 1.0)
                    .animation(CalmAnim.pop, value: isSelected)
                VStack(alignment: .leading, spacing: CalmSpace.xs) {
                    Text(distortion.title).font(CalmType.headline)
                    Text(distortion.explanation).font(CalmType.caption).foregroundStyle(AppColors.textSecondary)
                }
                Spacer()
            }
            .padding(CalmSpace.md)
            .background(isSelected ? AppColors.deepTeal.opacity(0.08) : AppColors.surface)
            .clipShape(RoundedRectangle(cornerRadius: CalmRadius.md))
            .overlay(
                RoundedRectangle(cornerRadius: CalmRadius.md)
                    .stroke(isSelected ? AppColors.deepTeal.opacity(0.3) : Color.clear, lineWidth: 1)
            )
        }
        .buttonStyle(CalmPressStyle(scale: 0.98))
    }
}
