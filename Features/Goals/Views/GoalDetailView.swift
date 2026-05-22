import SwiftUI
import SwiftData

struct GoalDetailView: View {
    @Bindable var goal: Goal
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var showingAddSubject = false
    @State private var showingEditSheet = false
    @State private var showingDeleteConfirm = false
    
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
                Menu {
                    Button(action: { showingAddSubject = true }) {
                        Label("Add Subject", systemImage: "folder.badge.plus")
                    }
                    Button(action: { showingEditSheet = true }) {
                        Label("Edit Goal", systemImage: "pencil")
                    }
                    Button(role: .destructive, action: { showingDeleteConfirm = true }) {
                        Label("Delete Goal", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $showingAddSubject) {
            AddSubjectView(goal: goal)
        }
        .sheet(isPresented: $showingEditSheet) {
            EditGoalSheet(goal: goal)
        }
        .alert("Delete Goal?", isPresented: $showingDeleteConfirm) {
            Button("Delete", role: .destructive) {
                deleteGoal()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Are you sure you want to delete this goal? All subjects and topics under it will also be deleted. This cannot be undone.")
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
    
    private func deleteGoal() {
        modelContext.delete(goal)
        try? LocalDBService.shared.save()
        dismiss()
    }
}

struct EditGoalSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var goal: Goal
    @State private var selectedColor: Color = .blue
    
    var body: some View {
        NavigationStack {
            Form {
                TextField("Goal Title", text: $goal.title)
                TextField("Description", text: $goal.descriptionText)
                DatePicker("Target Date", selection: $goal.targetDate, displayedComponents: .date)
                ColorPicker("Theme Color", selection: $selectedColor)
            }
            .navigationTitle("Edit Goal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        goal.colorThemeHex = selectedColor.toHex() ?? "#0000FF"
                        try? LocalDBService.shared.save()
                        dismiss()
                    }
                    .disabled(goal.title.isEmpty)
                }
            }
            .onAppear {
                selectedColor = Color(hex: goal.colorThemeHex) ?? .blue
            }
        }
    }
}
