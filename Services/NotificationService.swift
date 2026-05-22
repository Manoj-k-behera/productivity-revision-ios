import Foundation
import UserNotifications

public class NotificationService: NSObject, UNUserNotificationCenterDelegate {
    public static let shared = NotificationService()
    
    private override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
    }
    
    public func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if granted {
                print("Notification permission granted.")
            } else if let error = error {
                print("Notification permission error: \(error.localizedDescription)")
            }
        }
    }
    
    public func scheduleRevisionReminder(for topicTitle: String, date: Date, identifier: String) {
        let content = UNMutableNotificationContent()
        content.title = "Revision Due"
        content.body = "It's time to review: \(topicTitle)"
        content.sound = .default
        
        // Setup trigger for the specific date
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling notification: \(error.localizedDescription)")
            }
        }
    }
    
    public func cancelReminder(identifier: String) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
    }
    
    public func scheduleDailyDigest() {
        // Cancel any existing digest reminder
        cancelReminder(identifier: "daily_digest")
        
        let content = UNMutableNotificationContent()
        content.title = "Evening Catch-up!"
        content.body = "Don't break your streak! Check your Pending Revisions before the day ends."
        content.sound = .default
        
        // Trigger at 8:00 PM every day
        var components = DateComponents()
        components.hour = 20
        components.minute = 0
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(identifier: "daily_digest", content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling daily digest: \(error.localizedDescription)")
            } else {
                print("Successfully scheduled daily 8 PM digest.")
            }
        }
    }
    
    // Allow notifications to show even when the app is in the foreground
    public func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .sound])
    }
}
