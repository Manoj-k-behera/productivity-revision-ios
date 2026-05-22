import XCTest

// Assuming the module is named ProductivityApp. 
// In Xcode, make sure this test target has access to the main module.
@testable import ProductivityApp 

final class SpacedRepetitionEngineTests: XCTestCase {

    func testInitialRevisionInterval() {
        let currentDate = Date()
        
        // Test first revision (revisionCount = 0) with normal difficulty and confidence
        let nextDate = SpacedRepetitionEngine.calculateNextRevisionDate(
            currentDate: currentDate,
            revisionCount: 0,
            confidenceLevel: .medium,
            difficulty: .medium
        )
        
        // Base interval for index 0 is 1 day. 1 * 1.0 * 1.0 = 1 day.
        let components = Calendar.current.dateComponents([.day], from: currentDate, to: nextDate)
        XCTAssertEqual(components.day, 1, "First revision with medium parameters should be scheduled 1 day from now.")
    }
    
    func testHardConfidenceReducesInterval() {
        let currentDate = Date()
        
        // Test 3rd revision (revisionCount = 2, base interval = 7 days)
        // Hard confidence multiplier = 0.5
        // Medium difficulty multiplier = 1.0
        // Expected: 7 * 0.5 * 1.0 = 3.5 days (rounded to 4 days)
        let nextDate = SpacedRepetitionEngine.calculateNextRevisionDate(
            currentDate: currentDate,
            revisionCount: 2,
            confidenceLevel: .hard,
            difficulty: .medium
        )
        
        let components = Calendar.current.dateComponents([.day], from: currentDate, to: nextDate)
        XCTAssertEqual(components.day, 4, "Hard confidence should reduce the 7-day interval to 4 days.")
    }
    
    func testEasyConfidenceIncreasesInterval() {
        let currentDate = Date()
        
        // Test 2nd revision (revisionCount = 1, base interval = 3 days)
        // Easy confidence multiplier = 1.5
        // Medium difficulty multiplier = 1.0
        // Expected: 3 * 1.5 * 1.0 = 4.5 days (rounded to 5 days)
        let nextDate = SpacedRepetitionEngine.calculateNextRevisionDate(
            currentDate: currentDate,
            revisionCount: 1,
            confidenceLevel: .easy,
            difficulty: .medium
        )
        
        let components = Calendar.current.dateComponents([.day], from: currentDate, to: nextDate)
        XCTAssertEqual(components.day, 5, "Easy confidence should increase the 3-day interval to 5 days.")
    }
    
    func testHardDifficultyReducesInterval() {
        let currentDate = Date()
        
        // Test 4th revision (revisionCount = 3, base interval = 15 days)
        // Medium confidence = 1.0
        // Hard difficulty multiplier = 0.8
        // Expected: 15 * 1.0 * 0.8 = 12 days
        let nextDate = SpacedRepetitionEngine.calculateNextRevisionDate(
            currentDate: currentDate,
            revisionCount: 3,
            confidenceLevel: .medium,
            difficulty: .hard
        )
        
        let components = Calendar.current.dateComponents([.day], from: currentDate, to: nextDate)
        XCTAssertEqual(components.day, 12, "Hard difficulty should reduce the 15-day interval to 12 days.")
    }
    
    func testMaxIntervalBounds() {
        let currentDate = Date()
        
        // Test beyond max array bounds (revisionCount = 10, but max index is 5 -> 60 days)
        // Medium parameters
        let nextDate = SpacedRepetitionEngine.calculateNextRevisionDate(
            currentDate: currentDate,
            revisionCount: 10,
            confidenceLevel: .medium,
            difficulty: .medium
        )
        
        let components = Calendar.current.dateComponents([.day], from: currentDate, to: nextDate)
        XCTAssertEqual(components.day, 60, "Revision count beyond max intervals should clamp to the highest base interval (60 days).")
    }
}
