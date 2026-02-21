import Foundation
import UserNotifications

final class NotificationService {
    static let shared = NotificationService()

    private init() {}

    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
    }

    func scheduleTimerComplete(in seconds: TimeInterval, phase: TimerPhase) {
        let content = UNMutableNotificationContent()

        switch phase {
        case .focus:
            content.title = "Focus Complete!"
            content.body = encouragingMessage()
            content.sound = .default
        case .shortBreak:
            content.title = "Break's Over"
            content.body = "Ready to get back in the zone?"
            content.sound = .default
        case .longBreak:
            content.title = "Long Break Done"
            content.body = "Feeling refreshed? Let's keep the momentum going!"
            content.sound = .default
        case .idle:
            return
        }

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(seconds, 1), repeats: false)
        let request = UNNotificationRequest(identifier: "timer_\(phase.rawValue)", content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request)
    }

    func scheduleHyperfocusAlert(afterMinutes minutes: Int) {
        let content = UNMutableNotificationContent()
        content.title = "Hyperfocus Check-in"
        content.body = "You've been focused for \(minutes) minutes. Remember to stretch and hydrate!"
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: TimeInterval(minutes * 60), repeats: false
        )
        let request = UNNotificationRequest(identifier: "hyperfocus_alert", content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request)
    }

    func scheduleDailyReminder(hour: Int, minute: Int) {
        let content = UNMutableNotificationContent()
        content.title = "Time to Focus"
        content.body = dailyReminderMessage()
        content.sound = .default

        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "daily_reminder", content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request)
    }

    func cancelAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }

    func cancelTimerNotifications() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(
            withIdentifiers: ["timer_focus", "timer_shortBreak", "timer_longBreak", "hyperfocus_alert"]
        )
    }

    // MARK: - Message Generators

    private func encouragingMessage() -> String {
        let messages = [
            "Amazing focus session! You crushed it!",
            "Great work! Time for a well-deserved break.",
            "Session complete! Your brain will thank you for the break.",
            "Nailed it! Take a breather, you've earned it.",
            "Focus session done! Stretch those legs.",
            "Awesome work! Quick break and then back at it?",
            "You stayed focused and that's what counts!",
            "Session done! Remember: progress, not perfection.",
        ]
        return messages.randomElement() ?? messages[0]
    }

    private func dailyReminderMessage() -> String {
        let messages = [
            "A small focus session can make a big difference today.",
            "Your future self will thank you for starting now.",
            "Just 10 minutes of focus. You've got this!",
            "Ready to tackle something? Let's start small.",
            "One session at a time. Let's go!",
        ]
        return messages.randomElement() ?? messages[0]
    }
}
