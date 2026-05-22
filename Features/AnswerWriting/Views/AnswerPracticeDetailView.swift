import SwiftUI
import SwiftData

struct AnswerPracticeDetailView: View {
    @Bindable var practice: AnswerPractice
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var showingEditSheet = false
    @State private var showingDeleteConfirm = false
    @State private var showingCompleteSheet = false
    
    var body: some View {
        List {
            Section(header: Text("Details")) {
                if !practice.descriptionText.isEmpty {
                    Text(practice.descriptionText)
                        .font(.body)
                }
                HStack {
                    Text("Scheduled:")
                    Spacer()
                    Text(practice.scheduledDate, style: .date)
                        .foregroundColor(.secondary)
                }
                if let subject = practice.subject {
                    HStack {
                        Text("Subject:")
                        Spacer()
                        Text(subject.name)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            if let completed = practice.completedDate {
                Section(header: Text("Evaluation")) {
                    HStack {
                        Text("Completed:")
                        Spacer()
                        Text(completed, style: .date)
                            .foregroundColor(.secondary)
                    }
                    HStack {
                        Text("Rating:")
                        Spacer()
                        HStack(spacing: 2) {
                            ForEach(0..<practice.rating, id: \.self) { _ in
                                Image(systemName: "star.fill").foregroundColor(.yellow)
                            }
                        }
                    }
                    if !practice.notes.isEmpty {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Notes:")
                            Text(practice.notes).foregroundColor(.secondary)
                        }
                    }
                }
            } else {
                Section {
                    Button(action: { showingCompleteSheet = true }) {
                        HStack {
                            Spacer()
                            Text("Mark as Completed")
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                            Spacer()
                        }
                    }
                    .listRowBackground(ColorTheme.accent)
                }
            }
        }
        .navigationTitle(practice.questionTitle)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button(action: { showingEditSheet = true }) {
                        Label("Edit", systemImage: "pencil")
                    }
                    if practice.completedDate != nil {
                        Button(action: { showingCompleteSheet = true }) {
                            Label("Update Evaluation", systemImage: "star")
                        }
                    }
                    Button(role: .destructive, action: { showingDeleteConfirm = true }) {
                        Label("Delete", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $showingCompleteSheet) {
            CompletePracticeSheet(practice: practice)
        }
        .sheet(isPresented: $showingEditSheet) {
            EditPracticeSheet(practice: practice)
        }
        .alert("Delete Practice?", isPresented: $showingDeleteConfirm) {
            Button("Delete", role: .destructive) {
                modelContext.delete(practice)
                try? LocalDBService.shared.save()
                dismiss()
            }
            Button("Cancel", role: .cancel) { }
        }
    }
}

struct CompletePracticeSheet: View {
    @Bindable var practice: AnswerPractice
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Evaluation")) {
                    Picker("Rating", selection: $practice.rating) {
                        Text("1 Star").tag(1)
                        Text("2 Stars").tag(2)
                        Text("3 Stars").tag(3)
                        Text("4 Stars").tag(4)
                        Text("5 Stars").tag(5)
                    }
                    .pickerStyle(.wheel)
                    
                    TextField("Post-writing notes (optional)", text: $practice.notes, axis: .vertical)
                        .lineLimit(4...8)
                }
            }
            .navigationTitle("Complete Practice")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if practice.completedDate == nil {
                            practice.completedDate = Date()
                        }
                        if practice.rating == 0 {
                            practice.rating = 3 // default
                        }
                        try? LocalDBService.shared.save()
                        dismiss()
                    }
                }
            }
        }
    }
}

struct EditPracticeSheet: View {
    @Bindable var practice: AnswerPractice
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            Form {
                TextField("Question / Topic", text: $practice.questionTitle)
                TextField("Description", text: $practice.descriptionText)
                DatePicker("Schedule Date", selection: $practice.scheduledDate, displayedComponents: .date)
            }
            .navigationTitle("Edit Practice")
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
                    .disabled(practice.questionTitle.isEmpty)
                }
            }
        }
    }
}
