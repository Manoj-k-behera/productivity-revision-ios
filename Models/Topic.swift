import Foundation
import SwiftData

@Model
public final class Topic {
    @Attribute(.unique) public var id: String
    public var title: String
    public var notes: String
    public var importance: Int
    public var difficultyRaw: Int
    public var tags: [String]
    public var createdAt: Date
    
    public var lastRevisionDate: Date?
    public var nextRevisionDate: Date?
    public var revisionCount: Int
    public var confidenceLevelRaw: Int
    public var estimatedRevisionMinutes: Int
    
    public var subject: Subject?
    
    public var difficulty: ItemDifficulty {
        get { ItemDifficulty(rawValue: difficultyRaw) ?? .medium }
        set { difficultyRaw = newValue.rawValue }
    }
    
    public var confidenceLevel: ConfidenceLevel {
        get { ConfidenceLevel(rawValue: confidenceLevelRaw) ?? .medium }
        set { confidenceLevelRaw = newValue.rawValue }
    }
    
    public init(id: String = UUID().uuidString,
                title: String,
                notes: String = "",
                importance: Int = 1,
                difficulty: ItemDifficulty = .medium,
                tags: [String] = [],
                estimatedRevisionMinutes: Int = 30) {
        self.id = id
        self.title = title
        self.notes = notes
        self.importance = importance
        self.difficultyRaw = difficulty.rawValue
        self.tags = tags
        self.createdAt = Date()
        self.revisionCount = 0
        self.confidenceLevelRaw = ConfidenceLevel.medium.rawValue
        self.estimatedRevisionMinutes = estimatedRevisionMinutes
    }
}
