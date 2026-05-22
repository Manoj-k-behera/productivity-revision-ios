import SwiftUI
import SwiftData

struct AnswerWritingTrackerView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \AnswerPractice.scheduledDate, order: .reverse) private var practices: [AnswerPractice]
    @State private var showingAddPractice = false
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(practices) { practice in
                    VStack(alignment: .leading, spacing: 5) {
                        Text(practice.questionTitle).font(.headline)
                        if practice.completedDate != nil {
                            HStack {
                                Image(systemName: "checkmark.circle.fill").foregroundColor(.green)
                                Text("Completed").font(.caption).foregroundColor(.green)
                                Spacer()
                                Text("Rating: \(practice.rating)/5").font(.caption).bold()
                            }
                        } else {
                            HStack {
                                Image(systemName: "clock").foregroundColor(.orange)
                                Text("Scheduled: \(practice.scheduledDate, style: .date)").font(.caption).foregroundColor(.orange)
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle("Answer Practice")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddPractice = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddPractice) {
                AddAnswerPracticeView()
            }
        }
    }
}
