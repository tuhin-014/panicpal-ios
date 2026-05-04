import SwiftUI
import SwiftData

struct ThoughtRecordsListView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \ThoughtRecord.createdAt, order: .reverse) private var records: [ThoughtRecord]
    @State private var showEditor = false
    @State private var editingRecord: ThoughtRecord?

    var body: some View {
        NavigationStack {
            Group {
                if records.isEmpty {
                    emptyState
                } else {
                    list
                }
            }
            .background(AppColors.safetyWhite)
            .navigationTitle("Thought Records")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss() } label: { Image(systemName: "xmark") }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        editingRecord = nil
                        showEditor = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showEditor) {
                ThoughtRecordEditorView(existing: editingRecord)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "brain.head.profile")
                .font(.system(size: 60))
                .foregroundStyle(AppColors.deepTeal)
            Text("Reframe an Anxious Thought")
                .font(.title2.bold())
                .foregroundStyle(AppColors.deepTeal)
            Text("CBT thought records help you spot distortions in anxious thinking and find a more balanced view.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Button {
                showEditor = true
            } label: {
                Text("Start Your First Record")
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
            ForEach(records) { record in
                Button {
                    editingRecord = record
                    showEditor = true
                } label: {
                    recordRow(record)
                }
                .buttonStyle(.plain)
            }
            .onDelete { idx in
                for i in idx { modelContext.delete(records[i]) }
                try? modelContext.save()
            }
        }
        .listStyle(.insetGrouped)
    }

    private func recordRow(_ r: ThoughtRecord) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(r.anxiousThought.isEmpty ? "Untitled" : r.anxiousThought)
                .font(.headline)
                .lineLimit(2)
            HStack(spacing: 8) {
                Text(r.createdAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                if r.emotionIntensityAfter < r.emotionIntensityBefore {
                    Label("\(r.emotionIntensityBefore) → \(r.emotionIntensityAfter)", systemImage: "arrow.down")
                        .font(.caption.bold())
                        .foregroundStyle(AppColors.deepTeal)
                }
            }
            if !r.distortions.isEmpty {
                Text(r.distortions.prefix(3).joined(separator: " · "))
                    .font(.caption2)
                    .foregroundStyle(AppColors.warmCoral)
                    .lineLimit(1)
            }
        }
    }
}
