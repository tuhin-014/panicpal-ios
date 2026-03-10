import SwiftUI

struct MedicalReference: Identifiable {
    let id: Int
    let authors: String
    let title: String
    let journal: String
    let year: String
    let url: String
    let topic: String
}

let medicalReferences: [MedicalReference] = [
    MedicalReference(
        id: 1,
        authors: "Balban MY, Neri E, Kogon MM, et al.",
        title: "Brief structured respiration practices enhance mood and reduce physiological arousal",
        journal: "Cell Reports Medicine",
        year: "2023",
        url: "https://pubmed.ncbi.nlm.nih.gov/36630953/",
        topic: "Breathing & Mood"
    ),
    MedicalReference(
        id: 2,
        authors: "Ma X, Yue ZQ, Gong ZQ, et al.",
        title: "The Effect of Diaphragmatic Breathing on Attention, Negative Affect and Stress in Healthy Adults",
        journal: "Frontiers in Psychology",
        year: "2017",
        url: "https://pubmed.ncbi.nlm.nih.gov/28626434/",
        topic: "Diaphragmatic Breathing"
    ),
    MedicalReference(
        id: 3,
        authors: "Zaccaro A, Piarulli A, Laurino M, et al.",
        title: "How Breath-Control Can Change Your Life: A Systematic Review on Psycho-Physiological Correlates of Slow Breathing",
        journal: "Frontiers in Human Neuroscience",
        year: "2018",
        url: "https://pubmed.ncbi.nlm.nih.gov/30245619/",
        topic: "Slow Breathing"
    ),
    MedicalReference(
        id: 4,
        authors: "Mather M, Thayer JF.",
        title: "How heart rate variability affects emotion regulation brain networks",
        journal: "Current Opinion in Behavioral Sciences",
        year: "2018",
        url: "https://pubmed.ncbi.nlm.nih.gov/29888137/",
        topic: "Heart Rate & Emotion"
    ),
    MedicalReference(
        id: 5,
        authors: "Shevchuk NA.",
        title: "Adapted cold shower as a potential treatment for depression",
        journal: "Medical Hypotheses",
        year: "2008",
        url: "https://pubmed.ncbi.nlm.nih.gov/17993252/",
        topic: "Cold Exposure"
    ),
    MedicalReference(
        id: 6,
        authors: "Kox M, van Eijk LT, Zwaag J, et al.",
        title: "Voluntary activation of the sympathetic nervous system and attenuation of the innate immune response in humans",
        journal: "Proceedings of the National Academy of Sciences",
        year: "2014",
        url: "https://pubmed.ncbi.nlm.nih.gov/24799686/",
        topic: "Cold Exposure & Nervous System"
    ),
    MedicalReference(
        id: 7,
        authors: "Grillon C.",
        title: "Startle reactivity and anxiety disorders: aversive conditioning, context, and neurobiology",
        journal: "Biological Psychiatry",
        year: "2002",
        url: "https://pubmed.ncbi.nlm.nih.gov/12383547/",
        topic: "Anxiety & Stress Response"
    ),
    MedicalReference(
        id: 8,
        authors: "Hofmann SG, Asnaani A, Vonk IJJ, et al.",
        title: "The Efficacy of Cognitive Behavioral Therapy: A Review of Meta-analyses",
        journal: "Cognitive Therapy and Research",
        year: "2012",
        url: "https://pubmed.ncbi.nlm.nih.gov/23459093/",
        topic: "Cognitive Behavioral Therapy"
    )
]

struct MedicalSourcesView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header disclaimer
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 8) {
                            Image(systemName: "book.closed.fill")
                                .foregroundStyle(AppColors.deepTeal)
                            Text("Published Research")
                                .font(.headline)
                                .foregroundStyle(AppColors.deepTeal)
                        }
                        
                        Text("The techniques in CalmNow are informed by peer-reviewed research. Below are key studies supporting the approaches used in this app. Tap any reference to view the full study on PubMed.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .lineSpacing(4)
                    }
                    .padding()
                    .background(AppColors.deepTeal.opacity(0.05))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    
                    // References list
                    ForEach(medicalReferences) { ref in
                        referenceCard(ref)
                    }
                    
                    // Footer disclaimer
                    VStack(alignment: .leading, spacing: 8) {
                        Text("⚠️ Disclaimer")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.red)
                        
                        Text("CalmNow is a general wellness app. It is not a medical device and does not diagnose, treat, cure, or prevent any disease or condition. The research cited above provides scientific context for the techniques used but does not constitute medical advice. Always consult a qualified healthcare professional for medical or mental health concerns.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineSpacing(3)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .padding()
            }
            .background(AppColors.safetyWhite)
            .navigationTitle("Medical Sources")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                    }
                }
            }
        }
    }
    
    private func referenceCard(_ ref: MedicalReference) -> some View {
        Link(destination: URL(string: ref.url)!) {
            VStack(alignment: .leading, spacing: 8) {
                // Topic badge
                Text(ref.topic)
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(AppColors.deepTeal)
                    .clipShape(Capsule())
                
                // Title
                Text(ref.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                    .lineSpacing(2)
                
                // Authors
                Text(ref.authors)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                // Journal + year
                HStack {
                    Text("\(ref.journal), \(ref.year)")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .italic()
                    
                    Spacer()
                    
                    HStack(spacing: 4) {
                        Text("PubMed")
                            .font(.caption2.weight(.medium))
                        Image(systemName: "arrow.up.right.square")
                            .font(.caption2)
                    }
                    .foregroundStyle(AppColors.deepTeal)
                }
            }
            .padding()
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(color: .black.opacity(0.05), radius: 4)
        }
    }
}

#Preview {
    MedicalSourcesView()
}
