import Foundation

public struct SpacedRepetitionEngine {
    
    /// Intervals in days: 1, 3, 7, 15, 30, 60
    public static let baseIntervals = [1, 3, 7, 15, 30, 60]
    
    public static func calculateNextRevisionDate(
        currentDate: Date = Date(),
        revisionCount: Int,
        confidenceLevel: ConfidenceLevel,
        difficulty: ItemDifficulty
    ) -> Date {
        let maxIndex = baseIntervals.count - 1
        let safeIndex = min(revisionCount, maxIndex)
        var baseDays = Double(baseIntervals[safeIndex])
        
        // Adjust based on confidence
        switch confidenceLevel {
        case .hard:
            baseDays *= 0.5 // Need to review sooner
        case .medium:
            baseDays *= 1.0
        case .easy:
            baseDays *= 1.5 // Can review later
        }
        
        // Adjust based on overall topic difficulty
        switch difficulty {
        case .hard:
            baseDays *= 0.8
        case .medium:
            baseDays *= 1.0
        case .easy:
            baseDays *= 1.2
        }
        
        // Ensure at least 1 day
        let finalDays = max(1.0, round(baseDays))
        
        return Calendar.current.date(byAdding: .day, value: Int(finalDays), to: currentDate) ?? currentDate.addingTimeInterval(finalDays * 86400)
    }
}
