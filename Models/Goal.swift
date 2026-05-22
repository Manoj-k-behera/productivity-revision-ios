import Foundation
import SwiftData
import SwiftUI

@Model
public final class Goal {
    @Attribute(.unique) public var id: String
    public var title: String
    public var descriptionText: String
    public var targetDate: Date
    public var createdAt: Date
    public var colorThemeHex: String
    public var statusRaw: String
    
    @Relationship(deleteRule: .cascade, inverse: \Subject.goal)
    public var subjects: [Subject] = []
    
    public var status: ItemStatus {
        get { ItemStatus(rawValue: statusRaw) ?? .active }
        set { statusRaw = newValue.rawValue }
    }
    
    public var color: Color {
        Color(hex: colorThemeHex) ?? .blue
    }
    
    public init(id: String = UUID().uuidString,
                title: String,
                descriptionText: String = "",
                targetDate: Date,
                colorThemeHex: String = "#007AFF",
                status: ItemStatus = .active) {
        self.id = id
        self.title = title
        self.descriptionText = descriptionText
        self.targetDate = targetDate
        self.createdAt = Date()
        self.colorThemeHex = colorThemeHex
        self.statusRaw = status.rawValue
    }
}
