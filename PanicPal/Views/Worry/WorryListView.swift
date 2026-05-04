import SwiftUI
import SwiftData

/// Worry List — the viral TikTok / therapist-endorsed technique.
/// Quick capture: dump the worry, then 3-column reframe (worst/realistic/best case).
/// Returning to past worries marked "resolved" provides anti-rumination evidence.
struct WorryListView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \WorryEntry.createdAt, order: .reverse) private var worries: [WorryEntry]
    @State private var showEditor: Bool = false
    @State private var editingWorry: WorryEntry?

    private var openWorries: [WorryEntry] { worries.filter { !$0.resolved } }
    private var resolvedWorries: [WorryEntry] { worries.filter { $0.resolved } }

    var body: some View {
        NavigationStack {
            Group {
                if worries.isEmpty {
                    emptyState
                } else {
                    list
                }
            }
            .background(AppColors.safetyWhite)
            .navigationTitle("Worry List")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss() } label: { Image(systemName: "xmark") }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        editingWorry = nil
                        showEditor = true
                    } label: { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $showEditor) {
                WorryEditorView(existing: editingWorry)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: CalmSpace.lg) {
            Image(systemName: "brain.head.profile")
                .font(.system(size: 56))
                .foregroundStyle(AppColors.deepTeal)
            CalmSectionHeader(
                title: "Dump the worry",
                subtitle: "Externalize racing thoughts into three columns: worst case, realistic, best case. Most worries shrink the moment you write them down.",
                alignment: .center
            )
            .padding(.horizontal, CalmSpace.xxl)
            .multilineTextAlignment(.center)
            CalmPrimaryButton(title: "Add Your First Worry", fullWidth: false) {
                showEditor = true
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var list: some View {
        List {
            if !openWorries.isEmpty {
                Section("Open") {
                    ForEach(openWorries) { worry in
                        Button {
                            editingWorry = worry
                            showEditor = true
                        } label: {
                            row(worry, resolved: false)
                        }
                        .buttonStyle(.plain)
                        .swipeActions {
                            Button(role: .destructive) {
                                modelContext.delete(worry)
                                try? modelContext.save()
                            } label: { Image(systemName: "trash") }
                            Button {
                                worry.resolved = true
                                worry.resolvedAt = Date()
                                try? modelContext.save()
                                HapticService.shared.playDoubleTap()
                            } label: { Image(systemName: "checkmark") }
                            .tint(AppColors.deepTeal)
                        }
                    }
                }
            }
            if !resolvedWorries.isEmpty {
                Section("Resolved (proof you were OK)") {
                    ForEach(resolvedWorries) { worry in
                        Button {
                            editingWorry = worry
                            showEditor = true
                        } label: {
                            row(worry, resolved: true)
                        }
                        .buttonStyle(.plain)
                        .swipeActions {
                            Button(role: .destructive) {
                                modelContext.delete(worry)
                                try? modelContext.save()
                            } label: { Image(systemName: "trash") }
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    private func row(_ w: WorryEntry, resolved: Bool) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(w.worry.isEmpty ? "Untitled" : w.worry)
                .font(CalmType.bodyMedium)
                .strikethrough(resolved)
                .lineLimit(2)
                .foregroundStyle(resolved ? AppColors.textSecondary : .primary)
            HStack(spacing: 6) {
                Text(w.createdAt.formatted(date: .abbreviated, time: .omitted))
                    .font(CalmType.caption)
                    .foregroundStyle(AppColors.textSecondary)
                if resolved, let resolvedAt = w.resolvedAt {
                    Text("· resolved \(resolvedAt.formatted(date: .abbreviated, time: .omitted))")
                        .font(CalmType.caption)
                        .foregroundStyle(AppColors.deepTeal)
                }
            }
        }
        .padding(.vertical, 2)
    }
}

// MARK: - Editor

struct WorryEditorView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    let existing: WorryEntry?

    @State private var worry: String = ""
    @State private var worstCase: String = ""
    @State private var realistic: String = ""
    @State private var bestCase: String = ""
    @State private var resolved: Bool = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("What are you worried about?", text: $worry, axis: .vertical)
                        .lineLimit(2...4)
                } header: {
                    Text("The worry")
                }

                Section {
                    TextField("e.g., I lose my job and can't pay rent.", text: $worstCase, axis: .vertical)
                        .lineLimit(2...5)
                } header: {
                    Label("Worst case", systemImage: "exclamationmark.triangle")
                } footer: {
                    Text("Naming the catastrophic version reduces its grip.")
                }

                Section {
                    TextField("e.g., I have a tense conversation but it works out.", text: $realistic, axis: .vertical)
                        .lineLimit(2...5)
                } header: {
                    Label("Realistic case", systemImage: "scalemass")
                } footer: {
                    Text("What actually tends to happen, given the evidence.")
                }

                Section {
                    TextField("e.g., We talk it through and the relationship deepens.", text: $bestCase, axis: .vertical)
                        .lineLimit(2...5)
                } header: {
                    Label("Best case", systemImage: "sparkles")
                } footer: {
                    Text("Plausible upside — to balance the doom-spiral.")
                }

                if existing != nil {
                    Section {
                        Toggle("Mark as resolved", isOn: $resolved)
                    } footer: {
                        Text("Resolving past worries proves to your brain that worry-spirals rarely come true.")
                    }
                }
            }
            .navigationTitle(existing == nil ? "New Worry" : "Edit Worry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") { save() }
                        .disabled(worry.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onAppear { load() }
        }
    }

    private func load() {
        guard let e = existing else { return }
        worry = e.worry
        worstCase = e.worstCase
        realistic = e.realistic
        bestCase = e.bestCase
        resolved = e.resolved
    }

    private func save() {
        if let e = existing {
            e.worry = worry
            e.worstCase = worstCase
            e.realistic = realistic
            e.bestCase = bestCase
            if resolved && !e.resolved {
                e.resolved = true
                e.resolvedAt = Date()
            } else if !resolved && e.resolved {
                e.resolved = false
                e.resolvedAt = nil
            }
        } else {
            let entry = WorryEntry(worry: worry, worstCase: worstCase, realistic: realistic, bestCase: bestCase)
            modelContext.insert(entry)
        }
        try? modelContext.save()
        HapticService.shared.playDoubleTap()
        dismiss()
    }
}
