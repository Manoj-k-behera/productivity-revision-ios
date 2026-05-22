import Foundation

public enum ConfidenceLevel: Int, Codable {
    case hard = 0
    case medium = 1
    case easy = 2
}

public enum ItemDifficulty: Int, Codable {
    case easy = 0
    case medium = 1
    case hard = 2
}

public enum ItemStatus: String, Codable {
    case active
    case completed
    case archived
}

public enum RevisionType: String, Codable {
    case goal
    case subject
    case topic
}

public enum RevisionStatus: String, Codable {
    case pending
    case completed
    case missed
}
