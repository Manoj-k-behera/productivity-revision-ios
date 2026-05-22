import SwiftUI
import SwiftData

struct DashboardView: View {
    @StateObject private var viewModel = DashboardViewModel()
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    HStack {
                        VStack(alignment: .leading) {
                            Text("Welcome back,")
                                .font(.subheadline)
                                .foregroundColor(ColorTheme.secondaryText)
                            Text("Ready to learn? 🚀")
                                .font(.title2)
                                .fontWeight(.bold)
                        }
                        Spacer()
                        Circle()
                            .fill(ColorTheme.accent.opacity(0.2))
                            .frame(width: 40, height: 40)
                            .overlay(Image(systemName: "person.fill").foregroundColor(ColorTheme.accent))
                    }
                    .padding(.horizontal)
                    
                    // Metrics Cards
                    HStack(spacing: 15) {
                        MetricCard(title: "Active Goals", value: "\(viewModel.totalGoals)", icon: "target")
                        MetricCard(title: "Pending Revisions", value: "\(viewModel.pendingRevisions)", icon: "book.closed")
                    }
                    .padding(.horizontal)
                    
                    // Navigation Links
                    VStack(spacing: 15) {
                        NavigationLink(destination: GoalListView()) {
                            ActionCard(title: "Manage Goals", subtitle: "View and edit your preparation goals", icon: "list.bullet.rectangle", color: .blue)
                        }
                        
                        NavigationLink(destination: Text("Revision Planner View")) {
                            ActionCard(title: "Revision Planner", subtitle: "Scheduled spaced repetition", icon: "calendar.badge.clock", color: .orange)
                        }
                        
                        NavigationLink(destination: Text("Analytics View")) {
                            ActionCard(title: "Analytics", subtitle: "View your study trends", icon: "chart.bar.fill", color: .green)
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .background(ColorTheme.background.ignoresSafeArea())
            .navigationTitle("Dashboard")
            .navigationBarHidden(true)
            .onAppear {
                LocalDBService.shared.setup(context: modelContext)
                viewModel.fetchMetrics()
            }
        }
    }
}

struct MetricCard: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(ColorTheme.secondaryText)
                Spacer()
            }
            Text(value)
                .font(.title)
                .fontWeight(.bold)
            Text(title)
                .font(.caption)
                .foregroundColor(ColorTheme.secondaryText)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(ColorTheme.secondaryBackground)
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

struct ActionCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 15) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.2))
                    .frame(width: 50, height: 50)
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.title3)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(ColorTheme.text)
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundColor(ColorTheme.secondaryText)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(ColorTheme.secondaryText)
                .font(.footnote)
        }
        .padding()
        .background(ColorTheme.secondaryBackground)
        .cornerRadius(15)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}
