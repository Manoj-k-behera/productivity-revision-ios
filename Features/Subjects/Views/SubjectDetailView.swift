import SwiftUI
import SwiftData

struct SubjectDetailView: View {
    @Bindable var subject: Subject
    @Environment(\.modelContext) private var modelContext
    @State private var showingAddTopic = false
    
    var body: some View {
        List {
            Section(header: Text("Topics")) {
                if subject.topics.isEmpty {
                    Text("No topics added yet.")
                        .foregroundColor(.secondary)
                        .font(.footnote)
                } else {
                    ForEach(subject.topics.sorted(by: { $0.createdAt > $1.createdAt })) { topic in
                        NavigationLink(destination: Text("Topic Detail: \(topic.title)")) {
                            VStack(alignment: .leading) {
                                Text(topic.title).font(.headline)
                                HStack {
                                    Text("Rev: \(topic.revisionCount)")
                                    Spacer()
                                    Text("Difficulty: \(String(describing: topic.difficulty))")
                                }
                                .font(.caption)
                                .foregroundColor(.secondary)
                            }
                        }
                    }
                    .onDelete(perform: deleteTopics)
                }
            }
        }
        .navigationTitle(subject.name)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showingAddTopic = true }) {
                    Image(systemName: "doc.badge.plus")
                }
            }
        }
        .sheet(isPresented: $showingAddTopic) {
            AddTopicView(subject: subject)
        }
    }
    
    private func deleteTopics(offsets: IndexSet) {
        withAnimation {
            let sortedTopics = subject.topics.sorted(by: { $0.createdAt > $1.createdAt })
            for index in offsets {
                let topic = sortedTopics[index]
                modelContext.delete(topic)
                subject.topics.removeAll(where: { $0.id == topic.id })
            }
            try? LocalDBService.shared.save()
        }
    }
}

struct AddTopicView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    let subject: Subject
    
    @State private var title = ""
    @State private var notes = ""
    @State private var difficulty = ItemDifficulty.medium
    @State private var estimatedMinutes = 30
    
    var body: some View {
        NavigationStack {
            Form {
                TextField("Topic Title", text: $title)
                TextField("Notes / Link", text: $notes)
                
                Picker("Difficulty", selection: $difficulty) {
                    Text("Easy").tag(ItemDifficulty.easy)
                    Text("Medium").tag(ItemDifficulty.medium)
                    Text("Hard").tag(ItemDifficulty.hard)
                }
                
                Stepper("Est. Time: \(estimatedMinutes) min", value: $estimatedMinutes, in: 5...240, step: 5)
            }
            .navigationTitle("New Topic")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveTopic()
                    }
                    .disabled(title.isEmpty)
                }
            }
        }
    }
    
    private func saveTopic() {
        let newTopic = Topic(title: title, notes: notes, difficulty: difficulty, estimatedRevisionMinutes: estimatedMinutes)
        modelContext.insert(newTopic)
        newTopic.subject = subject
        subject.topics.append(newTopic)
        try? LocalDBService.shared.save()
        dismiss()
    }
}
