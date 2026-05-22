import SwiftUI
import SwiftData

struct AddAnswerPracticeView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    @State private var questionTitle = ""
    @State private var descriptionText = ""
    @State private var scheduledDate = Date()
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Task Details") {
                    TextField("Question / Task Title", text: $questionTitle)
                    TextField("Description", text: $descriptionText)
                }
                
                Section("Scheduling") {
                    DatePicker("Deadline", selection: $scheduledDate, displayedComponents: [.date, .hourAndMinute])
                }
            }
            .navigationTitle("New Practice Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveTask()
                    }
                    .disabled(questionTitle.isEmpty)
                }
            }
        }
    }
    
    private func saveTask() {
        let task = AnswerPractice(questionTitle: questionTitle, descriptionText: descriptionText, scheduledDate: scheduledDate)
        modelContext.insert(task)
        try? LocalDBService.shared.save()
        
        // Schedule notification
        NotificationService.shared.scheduleRevisionReminder(
            for: "Answer Practice: \(questionTitle)",
            date: scheduledDate,
            identifier: task.id
        )
        
        dismiss()
    }
}
