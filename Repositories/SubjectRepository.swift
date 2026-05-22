import Foundation
import SwiftData

@MainActor
public class SubjectRepository: ObservableObject {
    private var context: ModelContext? { LocalDBService.shared.modelContext }
    
    public init() {}
    
    public func addSubject(_ subject: Subject, to goal: Goal) throws {
        guard let context else { throw LocalDBError.contextNotInitialized }
        context.insert(subject)
        subject.goal = goal
        goal.subjects.append(subject)
        try LocalDBService.shared.save()
    }
    
    public func deleteSubject(_ subject: Subject) throws {
        guard let context else { throw LocalDBError.contextNotInitialized }
        context.delete(subject)
        try LocalDBService.shared.save()
    }
}
