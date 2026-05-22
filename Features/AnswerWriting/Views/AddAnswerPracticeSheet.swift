import SwiftUI
import SwiftData

struct AddAnswerPracticeSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var subjects: [Subject]
    
    @State private var title = ""
    @State private var description = ""
    @State private var scheduledDate = Date()
    @State private var selectedSubject: Subject?
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Task Details")) {
                    TextField("Question / Topic", text: $title)
                    TextField("Description", text: $description)
                    DatePicker("Schedule Date", selection: $scheduledDate, displayedComponents: .date)
                }
                
                Section(header: Text("Link to Subject")) {
                    if subjects.isEmpty {
                        Text("No subjects available. Create a subject in the Dashboard first to link it.")
                            .foregroundColor(.secondary)
                            .font(.caption)
                    } else {
                        Picker("Subject", selection: $selectedSubject) {
                            Text("None").tag(Subject?.none)
                            ForEach(subjects) { subject in
                                Text(subject.name).tag(Subject?.some(subject))
                            }
                        }
                    }
                }
            }
            .navigationTitle("New Practice")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        savePractice()
                    }
                    .disabled(title.isEmpty)
                }
            }
            .onAppear {
                if !subjects.isEmpty && selectedSubject == nil {
                    selectedSubject = subjects.first
                }
            }
        }
    }
    
    private func savePractice() {
        let newPractice = AnswerPractice(questionTitle: title, descriptionText: description, scheduledDate: scheduledDate)
        if let subject = selectedSubject {
            newPractice.subject = subject
            subject.answerPractices.append(newPractice)
        }
        modelContext.insert(newPractice)
        try? LocalDBService.shared.save()
        
        // Schedule the daily digest
        NotificationService.shared.scheduleDailyDigest()
        
        dismiss()
    }
}
