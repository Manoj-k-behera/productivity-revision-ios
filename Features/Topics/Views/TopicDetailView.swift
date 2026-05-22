import SwiftUI
import SwiftData

struct TopicDetailView: View {
    @Bindable var topic: Topic
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var showingReviewSheet = false
    @State private var showingEditSheet = false
    @State private var showingDeleteConfirm = false
    
    var body: some View {
        List {
            Section("Notes & Links") {
                Text(topic.notes.isEmpty ? "No notes added." : topic.notes)
                    .font(.body)
            }
            
            Section("Status") {
                HStack {
                    Text("Difficulty")
                    Spacer()
                    Text("\(String(describing: topic.difficulty))")
                        .foregroundColor(.secondary)
                }
                HStack {
                    Text("Confidence")
                    Spacer()
                    Text("\(String(describing: topic.confidenceLevel))")
                        .foregroundColor(.secondary)
                }
            }
            
            Section("Revision Tracking") {
                HStack {
                    Text("Revision Count")
                    Spacer()
                    Text("\(topic.revisionCount)")
                        .foregroundColor(.secondary)
                }
                
                if let last = topic.lastRevisionDate {
                    HStack {
                        Text("Last Revised")
                        Spacer()
                        Text(last, style: .date)
                            .foregroundColor(.secondary)
                    }
                }
                
                if let next = topic.nextRevisionDate {
                    HStack {
                        Text("Next Revision")
                        Spacer()
                        Text(next, style: .date)
                            .foregroundColor(.secondary)
                    }
                }
            }
            Section {
                Button(action: {
                    showingReviewSheet = true
                }) {
                    HStack {
                        Spacer()
                        Text("Review Now")
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        Spacer()
                    }
                }
                .listRowBackground(ColorTheme.accent)
            }
        }
        .navigationTitle(topic.title)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button(action: { showingEditSheet = true }) {
                        Label("Edit Topic", systemImage: "pencil")
                    }
                    Button(role: .destructive, action: { showingDeleteConfirm = true }) {
                        Label("Delete Topic", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $showingReviewSheet) {
            RevisionReviewSheet(topic: topic)
        }
        .sheet(isPresented: $showingEditSheet) {
            EditTopicSheet(topic: topic)
        }
        .alert("Delete Topic?", isPresented: $showingDeleteConfirm) {
            Button("Delete", role: .destructive) {
                deleteTopic()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Are you sure you want to delete this topic? All history will be lost. This cannot be undone.")
        }
    }
    
    private func deleteTopic() {
        modelContext.delete(topic)
        try? LocalDBService.shared.save()
        dismiss()
    }
}

struct EditTopicSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var topic: Topic
    
    var body: some View {
        NavigationStack {
            Form {
                TextField("Topic Title", text: $topic.title)
                TextField("Notes / Link", text: $topic.notes)
                
                Picker("Difficulty", selection: $topic.difficulty) {
                    Text("Easy").tag(ItemDifficulty.easy)
                    Text("Medium").tag(ItemDifficulty.medium)
                    Text("Hard").tag(ItemDifficulty.hard)
                }
                
                Stepper("Est. Time: \(topic.estimatedRevisionMinutes) min", value: $topic.estimatedRevisionMinutes, in: 5...240, step: 5)
            }
            .navigationTitle("Edit Topic")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        try? LocalDBService.shared.save()
                        dismiss()
                    }
                    .disabled(topic.title.isEmpty)
                }
            }
        }
    }
}
