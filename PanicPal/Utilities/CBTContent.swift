import Foundation

/// Common cognitive distortions used in CBT thought records.
/// Sources: Burns (Feeling Good), Beck (Cognitive Therapy and the Emotional Disorders).
enum CognitiveDistortion: String, CaseIterable, Identifiable {
    case allOrNothing
    case overgeneralization
    case mentalFilter
    case discountingPositive
    case jumpingToConclusions
    case mindReading
    case fortuneTelling
    case magnification
    case emotionalReasoning
    case shouldStatements
    case labeling
    case personalization
    case catastrophizing

    var id: String { rawValue }

    var title: String {
        switch self {
        case .allOrNothing: return "All-or-Nothing"
        case .overgeneralization: return "Overgeneralization"
        case .mentalFilter: return "Mental Filter"
        case .discountingPositive: return "Discounting the Positive"
        case .jumpingToConclusions: return "Jumping to Conclusions"
        case .mindReading: return "Mind Reading"
        case .fortuneTelling: return "Fortune Telling"
        case .magnification: return "Magnification"
        case .emotionalReasoning: return "Emotional Reasoning"
        case .shouldStatements: return "Should Statements"
        case .labeling: return "Labeling"
        case .personalization: return "Personalization"
        case .catastrophizing: return "Catastrophizing"
        }
    }

    var explanation: String {
        switch self {
        case .allOrNothing: return "Seeing things in black-and-white categories. \"If I'm not perfect, I'm a failure.\""
        case .overgeneralization: return "Taking a single negative event as a never-ending pattern. \"This always happens to me.\""
        case .mentalFilter: return "Picking out a single negative detail and dwelling on it exclusively."
        case .discountingPositive: return "Rejecting positive experiences by insisting they don't count."
        case .jumpingToConclusions: return "Making negative interpretations without facts to support them."
        case .mindReading: return "Assuming you know what others are thinking — usually negatively."
        case .fortuneTelling: return "Predicting things will turn out badly without evidence."
        case .magnification: return "Exaggerating the importance of negatives, minimizing positives."
        case .emotionalReasoning: return "Assuming feelings reflect reality. \"I feel scared, so I must be in danger.\""
        case .shouldStatements: return "Trying to motivate with shoulds, oughts, musts. Leads to guilt."
        case .labeling: return "Attaching a global label to yourself or others. \"I'm a loser.\""
        case .personalization: return "Blaming yourself for events not entirely under your control."
        case .catastrophizing: return "Expecting the worst-case scenario will happen."
        }
    }
}

enum EmotionOptions {
    static let all = ["Anxious", "Panicked", "Afraid", "Angry", "Sad", "Ashamed", "Guilty", "Hopeless", "Frustrated", "Other"]
}
