import XCTest
import SwiftData
@testable import ProductivityApp

final class ModelTests: XCTestCase {

    func testGoalInitialization() {
        let title = "Learn SwiftUI"
        let desc = "Master iOS Development"
        let date = Date()
        let hex = "#FF0000"
        
        let goal = Goal(title: title, descriptionText: desc, targetDate: date, colorThemeHex: hex)
        
        XCTAssertEqual(goal.title, title)
        XCTAssertEqual(goal.descriptionText, desc)
        XCTAssertEqual(goal.targetDate, date)
        XCTAssertEqual(goal.colorThemeHex, hex)
        XCTAssertEqual(goal.status, GoalStatus.notStarted) // Should default to notStarted
        XCTAssertTrue(goal.subjects.isEmpty)
    }
    
    func testSubjectInitialization() {
        let name = "State Management"
        let priority = 5
        let hex = "#00FF00"
        
        let subject = Subject(name: name, priority: priority, colorThemeHex: hex)
        
        XCTAssertEqual(subject.name, name)
        XCTAssertEqual(subject.priority, priority)
        XCTAssertEqual(subject.colorThemeHex, hex)
        XCTAssertTrue(subject.topics.isEmpty)
    }
    
    func testTopicInitialization() {
        let title = "SwiftData Basics"
        let notes = "Read Apple Docs"
        let estimatedMinutes = 45
        
        let topic = Topic(title: title, notes: notes, difficulty: .hard, estimatedRevisionMinutes: estimatedMinutes)
        
        XCTAssertEqual(topic.title, title)
        XCTAssertEqual(topic.notes, notes)
        XCTAssertEqual(topic.difficulty, ItemDifficulty.hard)
        XCTAssertEqual(topic.estimatedRevisionMinutes, estimatedMinutes)
        XCTAssertEqual(topic.revisionCount, 0)
        XCTAssertEqual(topic.confidenceLevel, ConfidenceLevel.medium) // Default confidence
        XCTAssertNil(topic.lastRevisionDate)
        XCTAssertNil(topic.nextRevisionDate)
    }
}
