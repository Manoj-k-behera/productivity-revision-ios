import SwiftUI
import SwiftData

struct SubjectDetailView: View {
    @Bindable var subject: Subject
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var showingAddTopic = false
    @State private var showingEditSheet = false
    @State private var showingDeleteConfirm = false
    
    var body: some View {
        List {
            Section(header: Text("Topics")) {
                if subject.topics.isEmpty {
                    Text("No topics added yet.")
                        .foregroundColor(.secondary)
                        .font(.footnote)
                } else {
                    ForEach(subject.topics.sorted(by: { $0.createdAt > $1.createdAt })) { topic in
                        NavigationLink(destination: TopicDetailView(topic: topic)) {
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
                Menu {
                    Button(action: { showingAddTopic = true }) {
                        Label("Add Topic", systemImage: "doc.badge.plus")
                    }
                    Button(action: { showingEditSheet = true }) {
                        Label("Edit Subject", systemImage: "pencil")
                    }
                    Button(role: .destructive, action: { showingDeleteConfirm = true }) {
                        Label("Delete Subject", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $showingAddTopic) {
            AddTopicView(subject: subject)
        }
        .sheet(isPresented: $showingEditSheet) {
            EditSubjectSheet(subject: subject)
        }
        .alert("Delete Subject?", isPresented: $showingDeleteConfirm) {
            Button("Delete", role: .destructive) {
                deleteSubject()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Are you sure you want to delete this subject? All topics under it will also be deleted. This cannot be undone.")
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
    
    private func deleteSubject() {
        modelContext.delete(subject)
        try? LocalDBService.shared.save()
        dismiss()
    }
}

struct EditSubjectSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var subject: Subject
    @State private var selectedColor: Color = .blue
    
    var body: some View {
        NavigationStack {
            Form {
                TextField("Subject Name", text: $subject.name)
                Stepper("Priority: \(subject.priority)", value: $subject.priority, in: 1...10)
                ColorPicker("Theme Color", selection: $selectedColor)
            }
            .navigationTitle("Edit Subject")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        subject.colorThemeHex = selectedColor.toHex() ?? "#0000FF"
                        try? LocalDBService.shared.save()
                        dismiss()
                    }
                    .disabled(subject.name.isEmpty)
                }
            }
            .onAppear {
                selectedColor = Color(hex: subject.colorThemeHex) ?? .blue
            }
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
        
        // Kickstart the spaced repetition by scheduling the first review for tomorrow
        if let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: Date()) {
            newTopic.nextRevisionDate = tomorrow
            // Schedule the daily digest to ensure they get an evening catch-up reminder
            NotificationService.shared.scheduleDailyDigest()
        }
        
        modelContext.insert(newTopic)
        newTopic.subject = subject
        subject.topics.append(newTopic)
        try? LocalDBService.shared.save()
        dismiss()
    }
}
