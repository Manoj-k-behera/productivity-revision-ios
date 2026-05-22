import SwiftUI
import Charts
import SwiftData

struct AnalyticsDashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var goals: [Goal]
    @Query private var subjects: [Subject]
    @Query private var topics: [Topic]
    @Query(sort: \RevisionSession.completedDate, order: .reverse) private var sessions: [RevisionSession]
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    
                    // 1. High Level Stats
                    HStack {
                        StatBox(title: "Total Goals", value: "\(goals.count)", color: .blue)
                        StatBox(title: "Subjects", value: "\(subjects.count)", color: .purple)
                        StatBox(title: "Topics", value: "\(topics.count)", color: .orange)
                    }
                    .padding(.horizontal)
                    
                    // NEW: Actionable Insights
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Actionable Insights")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 15) {
                                // Subject Strength
                                let subjectStats = subjects.map { s -> (name: String, avg: Double) in
                                    if s.topics.isEmpty { return (s.name, -1.0) }
                                    let sum = s.topics.reduce(0.0) { $0 + Double($1.confidenceLevelRaw) }
                                    return (s.name, sum / Double(s.topics.count))
                                }.filter { $0.avg >= 0 }.sorted { $0.avg < $1.avg }
                                
                                if let weakest = subjectStats.first {
                                    InsightCard(icon: "exclamationmark.triangle.fill", title: "Weakest Subject", value: weakest.name, color: .red)
                                }
                                if let strongest = subjectStats.last {
                                    InsightCard(icon: "star.fill", title: "Strongest Subject", value: strongest.name, color: .green)
                                }
                                
                                // Critical Topics
                                let critical = topics.filter { $0.difficulty == .hard && $0.confidenceLevel == .hard }
                                if !critical.isEmpty {
                                    InsightCard(icon: "flame.fill", title: "Critical Topics", value: "\(critical.count) need attention", color: .orange)
                                }
                                
                                // Neglected Topics
                                let calendar = Calendar.current
                                let twoWeeksAgo = calendar.date(byAdding: .day, value: -14, to: Date()) ?? Date()
                                let neglected = topics.filter { $0.revisionCount == 0 || ($0.lastRevisionDate ?? Date()) < twoWeeksAgo }
                                if !neglected.isEmpty {
                                    InsightCard(icon: "clock.badge.exclamationmark.fill", title: "Neglected Topics", value: "\(neglected.count) forgotten", color: .purple)
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    
                    // 2. Goal Progress
                    VStack(alignment: .leading) {
                        Text("Goal Completion")
                            .font(.headline)
                        
                        Chart {
                            let completed = goals.filter { $0.status == .completed }.count
                            let active = goals.filter { $0.status == .active }.count
                            let archived = goals.filter { $0.status == .archived }.count
                            
                            SectorMark(angle: .value("Count", completed), innerRadius: .ratio(0.5))
                                .foregroundStyle(Color.green)
                                .annotation(position: .overlay) { Text(completed > 0 ? "\(completed)" : "").font(.caption).foregroundColor(.white) }
                            SectorMark(angle: .value("Count", active), innerRadius: .ratio(0.5))
                                .foregroundStyle(Color.blue)
                                .annotation(position: .overlay) { Text(active > 0 ? "\(active)" : "").font(.caption).foregroundColor(.white) }
                            SectorMark(angle: .value("Count", archived), innerRadius: .ratio(0.5))
                                .foregroundStyle(Color.gray)
                                .annotation(position: .overlay) { Text(archived > 0 ? "\(archived)" : "").font(.caption).foregroundColor(.white) }
                        }
                        .frame(height: 200)
                        
                        HStack(spacing: 15) {
                            Circle().fill(.green).frame(width: 10, height: 10)
                            Text("Completed").font(.caption)
                            Circle().fill(.blue).frame(width: 10, height: 10)
                            Text("Active").font(.caption)
                            Circle().fill(.gray).frame(width: 10, height: 10)
                            Text("Archived").font(.caption)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 8)
                    }
                    .padding()
                    .background(ColorTheme.secondaryBackground)
                    .cornerRadius(15)
                    .padding(.horizontal)
                    
                    // 3. Subject Focus Volume
                    VStack(alignment: .leading) {
                        Text("Study Volume by Subject")
                            .font(.headline)
                        Text("Total revisions completed per subject")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Chart {
                            ForEach(subjects.sorted(by: { s1, s2 in
                                s1.topics.reduce(0) { $0 + $1.revisionCount } > s2.topics.reduce(0) { $0 + $1.revisionCount }
                            })) { subject in
                                let totalRevisions = subject.topics.reduce(0) { $0 + $1.revisionCount }
                                BarMark(
                                    x: .value("Revisions", totalRevisions),
                                    y: .value("Subject", subject.name)
                                )
                                .foregroundStyle(subject.color)
                            }
                        }
                        .frame(height: max(200, CGFloat(subjects.count * 40)))
                    }
                    .padding()
                    .background(ColorTheme.secondaryBackground)
                    .cornerRadius(15)
                    .padding(.horizontal)
                    
                    // 4. Topic Difficulty vs Confidence
                    HStack(spacing: 16) {
                        VStack {
                            Text("Difficulty")
                                .font(.subheadline)
                                .fontWeight(.bold)
                            Chart {
                                let easy = topics.filter { $0.difficulty == .easy }.count
                                let medium = topics.filter { $0.difficulty == .medium }.count
                                let hard = topics.filter { $0.difficulty == .hard }.count
                                
                                BarMark(x: .value("Diff", "E"), y: .value("Count", easy)).foregroundStyle(.green)
                                BarMark(x: .value("Diff", "M"), y: .value("Count", medium)).foregroundStyle(.blue)
                                BarMark(x: .value("Diff", "H"), y: .value("Count", hard)).foregroundStyle(.red)
                            }
                            .frame(height: 120)
                        }
                        .padding()
                        .background(ColorTheme.secondaryBackground)
                        .cornerRadius(15)
                        
                        VStack {
                            Text("Confidence")
                                .font(.subheadline)
                                .fontWeight(.bold)
                            Chart {
                                let easy = topics.filter { $0.confidenceLevel == .easy }.count
                                let medium = topics.filter { $0.confidenceLevel == .medium }.count
                                let hard = topics.filter { $0.confidenceLevel == .hard }.count
                                
                                BarMark(x: .value("Conf", "E"), y: .value("Count", easy)).foregroundStyle(.green)
                                BarMark(x: .value("Conf", "M"), y: .value("Count", medium)).foregroundStyle(.blue)
                                BarMark(x: .value("Conf", "H"), y: .value("Count", hard)).foregroundStyle(.red)
                            }
                            .frame(height: 120)
                        }
                        .padding()
                        .background(ColorTheme.secondaryBackground)
                        .cornerRadius(15)
                    }
                    .padding(.horizontal)
                    
                    // 5. Historical Consistency (Last 7 Days)
                    VStack(alignment: .leading) {
                        Text("Consistency (Last 7 Days)")
                            .font(.headline)
                        
                        let calendar = Calendar.current
                        let today = calendar.startOfDay(for: Date())
                        let chartData: [(day: String, count: Int)] = (0..<7).reversed().map { dayOffset in
                            let targetDate = calendar.date(byAdding: .day, value: -dayOffset, to: today)!
                            let count = sessions.filter {
                                guard let comp = $0.completedDate else { return false }
                                return calendar.isDate(comp, inSameDayAs: targetDate)
                            }.count
                            
                            let formatter = DateFormatter()
                            formatter.dateFormat = "EEE"
                            let dayName = formatter.string(from: targetDate)
                            return (dayName, count)
                        }
                        
                        Chart {
                            ForEach(chartData, id: \.day) { data in
                                LineMark(
                                    x: .value("Day", data.day),
                                    y: .value("Sessions", data.count)
                                )
                                .symbol(Circle())
                                .foregroundStyle(ColorTheme.accent)
                                .interpolationMethod(.catmullRom)
                            }
                        }
                        .chartXAxis {
                            AxisMarks(values: .automatic) { _ in
                                AxisValueLabel()
                            }
                        }
                        .frame(height: 200)
                    }
                    .padding()
                    .background(ColorTheme.secondaryBackground)
                    .cornerRadius(15)
                    .padding(.horizontal)
                    
                    Spacer().frame(height: 30)
                }
                .padding(.vertical)
            }
            .navigationTitle("Analytics")
            .background(ColorTheme.background.ignoresSafeArea())
        }
    }
}

struct StatBox: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack {
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(color)
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(ColorTheme.secondaryBackground)
        .cornerRadius(10)
    }
}

struct InsightCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(color.opacity(0.2)).frame(width: 40, height: 40)
                Image(systemName: icon).foregroundColor(color).font(.system(size: 18))
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.caption).foregroundColor(.secondary)
                Text(value).font(.subheadline).fontWeight(.bold)
            }
        }
        .padding()
        .background(ColorTheme.secondaryBackground)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 3, x: 0, y: 1)
    }
}
