import SwiftUI
import SwiftData
import FirebaseCore
import FirebaseAuth

class AppDelegate: NSObject, UIApplicationDelegate {
  func application(_ application: UIApplication,
                   didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
    FirebaseApp.configure()
    NotificationService.shared.requestAuthorization()
    return true
  }
}

@main
struct ProductivityApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    @StateObject private var appState = AppState()
    
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Goal.self,
            Subject.self,
            Topic.self,
            RevisionSession.self,
            AnswerPractice.self
        ])
        let url = URL.documentsDirectory.appending(path: "ProductivityApp.store")
        let modelConfiguration = ModelConfiguration(schema: schema, url: url)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()
    
    init() {
        LocalDBService.shared.setup(context: sharedModelContainer.mainContext)
    }

    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            if appState.showSplash {
                SplashView()
                    .environmentObject(appState)
            } else if appState.isLoggedIn {
                MainTabView()
                    .environmentObject(appState)
            } else {
                LoginView()
                    .environmentObject(appState)
            }
        }
        .modelContainer(sharedModelContainer)
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .background || newPhase == .inactive {
                if appState.isLoggedIn {
                    Task {
                        do {
                            try await FirebaseService.shared.syncLocalDataToRemote()
                            print("Background sync triggered successfully.")
                        } catch {
                            print("Background sync failed: \(error)")
                        }
                    }
                }
            }
        }
    }
}
