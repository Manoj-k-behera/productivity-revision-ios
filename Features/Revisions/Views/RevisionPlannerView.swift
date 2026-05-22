import SwiftUI
import SwiftData

struct RevisionPlannerView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<Topic> { $0.nextRevisionDate != nil }, sort: \Topic.nextRevisionDate)
    private var pendingTopics: [Topic]
    
    var body: some View {
        NavigationStack {
            List {
                let endOfToday = Calendar.current.date(bySettingHour: 23, minute: 59, second: 59, of: Date()) ?? Date()
                let overdue = pendingTopics.filter { $0.nextRevisionDate! <= endOfToday }
                let upcoming = pendingTopics.filter { $0.nextRevisionDate! > endOfToday }
                
                if !overdue.isEmpty {
                    Section(header: Text("Due Today & Overdue").foregroundColor(.red)) {
                        ForEach(overdue) { topic in
                            RevisionTopicRow(topic: topic)
                        }
                    }
                }
                
                if !upcoming.isEmpty {
                    Section(header: Text("Upcoming Revisions")) {
                        ForEach(upcoming) { topic in
                            RevisionTopicRow(topic: topic)
                        }
                    }
                }
                
                if pendingTopics.isEmpty {
                    Text("No revisions scheduled! Great job.")
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Revision Planner")
        }
    }
}

struct RevisionTopicRow: View {
    @Bindable var topic: Topic
    @Environment(\.modelContext) private var modelContext
    @State private var showingReviewSheet = false
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(topic.title).font(.headline)
                Text(topic.subject?.name ?? "Unknown Subject")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
            Button("Review") {
                showingReviewSheet = true
            }
            .buttonStyle(.borderedProminent)
            .tint(ColorTheme.accent)
        }
        .padding(.vertical, 4)
        .sheet(isPresented: $showingReviewSheet) {
            RevisionReviewSheet(topic: topic)
        }
    }
}

struct RevisionReviewSheet: View {
    @Bindable var topic: Topic
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 30) {
                Text("How was the revision?")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                HStack(spacing: 20) {
                    Button(action: { submitReview(confidence: .hard) }) {
                        Text("Hard")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .tint(.red)
                    
                    Button(action: { submitReview(confidence: .medium) }) {
                        Text("Good")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.blue)
                    
                    Button(action: { submitReview(confidence: .easy) }) {
                        Text("Easy")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .tint(.green)
                }
                .padding()
                Spacer()
            }
            .padding()
            .navigationTitle(topic.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
    
    private func submitReview(confidence: ConfidenceLevel) {
        topic.revisionCount += 1
        topic.confidenceLevel = confidence
        topic.lastRevisionDate = Date()
        
        topic.nextRevisionDate = SpacedRepetitionEngine.calculateNextRevisionDate(
            revisionCount: topic.revisionCount,
            confidenceLevel: confidence,
            difficulty: topic.difficulty
        )
        
        let session = RevisionSession(referenceType: .topic, referenceId: topic.id, scheduledDate: topic.lastRevisionDate ?? Date())
        session.completedDate = Date()
        session.status = .completed
        modelContext.insert(session)
        
        NotificationService.shared.scheduleDailyDigest()
        
        try? LocalDBService.shared.save()
        dismiss()
    }
}
