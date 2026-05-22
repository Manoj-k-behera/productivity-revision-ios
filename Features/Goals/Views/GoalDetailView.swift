import SwiftUI
import SwiftData

struct GoalDetailView: View {
    @Bindable var goal: Goal
    @Environment(\.modelContext) private var modelContext
    @State private var showingAddSubject = false
    
    var body: some View {
        List {
            Section(header: Text("Details")) {
                Text(goal.descriptionText)
                    .font(.body)
                HStack {
                    Text("Target Date:")
                    Spacer()
                    Text(goal.targetDate, style: .date)
                        .foregroundColor(.secondary)
                }
            }
            
            Section(header: Text("Subjects")) {
                if goal.subjects.isEmpty {
                    Text("No subjects added yet. Add a subject to start planning topics.")
                        .foregroundColor(.secondary)
                        .font(.footnote)
                } else {
                    ForEach(goal.subjects.sorted(by: { $0.priority < $1.priority })) { subject in
                        NavigationLink(destination: SubjectDetailView(subject: subject)) {
                            HStack {
                                Circle()
                                    .fill(subject.color)
                                    .frame(width: 10, height: 10)
                                Text(subject.name)
                            }
                        }
                    }
                    .onDelete(perform: deleteSubjects)
                }
            }
        }
        .navigationTitle(goal.title)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showingAddSubject = true }) {
                    Image(systemName: "folder.badge.plus")
                }
            }
        }
        .sheet(isPresented: $showingAddSubject) {
            AddSubjectView(goal: goal)
        }
    }
    
    private func deleteSubjects(offsets: IndexSet) {
        withAnimation {
            let sortedSubjects = goal.subjects.sorted(by: { $0.priority < $1.priority })
            for index in offsets {
                let subject = sortedSubjects[index]
                modelContext.delete(subject)
                goal.subjects.removeAll(where: { $0.id == subject.id })
            }
            try? LocalDBService.shared.save()
        }
    }
}
