import SwiftUI
import FirebaseAuth

@MainActor
public class AppState: ObservableObject {
    @Published public var isLoggedIn: Bool = false
    @Published public var showSplash: Bool = true
    
    public init() {
        checkAuthStatus()
    }
    
    public func checkAuthStatus() {
        if Auth.auth().currentUser != nil {
            isLoggedIn = true
            Task {
                do {
                    try await FirebaseService.shared.fetchRemoteData()
                } catch {
                    print("Failed to auto down-sync on launch: \\(error)")
                }
            }
        } else {
            isLoggedIn = false
        }
    }
}
