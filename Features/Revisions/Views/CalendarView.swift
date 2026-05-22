import SwiftUI
import SwiftData

struct CalendarView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var topics: [Topic]
    @Query private var practices: [AnswerPractice]
    
    @State private var selectedDate = Date()
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                DatePicker(
                    "Select Date",
                    selection: $selectedDate,
                    displayedComponents: .date
                )
                .datePickerStyle(.graphical)
                .padding()
                .background(ColorTheme.secondaryBackground)
                
                List {
                    Section(header: Text("Scheduled Revisions")) {
                        let filteredTopics = topics.filter { topic in
                            guard let next = topic.nextRevisionDate else { return false }
                            return Calendar.current.isDate(next, inSameDayAs: selectedDate)
                        }
                        
                        if filteredTopics.isEmpty {
                            Text("No revisions scheduled.")
                                .foregroundColor(.secondary)
                        } else {
                            ForEach(filteredTopics) { topic in
                                HStack {
                                    Text(topic.title)
                                    Spacer()
                                    Text("\(topic.subject?.name ?? "Unknown")")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                    }
                    
                    Section(header: Text("Answer Writing Tasks")) {
                        let filteredPractices = practices.filter { practice in
                            Calendar.current.isDate(practice.scheduledDate, inSameDayAs: selectedDate)
                        }
                        
                        if filteredPractices.isEmpty {
                            Text("No practices scheduled.")
                                .foregroundColor(.secondary)
                        } else {
                            ForEach(filteredPractices) { practice in
                                HStack {
                                    Text(practice.questionTitle)
                                    Spacer()
                                    if practice.completedDate != nil {
                                        Image(systemName: "checkmark.circle.fill").foregroundColor(.green)
                                    } else {
                                        Image(systemName: "clock").foregroundColor(.orange)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Calendar")
        }
    }
}
