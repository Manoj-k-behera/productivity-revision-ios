import SwiftUI
import FirebaseFirestore

struct ProfileView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var networkMonitor = NetworkMonitor.shared
    @State private var userName = "User"
    @State private var userEmail = ""
    @State private var isLoading = true
    @State private var isSyncing = false
    @State private var showOfflineAlert = false
    
    var body: some View {
        Form {
            Section(header: Text("Profile Information")) {
                if isLoading {
                    HStack {
                        Spacer()
                        ProgressView()
                        Spacer()
                    }
                } else {
                    HStack {
                        Text("Name")
                        Spacer()
                        Text(userName)
                            .foregroundColor(.secondary)
                    }
                    HStack {
                        Text("Email")
                        Spacer()
                        Text(userEmail)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            Section(footer: Text(isSyncing ? "Syncing data to cloud..." : "Signing out will clear all local data on this device to protect your privacy.")) {
                Button(action: {
                    handleSignOutTapped()
                }) {
                    HStack {
                        Spacer()
                        if isSyncing {
                            ProgressView()
                        } else {
                            Text("Sign Out")
                                .foregroundColor(.red)
                                .fontWeight(.bold)
                        }
                        Spacer()
                    }
                }
                .disabled(isSyncing)
            }
        }
        .navigationTitle("Profile")
        .task {
            await fetchProfile()
        }
        .alert("No Internet Connection", isPresented: $showOfflineAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("You must be connected to the internet to safely sync your data to the cloud before signing out. Please connect to the internet to prevent 0 data loss.")
        }
    }
    
    private func fetchProfile() async {
        do {
            if let profile = try await FirebaseService.shared.fetchUserProfile() {
                self.userName = profile.name
                self.userEmail = profile.email
            }
        } catch {
            print("Failed to fetch profile: \(error)")
        }
        self.isLoading = false
    }
    
    private func handleSignOutTapped() {
        if !networkMonitor.isConnected {
            showOfflineAlert = true
            return
        }
        
        Task {
            await syncAndSignOut()
        }
    }
    
    private func syncAndSignOut() async {
        isSyncing = true
        do {
            try await FirebaseService.shared.syncLocalDataToRemote()
            
            // Wait for all local queued writes to hit the server before wiping local DB
            try await Firestore.firestore().waitForPendingWrites()
            
            signOut()
        } catch {
            print("Failed to sync before sign out: \(error)")
            showOfflineAlert = true
        }
        isSyncing = false
    }
    
    private func signOut() {
        do {
            try FirebaseService.shared.signOut()
            appState.isLoggedIn = false
        } catch {
            print("Error signing out: \(error)")
        }
    }
}
