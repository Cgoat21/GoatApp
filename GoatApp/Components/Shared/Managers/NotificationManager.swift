import Foundation
import UserNotifications

final class NotificationManager {
    static let shared = NotificationManager()
    private init() {}

    private let center = UNUserNotificationCenter.current()
    private let reminderID = "daily_fact_reminder"

    func requestAuthorization() async -> Bool {
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            return granted
        } catch {
            print("❌ Notification auth error:", error)
            return false
        }
    }

    func scheduleDailyReminder(hour: Int, minute: Int) async {
        // remove previous
        cancelDailyReminder()

        var comps = DateComponents()
        comps.hour = hour
        comps.minute = minute

        let content = UNMutableNotificationContent()
        content.title = "Daily Fact"
        content.body = "Open the app for a new fact."
        content.sound = .default

        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
        let req = UNNotificationRequest(identifier: reminderID, content: content, trigger: trigger)

        do {
            try await center.add(req)
            print("✅ Scheduled daily reminder at \(hour):\(String(format: "%02d", minute))")
        } catch {
            print("❌ Failed scheduling reminder:", error)
        }
    }

    func cancelDailyReminder() {
        center.removePendingNotificationRequests(withIdentifiers: [reminderID])
        print("🧹 Cancelled daily reminder")
    }
}
