import Foundation
import SwiftData

@MainActor
public class LocalDBService {
    public static let shared = LocalDBService()
    
    public var modelContext: ModelContext?
    
    private init() {}
    
    public func setup(context: ModelContext) {
        self.modelContext = context
    }
    
    // Generic save
    public func save() throws {
        guard let context = modelContext else { throw LocalDBError.contextNotInitialized }
        if context.hasChanges {
            try context.save()
        }
    }
}

public enum LocalDBError: Error {
    case contextNotInitialized
    case objectNotFound
    case saveFailed(Error)
}
