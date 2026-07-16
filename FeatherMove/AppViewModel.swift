import SwiftUI
import Combine
import UserNotifications

// MARK: - App ViewModel (global state)
final class AppViewModel: ObservableObject {
    @AppStorage("colorScheme") var colorSchemeRaw: String = "system" {
        didSet { objectWillChange.send() }
    }
    @AppStorage("temperatureUnit") var temperatureUnit: String = "Celsius"
    @AppStorage("distanceUnit") var distanceUnit: String = "km"
    @AppStorage("language") var language: String = "English"
    @AppStorage("notificationsEnabled") var notificationsEnabled: Bool = true
    @AppStorage("dailyCareReminder") var dailyCareReminder: Bool = true
    @AppStorage("healthCheckReminder") var healthCheckReminder: Bool = true
    @AppStorage("lowStockReminder") var lowStockReminder: Bool = false
    @AppStorage("reminderTime") var reminderTimeRaw: Double = 8.0 // hour
    @AppStorage("hasCompletedOnboarding") var hasCompletedOnboarding: Bool = false

    var preferredColorScheme: ColorScheme? {
        switch colorSchemeRaw {
        case "light": return .light
        case "dark": return .dark
        default: return nil
        }
    }

    var reminderTime: Date {
        get {
            var comps = Calendar.current.dateComponents([.year, .month, .day], from: Date())
            comps.hour = Int(reminderTimeRaw)
            comps.minute = 0
            return Calendar.current.date(from: comps) ?? Date()
        }
        set {
            let comps = Calendar.current.dateComponents([.hour], from: newValue)
            reminderTimeRaw = Double(comps.hour ?? 8)
        }
    }

    func applyColorScheme(_ scheme: String) {
        colorSchemeRaw = scheme
    }

    func scheduleNotifications() {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()

        guard notificationsEnabled else { return }

        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            guard granted else { return }
            DispatchQueue.main.async {
                self.scheduleDailyCare(center: center)
            }
        }
    }

    private func scheduleDailyCare(center: UNUserNotificationCenter) {
        if dailyCareReminder {
            let content = UNMutableNotificationContent()
            content.title = "FeatherMove"
            content.body = "Daily care tasks are waiting for your flock."
            content.sound = .default

            var comps = DateComponents()
            comps.hour = Int(reminderTimeRaw)
            comps.minute = 0

            let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
            let request = UNNotificationRequest(identifier: "dailyCare", content: content, trigger: trigger)
            center.add(request)
        }

        if healthCheckReminder {
            let content = UNMutableNotificationContent()
            content.title = "Health Check Reminder"
            content.body = "Don't forget to check on your flock's health today."
            content.sound = .default

            var comps = DateComponents()
            comps.hour = Int(reminderTimeRaw) + 2
            comps.minute = 0
            comps.weekday = 2

            let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
            let request = UNNotificationRequest(identifier: "healthCheck", content: content, trigger: trigger)
            center.add(request)
        }

        if lowStockReminder {
            let content = UNMutableNotificationContent()
            content.title = "Stock Alert"
            content.body = "Check your feed and supply inventory."
            content.sound = .default

            var comps = DateComponents()
            comps.hour = 9
            comps.minute = 0
            comps.weekday = 6

            let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
            let request = UNNotificationRequest(identifier: "lowStock", content: content, trigger: trigger)
            center.add(request)
        }
    }

    func exportData(birdGroups: [BirdGroup], plans: [TransportPlan], expenses: [Expense]) -> URL? {
        let lines = buildExportLines(birdGroups: birdGroups, plans: plans, expenses: expenses)
        let content = lines.joined(separator: "\n")
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("FeatherMove_Export_\(Date().shortDisplay).txt")
        try? content.write(to: url, atomically: true, encoding: .utf8)
        return url
    }

    private func buildExportLines(birdGroups: [BirdGroup], plans: [TransportPlan], expenses: [Expense]) -> [String] {
        var lines = ["=== FeatherMove Export ===", "Date: \(Date().dateTimeDisplay)", ""]
        lines.append("--- Bird Groups ---")
        for g in birdGroups {
            lines.append("\(g.name): \(g.count) \(g.birdType.rawValue)s, Age: \(g.age), Coop: \(g.coopName), Status: \(g.status.rawValue)")
        }
        lines.append("")
        lines.append("--- Transport Plans ---")
        for p in plans {
            lines.append("\(p.title): \(p.totalBirds) birds, \(p.containersNeeded) containers, Status: \(p.status.rawValue)")
        }
        lines.append("")
        lines.append("--- Expenses ---")
        var total = 0.0
        for e in expenses {
            lines.append("\(e.title): $\(String(format: "%.2f", e.amount)) [\(e.category.rawValue)]")
            total += e.amount
        }
        lines.append("Total: $\(String(format: "%.2f", total))")
        return lines
    }
}
