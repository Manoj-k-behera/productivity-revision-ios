import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @State private var isSyncing = false
    @State private var syncMessage = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Account")) {
                    Button(action: {
                        Task {
                            await syncData()
                        }
                    }) {
                        HStack {
                            if isSyncing {
                                ProgressView().padding(.trailing, 5)
                            }
                            Text(isSyncing ? "Syncing..." : "Sync Local Data to Firebase")
                        }
                    }
                    .disabled(isSyncing)
                    
                    if !syncMessage.isEmpty {
                        Text(syncMessage)
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                }
                
                Section(header: Text("Preferences & Testing")) {
                    Button("Request Notification Permissions") {
                        NotificationService.shared.requestAuthorization()
                    }
                    
                    Button("Test Notification (5 Seconds)") {
                        let content = UNMutableNotificationContent()
                        content.title = "Test Revision Due!"
                        content.body = "Spaced repetition reminder for: Macroeconomics"
                        content.sound = .default
                        
                        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 5, repeats: false)
                        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: trigger)
                        
                        UNUserNotificationCenter.current().add(request)
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
    
    private func syncData() async {
        isSyncing = true
        syncMessage = ""
        do {
            try await FirebaseService.shared.syncLocalDataToRemote()
            DispatchQueue.main.async {
                syncMessage = "Successfully synced to cloud."
                isSyncing = false
            }
        } catch {
            DispatchQueue.main.async {
                syncMessage = "Failed: \(error.localizedDescription)"
                isSyncing = false
            }
        }
    }
}
