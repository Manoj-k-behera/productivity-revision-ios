import Foundation
import SwiftData
import SwiftUI

@Model
public final class Subject {
    @Attribute(.unique) public var id: String
    public var name: String
    public var priority: Int
    public var colorThemeHex: String
    public var createdAt: Date
    
    public var goal: Goal?
    
    @Relationship(deleteRule: .cascade, inverse: \Topic.subject)
    public var topics: [Topic] = []
    
    @Relationship(deleteRule: .cascade, inverse: \AnswerPractice.subject)
    public var answerPractices: [AnswerPractice] = []
    
    public var color: Color {
        Color(hex: colorThemeHex) ?? .blue
    }
    
    public init(id: String = UUID().uuidString,
                name: String,
                priority: Int = 1,
                colorThemeHex: String = "#007AFF") {
        self.id = id
        self.name = name
        self.priority = priority
        self.colorThemeHex = colorThemeHex
        self.createdAt = Date()
    }
}
