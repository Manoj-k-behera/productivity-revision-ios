import SwiftUI
import SwiftData

@MainActor
public class DashboardViewModel: ObservableObject {
    @Published public var totalGoals: Int = 0
    @Published public var pendingRevisions: Int = 0
    @Published public var studyStreak: Int = 0
    
    public func fetchMetrics() {
        guard let context = LocalDBService.shared.modelContext else { return }
        
        do {
            let goals = try context.fetch(FetchDescriptor<Goal>())
            self.totalGoals = goals.filter { $0.status != .completed }.count
            
            let topics = try context.fetch(FetchDescriptor<Topic>())
            let endOfToday = Calendar.current.date(bySettingHour: 23, minute: 59, second: 59, of: Date()) ?? Date()
            self.pendingRevisions = topics.filter { ($0.nextRevisionDate ?? Date.distantFuture) <= endOfToday }.count
            
            // Sync to the iOS App Icon Badge
            UIApplication.shared.applicationIconBadgeNumber = self.pendingRevisions
            
            self.studyStreak = 3 // Mock streak for now
        } catch {
            print("Error fetching metrics: \(error)")
        }
    }
}
