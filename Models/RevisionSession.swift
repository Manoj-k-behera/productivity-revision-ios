import Foundation
import SwiftData

@Model
public final class RevisionSession {
    @Attribute(.unique) public var id: String
    public var referenceTypeRaw: String
    public var referenceId: String
    public var scheduledDate: Date
    public var completedDate: Date?
    public var statusRaw: String
    public var notes: String
    
    public var referenceType: RevisionType {
        get { RevisionType(rawValue: referenceTypeRaw) ?? .topic }
        set { referenceTypeRaw = newValue.rawValue }
    }
    
    public var status: RevisionStatus {
        get { RevisionStatus(rawValue: statusRaw) ?? .pending }
        set { statusRaw = newValue.rawValue }
    }
    
    public init(id: String = UUID().uuidString,
                referenceType: RevisionType,
                referenceId: String,
                scheduledDate: Date,
                notes: String = "") {
        self.id = id
        self.referenceTypeRaw = referenceType.rawValue
        self.referenceId = referenceId
        self.scheduledDate = scheduledDate
        self.notes = notes
        self.statusRaw = RevisionStatus.pending.rawValue
    }
}
