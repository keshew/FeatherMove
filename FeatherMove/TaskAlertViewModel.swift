import SwiftUI
import Combine

// MARK: - Task & Alert ViewModel
final class TaskAlertViewModel: ObservableObject {
    @Published var tasks: [TaskItem] = []
    @Published var alerts: [AlertItem] = []
    @Published var recommendations: [Recommendation] = []
    @Published var selectedDate: Date = Date()

    private let tasksKey = "fm_tasks"
    private let alertsKey = "fm_alerts"
    private let recsKey = "fm_recommendations"

    init() {
        loadTasks()
        loadAlerts()
        loadRecommendations()
        if tasks.isEmpty { tasks = TaskItem.sampleData }
        if alerts.isEmpty { alerts = AlertItem.sampleData }
        if recommendations.isEmpty { recommendations = Recommendation.sampleData }
    }

    // MARK: - Tasks
    var todayTasks: [TaskItem] {
        let cal = Calendar.current
        return tasks.filter { cal.isDateInToday($0.dueDate) }
    }

    var pendingTasks: [TaskItem] { tasks.filter { !$0.isCompleted } }
    var completedTasks: [TaskItem] { tasks.filter { $0.isCompleted } }

    func tasksForDate(_ date: Date) -> [TaskItem] {
        let cal = Calendar.current
        return tasks.filter { cal.isDate($0.dueDate, inSameDayAs: date) }
    }

    func datesWithTasks() -> Set<DateComponents> {
        let cal = Calendar.current
        return Set(tasks.map { cal.dateComponents([.year, .month, .day], from: $0.dueDate) })
    }

    func addTask(_ task: TaskItem) {
        tasks.insert(task, at: 0)
        saveTasks()
        AppHistoryStore.shared.add(action: .created, entityName: task.title, entityType: "Task", details: task.category.rawValue)
    }

    func toggleTask(_ task: TaskItem) {
        if let idx = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[idx].isCompleted.toggle()
            saveTasks()
            if tasks[idx].isCompleted {
                AppHistoryStore.shared.add(action: .completed, entityName: task.title, entityType: "Task", details: "Marked as done")
            }
        }
    }

    func deleteTask(_ task: TaskItem) {
        tasks.removeAll { $0.id == task.id }
        saveTasks()
    }

    // MARK: - Alerts
    var activeAlerts: [AlertItem] { alerts.filter { $0.isActive } }

    func resolveAlert(_ alert: AlertItem) {
        if let idx = alerts.firstIndex(where: { $0.id == alert.id }) {
            alerts[idx].isResolved = true
            saveAlerts()
            AppHistoryStore.shared.add(action: .completed, entityName: alert.title, entityType: "Alert", details: "Resolved")
        }
    }

    func snoozeAlert(_ alert: AlertItem, hours: Int = 4) {
        if let idx = alerts.firstIndex(where: { $0.id == alert.id }) {
            alerts[idx].isSnoozed = true
            alerts[idx].snoozeUntil = Date().addingTimeInterval(Double(hours) * 3600)
            saveAlerts()
        }
    }

    func addAlert(_ alert: AlertItem) {
        alerts.insert(alert, at: 0)
        saveAlerts()
    }

    // MARK: - Recommendations
    func addRecommendationToTasks(_ rec: Recommendation) {
        if let idx = recommendations.firstIndex(where: { $0.id == rec.id }) {
            recommendations[idx].isAddedToTasks = true
            saveRecommendations()
            let task = TaskItem(
                title: rec.title,
                description: rec.description,
                category: .other,
                dueDate: Date().addingTimeInterval(86400),
                isCompleted: false,
                priority: rec.priority,
                birdGroupName: nil
            )
            addTask(task)
        }
    }

    func saveRecommendation(_ rec: Recommendation) {
        if let idx = recommendations.firstIndex(where: { $0.id == rec.id }) {
            recommendations[idx].isSaved = true
            saveRecommendations()
        }
    }

    // MARK: - Persistence
    private func saveTasks() {
        if let data = try? JSONEncoder().encode(tasks) {
            UserDefaults.standard.set(data, forKey: tasksKey)
        }
    }

    private func loadTasks() {
        if let data = UserDefaults.standard.data(forKey: tasksKey),
           let items = try? JSONDecoder().decode([TaskItem].self, from: data) {
            tasks = items
        }
    }

    private func saveAlerts() {
        if let data = try? JSONEncoder().encode(alerts) {
            UserDefaults.standard.set(data, forKey: alertsKey)
        }
    }

    private func loadAlerts() {
        if let data = UserDefaults.standard.data(forKey: alertsKey),
           let items = try? JSONDecoder().decode([AlertItem].self, from: data) {
            alerts = items
        }
    }

    private func saveRecommendations() {
        if let data = try? JSONEncoder().encode(recommendations) {
            UserDefaults.standard.set(data, forKey: recsKey)
        }
    }

    private func loadRecommendations() {
        if let data = UserDefaults.standard.data(forKey: recsKey),
           let items = try? JSONDecoder().decode([Recommendation].self, from: data) {
            recommendations = items
        }
    }
}
