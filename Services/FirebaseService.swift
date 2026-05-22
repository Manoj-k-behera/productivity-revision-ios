import Foundation
import FirebaseAuth
import FirebaseFirestore
import SwiftData

@MainActor
public protocol RemoteSyncService {
    func signInAnonymously() async throws
    func signUp(email: String, password: String, name: String) async throws
    func signIn(email: String, password: String) async throws
    func signOut() throws
    func fetchUserProfile() async throws -> (name: String, email: String)?
    func syncLocalDataToRemote() async throws
    func fetchRemoteData() async throws
}

@MainActor
public class FirebaseService: RemoteSyncService {
    public static let shared = FirebaseService()
    
    private let db = Firestore.firestore()
    
    private init() {}
    
    public func fetchUserProfile() async throws -> (name: String, email: String)? {
        guard let currentUser = Auth.auth().currentUser else { return nil }
        let docRef = db.collection("users").document(currentUser.uid)
        let snapshot = try await docRef.getDocument()
        guard let data = snapshot.data() else { return nil }
        
        let name = data["name"] as? String ?? "User"
        let email = data["email"] as? String ?? ""
        return (name, email)
    }
    
    public func signUp(email: String, password: String, name: String) async throws {
        let result = try await Auth.auth().createUser(withEmail: email, password: password)
        let uid = result.user.uid
        
        let userData: [String: Any] = [
            "name": name,
            "email": email,
            "createdAt": FieldValue.serverTimestamp()
        ]
        
        try await db.collection("users").document(uid).setData(userData)
        print("Successfully signed up and created profile for UID: \(uid)")
    }
    
    public func signIn(email: String, password: String) async throws {
        let result = try await Auth.auth().signIn(withEmail: email, password: password)
        print("Successfully signed in with UID: \(result.user.uid)")
    }
    
    public func signOut() throws {
        try Auth.auth().signOut()
        try LocalDBService.shared.clearAllData()
        print("Successfully signed out and cleared local data.")
    }
    
    public func signInAnonymously() async throws {
        let result = try await Auth.auth().signInAnonymously()
        print("Successfully signed in anonymously with UID: \(result.user.uid)")
    }
    
    public func syncLocalDataToRemote() async throws {
        guard let currentUser = Auth.auth().currentUser else { return }
        
        let uid = currentUser.uid
        guard let context = LocalDBService.shared.modelContext else { return }
        
        let goals = try context.fetch(FetchDescriptor<Goal>())
        for goal in goals {
            let docRef = db.collection("users").document(uid).collection("goals").document(goal.id)
            let goalData: [String: Any] = [
                "title": goal.title,
                "descriptionText": goal.descriptionText,
                "targetDate": goal.targetDate,
                "createdAt": goal.createdAt,
                "colorThemeHex": goal.colorThemeHex,
                "statusRaw": goal.statusRaw
            ]
            try await docRef.setData(goalData, merge: true)
            
            // Sync Subjects under this goal
            for subject in goal.subjects {
                let subjectRef = docRef.collection("subjects").document(subject.id)
                let subjectData: [String: Any] = [
                    "name": subject.name,
                    "priority": subject.priority,
                    "colorThemeHex": subject.colorThemeHex,
                    "createdAt": subject.createdAt
                ]
                try await subjectRef.setData(subjectData, merge: true)
                
                // Sync Topics under this subject
                for topic in subject.topics {
                    let topicRef = subjectRef.collection("topics").document(topic.id)
                    let topicData: [String: Any] = [
                        "title": topic.title,
                        "notes": topic.notes,
                        "importance": topic.importance,
                        "difficultyRaw": topic.difficultyRaw,
                        "estimatedRevisionMinutes": topic.estimatedRevisionMinutes,
                        "revisionCount": topic.revisionCount,
                        "confidenceLevelRaw": topic.confidenceLevelRaw
                    ]
                    try await topicRef.setData(topicData, merge: true)
                }
                
                // Sync Answer Practices under this subject
                for practice in subject.answerPractices {
                    let practiceRef = subjectRef.collection("answerPractices").document(practice.id)
                    let practiceData: [String: Any] = [
                        "questionTitle": practice.questionTitle,
                        "descriptionText": practice.descriptionText,
                        "scheduledDate": practice.scheduledDate,
                        "completedDate": practice.completedDate ?? NSNull(),
                        "rating": practice.rating,
                        "notes": practice.notes
                    ]
                    try await practiceRef.setData(practiceData, merge: true)
                }
            }
        }
        
        let sessions = try context.fetch(FetchDescriptor<RevisionSession>())
        for session in sessions {
            let sessionRef = db.collection("users").document(uid).collection("revisionSessions").document(session.id)
            let sessionData: [String: Any] = [
                "referenceTypeRaw": session.referenceTypeRaw,
                "referenceId": session.referenceId,
                "scheduledDate": session.scheduledDate,
                "completedDate": session.completedDate ?? NSNull(),
                "statusRaw": session.statusRaw,
                "notes": session.notes
            ]
            try await sessionRef.setData(sessionData, merge: true)
        }
        
        print("Successfully synced all goals, subjects, topics, answer practices, and revision sessions to Firestore.")
    }
    
    public func fetchRemoteData() async throws {
        guard let currentUser = Auth.auth().currentUser else { return }
        let uid = currentUser.uid
        guard let context = LocalDBService.shared.modelContext else { return }
        
        // Fetch existing local data to merge safely without #Predicate crashes
        let localGoals = try context.fetch(FetchDescriptor<Goal>())
        let localSubjects = try context.fetch(FetchDescriptor<Subject>())
        let localTopics = try context.fetch(FetchDescriptor<Topic>())
        let localPractices = try context.fetch(FetchDescriptor<AnswerPractice>())
        let localSessions = try context.fetch(FetchDescriptor<RevisionSession>())
        
        let goalsSnapshot = try await db.collection("users").document(uid).collection("goals").getDocuments()
        
        for goalDoc in goalsSnapshot.documents {
            let data = goalDoc.data()
            let goalId = goalDoc.documentID
            
            let goal = localGoals.first(where: { $0.id == goalId }) ?? Goal(id: goalId, title: "", targetDate: Date())
            
            goal.title = data["title"] as? String ?? "Untitled"
            goal.descriptionText = data["descriptionText"] as? String ?? ""
            if let targetDate = data["targetDate"] as? Timestamp { goal.targetDate = targetDate.dateValue() }
            if let createdAt = data["createdAt"] as? Timestamp { goal.createdAt = createdAt.dateValue() }
            goal.colorThemeHex = data["colorThemeHex"] as? String ?? "#007AFF"
            goal.statusRaw = data["statusRaw"] as? String ?? ItemStatus.active.rawValue
            
            if !localGoals.contains(where: { $0.id == goalId }) { context.insert(goal) }
            
            // Subjects
            let subjectsSnapshot = try await goalDoc.reference.collection("subjects").getDocuments()
            for subjectDoc in subjectsSnapshot.documents {
                let subjectData = subjectDoc.data()
                let subjectId = subjectDoc.documentID
                
                let subject = localSubjects.first(where: { $0.id == subjectId }) ?? Subject(id: subjectId, name: "")
                
                subject.name = subjectData["name"] as? String ?? "Untitled"
                subject.priority = subjectData["priority"] as? Int ?? 1
                subject.colorThemeHex = subjectData["colorThemeHex"] as? String ?? "#007AFF"
                if let createdAt = subjectData["createdAt"] as? Timestamp { subject.createdAt = createdAt.dateValue() }
                
                if !localSubjects.contains(where: { $0.id == subjectId }) {
                    context.insert(subject)
                    if !goal.subjects.contains(where: { $0.id == subjectId }) {
                        goal.subjects.append(subject)
                    }
                }
                
                // Topics
                let topicsSnapshot = try await subjectDoc.reference.collection("topics").getDocuments()
                for topicDoc in topicsSnapshot.documents {
                    let topicData = topicDoc.data()
                    let topicId = topicDoc.documentID
                    
                    let topic = localTopics.first(where: { $0.id == topicId }) ?? Topic(id: topicId, title: "")
                    
                    topic.title = topicData["title"] as? String ?? "Untitled"
                    topic.notes = topicData["notes"] as? String ?? ""
                    topic.importance = topicData["importance"] as? Int ?? 1
                    topic.difficultyRaw = topicData["difficultyRaw"] as? Int ?? ItemDifficulty.medium.rawValue
                    topic.estimatedRevisionMinutes = topicData["estimatedRevisionMinutes"] as? Int ?? 30
                    topic.revisionCount = topicData["revisionCount"] as? Int ?? 0
                    topic.confidenceLevelRaw = topicData["confidenceLevelRaw"] as? Int ?? ConfidenceLevel.medium.rawValue
                    
                    if !localTopics.contains(where: { $0.id == topicId }) {
                        context.insert(topic)
                        if !subject.topics.contains(where: { $0.id == topicId }) {
                            subject.topics.append(topic)
                        }
                    }
                }
                
                // Answer Practices
                let practicesSnapshot = try await subjectDoc.reference.collection("answerPractices").getDocuments()
                for practiceDoc in practicesSnapshot.documents {
                    let practiceData = practiceDoc.data()
                    let practiceId = practiceDoc.documentID
                    
                    let practice = localPractices.first(where: { $0.id == practiceId }) ?? AnswerPractice(id: practiceId, questionTitle: "", scheduledDate: Date())
                    
                    practice.questionTitle = practiceData["questionTitle"] as? String ?? "Untitled"
                    practice.descriptionText = practiceData["descriptionText"] as? String ?? ""
                    if let sched = practiceData["scheduledDate"] as? Timestamp { practice.scheduledDate = sched.dateValue() }
                    if let comp = practiceData["completedDate"] as? Timestamp { practice.completedDate = comp.dateValue() }
                    practice.rating = practiceData["rating"] as? Int ?? 0
                    practice.notes = practiceData["notes"] as? String ?? ""
                    
                    if !localPractices.contains(where: { $0.id == practiceId }) {
                        context.insert(practice)
                        if !subject.answerPractices.contains(where: { $0.id == practiceId }) {
                            subject.answerPractices.append(practice)
                        }
                    }
                }
            }
        }
        
        let sessionsSnapshot = try await db.collection("users").document(uid).collection("revisionSessions").getDocuments()
        for sessionDoc in sessionsSnapshot.documents {
            let sessionData = sessionDoc.data()
            let sessionId = sessionDoc.documentID
            
            let refTypeRaw = sessionData["referenceTypeRaw"] as? String ?? RevisionType.topic.rawValue
            let refId = sessionData["referenceId"] as? String ?? ""
            let schedDate = (sessionData["scheduledDate"] as? Timestamp)?.dateValue() ?? Date()
            
            let session = localSessions.first(where: { $0.id == sessionId }) ?? RevisionSession(id: sessionId, referenceType: RevisionType(rawValue: refTypeRaw) ?? .topic, referenceId: refId, scheduledDate: schedDate)
            
            if let comp = sessionData["completedDate"] as? Timestamp { session.completedDate = comp.dateValue() }
            session.statusRaw = sessionData["statusRaw"] as? String ?? ItemStatus.active.rawValue
            session.notes = sessionData["notes"] as? String ?? ""
            
            if !localSessions.contains(where: { $0.id == sessionId }) {
                context.insert(session)
            }
        }
        
        try LocalDBService.shared.save()
        print("Successfully down-synced and merged all data from Firestore!")
    }
}
