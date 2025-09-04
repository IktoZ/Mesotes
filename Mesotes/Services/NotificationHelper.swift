import Foundation
import UserNotifications

enum NotificationHelper {
    static func requestAuthorization() async {
        let center = UNUserNotificationCenter.current()
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            if !granted { print("Notifications not granted.") }
        } catch {
            print("Notification authorization error: \(error)")
        }
    }

    static func schedule(title: String, body: String, at date: Date, identifier: String) async {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body

        let comps = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)

        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        do {
            try await UNUserNotificationCenter.current().add(request)
        } catch {
            print("Failed to schedule notification: \(error)")
        }
    }
}
