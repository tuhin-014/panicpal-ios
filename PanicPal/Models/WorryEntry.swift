import Foundation
import SwiftData

/// A single worry entry with worst-case / realistic / best-case reframe.
/// Captures the TikTok-viral "worry list" technique (therapist-endorsed).
@Model
final class WorryEntry {
    var id: UUID
    var createdAt: Date
    var worry: String          // the raw thought
    var worstCase: String      // "what's the worst that could happen"
    var realistic: String      // "what's most likely to happen"
    var bestCase: String       // "what's the best plausible outcome"
    var resolved: Bool
    var resolvedAt: Date?
    var resolvedNote: String?

    init(worry: String = "", worstCase: String = "", realistic: String = "", bestCase: String = "") {
        self.id = UUID()
        self.createdAt = Date()
        self.worry = worry
        self.worstCase = worstCase
        self.realistic = realistic
        self.bestCase = bestCase
        self.resolved = false
        self.resolvedAt = nil
        self.resolvedNote = nil
    }
}
