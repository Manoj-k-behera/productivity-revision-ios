import SwiftUI
import SwiftData

@MainActor
public class DashboardViewModel: ObservableObject {
    @Published public var totalGoals: Int = 0
    @Published public var pendingRevisions: Int = 0
    @Published public var studyStreak: Int = 0
    
    private let context: ModelContext? = LocalDBService.shared.modelContext
    
    public init() {}
    
    public func fetchMetrics() {
        guard let context else { return }
        
        do {
            let goals = try context.fetch(FetchDescriptor<Goal>())
            self.totalGoals = goals.count
            
            // Pending revisions logic placeholder
            let revisions = try context.fetch(FetchDescriptor<RevisionSession>(predicate: #Predicate { $0.statusRaw == "pending" }))
            self.pendingRevisions = revisions.count
            
            self.studyStreak = 3 // Mock streak for now
        } catch {
            print("Error fetching metrics: \(error)")
        }
    }
}
