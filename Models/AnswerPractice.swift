import Foundation
import SwiftData

@Model
public final class AnswerPractice {
    @Attribute(.unique) public var id: String
    public var questionTitle: String
    public var descriptionText: String
    public var scheduledDate: Date
    public var completedDate: Date?
    public var rating: Int // 1 to 5
    public var notes: String
    
    public init(id: String = UUID().uuidString,
                questionTitle: String,
                descriptionText: String = "",
                scheduledDate: Date) {
        self.id = id
        self.questionTitle = questionTitle
        self.descriptionText = descriptionText
        self.scheduledDate = scheduledDate
        self.rating = 0
        self.notes = ""
    }
    
    public var subject: Subject?
}
