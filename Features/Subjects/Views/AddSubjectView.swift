import SwiftUI

struct AddSubjectView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    let goal: Goal
    
    @State private var name = ""
    @State private var priority = 1
    
    var body: some View {
        NavigationStack {
            Form {
                TextField("Subject Name (e.g. Distributed Systems)", text: $name)
                Stepper("Priority: \(priority)", value: $priority, in: 1...10)
            }
            .navigationTitle("New Subject")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveSubject()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
    
    private func saveSubject() {
        let newSubject = Subject(name: name, priority: priority, colorThemeHex: goal.colorThemeHex)
        modelContext.insert(newSubject)
        newSubject.goal = goal
        goal.subjects.append(newSubject)
        try? LocalDBService.shared.save()
        dismiss()
    }
}
