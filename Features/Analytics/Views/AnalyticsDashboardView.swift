import SwiftUI
import Charts
import SwiftData

struct AnalyticsDashboardView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var topics: [Topic]
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    
                    Text("Productivity Trends")
                        .font(.title2)
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)
                    
                    // Chart 1: Revisions by Difficulty
                    VStack(alignment: .leading) {
                        Text("Topics by Difficulty")
                            .font(.headline)
                        
                        Chart {
                            let easy = topics.filter { $0.difficulty == .easy }.count
                            let medium = topics.filter { $0.difficulty == .medium }.count
                            let hard = topics.filter { $0.difficulty == .hard }.count
                            
                            BarMark(x: .value("Difficulty", "Easy"), y: .value("Count", easy))
                                .foregroundStyle(Color.green)
                            BarMark(x: .value("Difficulty", "Medium"), y: .value("Count", medium))
                                .foregroundStyle(Color.blue)
                            BarMark(x: .value("Difficulty", "Hard"), y: .value("Count", hard))
                                .foregroundStyle(Color.red)
                        }
                        .frame(height: 200)
                    }
                    .padding()
                    .background(ColorTheme.secondaryBackground)
                    .cornerRadius(15)
                    .padding(.horizontal)
                    
                    // Chart 2: Revisions by Confidence
                    VStack(alignment: .leading) {
                        Text("Confidence Levels")
                            .font(.headline)
                        
                        Chart {
                            let easy = topics.filter { $0.confidenceLevel == .easy }.count
                            let medium = topics.filter { $0.confidenceLevel == .medium }.count
                            let hard = topics.filter { $0.confidenceLevel == .hard }.count
                            
                            SectorMark(angle: .value("Count", easy), innerRadius: .ratio(0.5))
                                .foregroundStyle(Color.green)
                            SectorMark(angle: .value("Count", medium), innerRadius: .ratio(0.5))
                                .foregroundStyle(Color.blue)
                            SectorMark(angle: .value("Count", hard), innerRadius: .ratio(0.5))
                                .foregroundStyle(Color.red)
                        }
                        .frame(height: 200)
                    }
                    .padding()
                    .background(ColorTheme.secondaryBackground)
                    .cornerRadius(15)
                    .padding(.horizontal)
                    
                }
                .padding(.vertical)
            }
            .navigationTitle("Analytics")
            .background(ColorTheme.background.ignoresSafeArea())
        }
    }
}
