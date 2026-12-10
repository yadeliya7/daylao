import Foundation
import UserNotifications

enum NotificationService {
    private static let dailyID = "daylao.daily.reminder"

    static func scheduleDaily(at date: Date, strings s: DaylaoStrings) async -> Bool {
        let center = UNUserNotificationCenter.current()
        let granted = (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
        guard granted else { return false }

        center.removePendingNotificationRequests(withIdentifiers: [dailyID])

        let content = UNMutableNotificationContent()
        content.title = s.t("Günün nasıl geçti? 🌙", "How was your day? 🌙")
        content.body = s.t("Daylao'da bugüne sakin bir iz bırak.", "Leave a quiet memory in Daylao.")
        content.sound = .default

        let comps = Calendar.current.dateComponents([.hour, .minute], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
        let request = UNNotificationRequest(identifier: dailyID, content: content, trigger: trigger)

        try? await center.add(request)
        return true
    }

    static func cancelDaily() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [dailyID])
    }
}
