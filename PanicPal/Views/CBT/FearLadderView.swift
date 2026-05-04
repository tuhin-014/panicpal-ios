import SwiftUI
import SwiftData

struct FearLadderView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \FearLadderItem.fearLevel) private var items: [FearLadderItem]
    @State private var showAdd = false
    @State private var editingItem: FearLadderItem?

    var body: some View {
        NavigationStack {
            Group {
                if items.isEmpty {
                    emptyState
                } else {
                    list
                }
            }
            .background(AppColors.safetyWhite)
            .navigationTitle("Fear Ladder")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss() } label: { Image(systemName: "xmark") }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        editingItem = nil
                        showAdd = true
                    } label: { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $showAdd) {
                FearLadderItemEditor(existing: editingItem)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "stairs")
                .font(.system(size: 60))
                .foregroundStyle(AppColors.deepTeal)
            Text("Build Your Fear Ladder")
                .font(.title2.bold())
                .foregroundStyle(AppColors.deepTeal)
            Text("List feared situations from least to most scary, then face them one rung at a time. The proven path through anxiety.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Button {
                showAdd = true
            } label: {
                Text("Add First Step")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 24).padding(.vertical, 14)
                    .background(AppColors.deepTeal)
                    .clipShape(Capsule())
            }
            .padding(.top, 8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var list: some View {
        List {
            Section {
                Text("Tap a step to log an attempt. Aim for repeated exposure until fear drops.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            ForEach(items) { item in
                Button {
                    editingItem = item
                    showAdd = true
                } label: {
                    rungRow(item)
                }
                .buttonStyle(.plain)
                .swipeActions {
                    Button(role: .destructive) {
                        modelContext.delete(item)
                        try? modelContext.save()
                    } label: { Image(systemName: "trash") }
                    Button {
                        item.attemptsCount += 1
                        item.lastAttemptAt = Date()
                        try? modelContext.save()
                        HapticService.shared.playDoubleTap()
                    } label: { Image(systemName: "checkmark") }
                    .tint(AppColors.deepTeal)
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    private func rungRow(_ item: FearLadderItem) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(fearColor(item.fearLevel).opacity(0.15))
                    .frame(width: 44, height: 44)
                Text("\(item.fearLevel)")
                    .font(.headline.bold())
                    .foregroundStyle(fearColor(item.fearLevel))
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(.subheadline.bold())
                    .strikethrough(item.completed)
                if !item.detail.isEmpty {
                    Text(item.detail)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
                if item.attemptsCount > 0 {
                    Text("Attempted \(item.attemptsCount) time\(item.attemptsCount == 1 ? "" : "s")")
                        .font(.caption2)
                        .foregroundStyle(AppColors.deepTeal)
                }
            }
            Spacer()
        }
        .padding(.vertical, 4)
    }

    private func fearColor(_ level: Int) -> Color {
        switch level {
        case 0...3: return AppColors.deepTeal
        case 4...6: return .orange
        default: return AppColors.warmCoral
        }
    }
}

struct FearLadderItemEditor: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    let existing: FearLadderItem?

    @State private var title: String = ""
    @State private var detail: String = ""
    @State private var fearLevel: Double = 5
    @State private var completed: Bool = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Step") {
                    TextField("e.g., Drive on the freeway alone", text: $title)
                    TextField("Notes (optional)", text: $detail, axis: .vertical)
                        .lineLimit(2...4)
                }
                Section("How scary feels right now") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Fear: \(Int(fearLevel))/10").font(.subheadline.bold())
                        Slider(value: $fearLevel, in: 0...10, step: 1)
                            .tint(AppColors.warmCoral)
                    }
                }
                if existing != nil {
                    Section {
                        Toggle("Mark as Completed", isOn: $completed)
                    }
                }
            }
            .navigationTitle(existing == nil ? "New Step" : "Edit Step")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") { save() }
                        .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onAppear { load() }
        }
    }

    private func load() {
        guard let existing else { return }
        title = existing.title
        detail = existing.detail
        fearLevel = Double(existing.fearLevel)
        completed = existing.completed
    }

    private func save() {
        if let existing {
            existing.title = title
            existing.detail = detail
            existing.fearLevel = Int(fearLevel)
            existing.completed = completed
        } else {
            let item = FearLadderItem(title: title, detail: detail, fearLevel: Int(fearLevel))
            modelContext.insert(item)
        }
        try? modelContext.save()
        dismiss()
    }
}
