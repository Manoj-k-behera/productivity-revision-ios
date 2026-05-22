import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "chart.bar.doc.horizontal")
                }
            
            RevisionPlannerView()
                .tabItem {
                    Label("Planner", systemImage: "calendar.badge.clock")
                }
            
            AnswerPracticeListView()
                .tabItem {
                    Label("Writing", systemImage: "pencil.and.outline")
                }
                
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape")
                }
        }
        .tint(ColorTheme.accent)
    }
}
