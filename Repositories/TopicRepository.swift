import Foundation
import SwiftData

@MainActor
public class TopicRepository: ObservableObject {
    private var context: ModelContext? { LocalDBService.shared.modelContext }
    
    public init() {}
    
    public func addTopic(_ topic: Topic, to subject: Subject) throws {
        guard let context else { throw LocalDBError.contextNotInitialized }
        context.insert(topic)
        topic.subject = subject
        subject.topics.append(topic)
        try LocalDBService.shared.save()
    }
    
    public func deleteTopic(_ topic: Topic) throws {
        guard let context else { throw LocalDBError.contextNotInitialized }
        context.delete(topic)
        try LocalDBService.shared.save()
    }
    
    public func updateTopic(_ topic: Topic) throws {
        try LocalDBService.shared.save()
    }
}
