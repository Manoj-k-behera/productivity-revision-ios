import Foundation
import SwiftData

@MainActor
public class GoalRepository: ObservableObject {
    private var context: ModelContext? { LocalDBService.shared.modelContext }
    
    public init() {}
    
    public func fetchGoals() throws -> [Goal] {
        guard let context else { throw LocalDBError.contextNotInitialized }
        let descriptor = FetchDescriptor<Goal>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        return try context.fetch(descriptor)
    }
    
    public func addGoal(_ goal: Goal) throws {
        guard let context else { throw LocalDBError.contextNotInitialized }
        context.insert(goal)
        try LocalDBService.shared.save()
    }
    
    public func deleteGoal(_ goal: Goal) throws {
        guard let context else { throw LocalDBError.contextNotInitialized }
        context.delete(goal)
        try LocalDBService.shared.save()
    }
}
