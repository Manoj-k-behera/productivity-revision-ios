import SwiftUI
import SwiftData

struct AnswerPracticeListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \AnswerPractice.scheduledDate) private var practices: [AnswerPractice]
    @State private var showingAddSheet = false
    
    var body: some View {
        NavigationStack {
            List {
                let pending = practices.filter { $0.completedDate == nil }
                let completed = practices.filter { $0.completedDate != nil }
                
                if !pending.isEmpty {
                    Section("Upcoming Tasks") {
                        ForEach(pending) { practice in
                            NavigationLink(destination: AnswerPracticeDetailView(practice: practice)) {
                                AnswerPracticeRow(practice: practice)
                            }
                        }
                        .onDelete(perform: deletePending)
                    }
                }
                
                if !completed.isEmpty {
                    Section("Completed") {
                        ForEach(completed.sorted(by: { $0.completedDate! > $1.completedDate! })) { practice in
                            NavigationLink(destination: AnswerPracticeDetailView(practice: practice)) {
                                AnswerPracticeRow(practice: practice)
                            }
                        }
                        .onDelete(perform: deleteCompleted)
                    }
                }
                
                if practices.isEmpty {
                    Text("No answer writing tasks scheduled. Add one to start practicing!")
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Writing Practice")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddSheet = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddAnswerPracticeSheet()
            }
        }
    }
    
    private func deletePending(offsets: IndexSet) {
        let pending = practices.filter { $0.completedDate == nil }
        for index in offsets {
            modelContext.delete(pending[index])
        }
        try? LocalDBService.shared.save()
    }
    
    private func deleteCompleted(offsets: IndexSet) {
        let completed = practices.filter { $0.completedDate != nil }.sorted(by: { $0.completedDate! > $1.completedDate! })
        for index in offsets {
            modelContext.delete(completed[index])
        }
        try? LocalDBService.shared.save()
    }
}

struct AnswerPracticeRow: View {
    let practice: AnswerPractice
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(practice.questionTitle).font(.headline)
            HStack {
                Text(practice.subject?.name ?? "No Subject")
                Spacer()
                if practice.completedDate != nil {
                    HStack(spacing: 2) {
                        ForEach(0..<practice.rating, id: \.self) { _ in
                            Image(systemName: "star.fill").foregroundColor(.yellow).font(.caption)
                        }
                    }
                } else {
                    Text(practice.scheduledDate, style: .date)
                }
            }
            .font(.caption)
            .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}
