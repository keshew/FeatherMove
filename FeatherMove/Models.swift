import SwiftUI

// MARK: - Bird Types
enum BirdType: String, Codable, CaseIterable, Identifiable {
    case chicken = "Chicken"
    case turkey = "Turkey"
    case duck = "Duck"
    case goose = "Goose"
    case quail = "Quail"
    case other = "Other"
    var id: String { rawValue }
    var icon: String {
        switch self {
        case .chicken: return "🐔"
        case .turkey: return "🦃"
        case .duck: return "🦆"
        case .goose: return "🪿"
        case .quail: return "🐦"
        case .other: return "🐣"
        }
    }
    var sfSymbol: String { "bird.fill" }
}

// MARK: - Bird Status
enum BirdStatus: String, Codable, CaseIterable, Identifiable {
    case healthy = "Healthy"
    case atRisk = "At Risk"
    case needsAttention = "Needs Attention"
    var id: String { rawValue }
    var color: Color {
        switch self {
        case .healthy: return AppTheme.statusOk
        case .atRisk: return AppTheme.statusRisk
        case .needsAttention: return AppTheme.statusDanger
        }
    }
}

// MARK: - Bird Group
struct BirdGroup: Identifiable, Codable {
    var id: UUID = UUID()
    var name: String
    var birdType: BirdType
    var count: Int
    var age: String
    var coopName: String
    var status: BirdStatus
    var notes: String
    var createdAt: Date = Date()

    static var sampleData: [BirdGroup] = [
        BirdGroup(name: "Flock Alpha", birdType: .chicken, count: 120, age: "8 weeks", coopName: "Coop A", status: .healthy, notes: "Layer hens"),
        BirdGroup(name: "Turkey Batch 1", birdType: .turkey, count: 45, age: "12 weeks", coopName: "Coop B", status: .atRisk, notes: "Monitor temperature"),
        BirdGroup(name: "Duck Group", birdType: .duck, count: 30, age: "6 weeks", coopName: "Pond Area", status: .healthy, notes: ""),
    ]
}

// MARK: - Coop Condition
enum CoopCondition: String, Codable, CaseIterable, Identifiable {
    case good = "Good"
    case needsCleaning = "Needs Cleaning"
    case underMaintenance = "Under Maintenance"
    var id: String { rawValue }
    var color: Color {
        switch self {
        case .good: return AppTheme.statusOk
        case .needsCleaning: return AppTheme.statusRisk
        case .underMaintenance: return AppTheme.statusDanger
        }
    }
}

// MARK: - Coop
struct Coop: Identifiable, Codable {
    var id: UUID = UUID()
    var name: String
    var capacity: Int
    var occupied: Int
    var condition: CoopCondition
    var location: String
    var notes: String
    var createdAt: Date = Date()

    var occupancyPercent: Double {
        capacity > 0 ? Double(occupied) / Double(capacity) : 0
    }

    static var sampleData: [Coop] = [
        Coop(name: "Coop A", capacity: 150, occupied: 120, condition: .good, location: "North Field", notes: "Main layer house"),
        Coop(name: "Coop B", capacity: 80, occupied: 45, condition: .needsCleaning, location: "East Field", notes: "Turkey housing"),
        Coop(name: "Pond Area", capacity: 50, occupied: 30, condition: .good, location: "South Side", notes: "Duck enclosure"),
    ]
}

// MARK: - Container
struct Container: Identifiable, Codable {
    var id: UUID = UUID()
    var name: String
    var capacityPerUnit: Int
    var totalUnits: Int
    var notes: String
    var createdAt: Date = Date()

    var totalCapacity: Int { capacityPerUnit * totalUnits }

    static var sampleData: [Container] = [
        Container(name: "Small Crate", capacityPerUnit: 8, totalUnits: 10, notes: "Ventilated plastic"),
        Container(name: "Medium Crate", capacityPerUnit: 15, totalUnits: 8, notes: "Metal wire"),
        Container(name: "Large Crate", capacityPerUnit: 25, totalUnits: 4, notes: "Commercial grade"),
    ]
}

// MARK: - Temperature Risk
enum TemperatureRisk: String, Codable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"
    var color: Color {
        switch self {
        case .low: return AppTheme.statusOk
        case .medium: return AppTheme.statusRisk
        case .high: return AppTheme.statusDanger
        }
    }
    var icon: String {
        switch self {
        case .low: return "thermometer.low"
        case .medium: return "thermometer.medium"
        case .high: return "thermometer.high"
        }
    }
}

// MARK: - Route Stop
struct RouteStop: Identifiable, Codable {
    var id: UUID = UUID()
    var name: String
    var address: String
    var estimatedTime: String
    var isCompleted: Bool = false
    var notes: String = ""
}

// MARK: - Trip Status
enum TripStatus: String, Codable, CaseIterable, Identifiable {
    case planned = "Planned"
    case inProgress = "In Progress"
    case completed = "Completed"
    case cancelled = "Cancelled"
    var id: String { rawValue }
    var color: Color {
        switch self {
        case .planned: return AppTheme.technicalSoft
        case .inProgress: return AppTheme.action
        case .completed: return AppTheme.statusOk
        case .cancelled: return AppTheme.textInactive
        }
    }
}

// MARK: - Transport Plan
struct TransportPlan: Identifiable, Codable {
    var id: UUID = UUID()
    var title: String
    var birdGroupNames: [String]
    var totalBirds: Int
    var containersNeeded: Int
    var containerCapacity: Int
    var travelTimeHours: Double
    var temperature: Double
    var temperatureRisk: TemperatureRisk
    var route: [RouteStop]
    var scheduledDate: Date
    var status: TripStatus
    var arrivalChecked: Bool = false
    var notes: String
    var createdAt: Date = Date()

    static var sampleData: [TransportPlan] = [
        TransportPlan(
            title: "Spring Delivery #1",
            birdGroupNames: ["Flock Alpha"],
            totalBirds: 120,
            containersNeeded: 8,
            containerCapacity: 15,
            travelTimeHours: 3.5,
            temperature: 22,
            temperatureRisk: .low,
            route: [
                RouteStop(name: "Farm Start", address: "Green Valley Farm", estimatedTime: "08:00"),
                RouteStop(name: "Rest Stop", address: "Highway 12 Station", estimatedTime: "09:45"),
                RouteStop(name: "Delivery Point", address: "City Market Farm", estimatedTime: "11:30"),
            ],
            scheduledDate: Date().addingTimeInterval(86400),
            status: .planned,
            notes: "Morning transport preferred"
        ),
    ]
}

// MARK: - Record Category
enum RecordCategory: String, Codable, CaseIterable, Identifiable {
    case feeding = "Feeding"
    case health = "Health"
    case weight = "Weight"
    case mortality = "Mortality"
    case medication = "Medication"
    case other = "Other"
    var id: String { rawValue }
    var icon: String {
        switch self {
        case .feeding: return "fork.knife"
        case .health: return "heart.fill"
        case .weight: return "scalemass"
        case .mortality: return "exclamationmark.circle"
        case .medication: return "cross.case"
        case .other: return "doc.text"
        }
    }
    var color: Color {
        switch self {
        case .feeding: return AppTheme.action
        case .health: return AppTheme.statusDanger
        case .weight: return AppTheme.technical
        case .mortality: return AppTheme.textInactive
        case .medication: return AppTheme.statusRisk
        case .other: return AppTheme.textSecondary
        }
    }
}

// MARK: - Bird Record
struct BirdRecord: Identifiable, Codable {
    var id: UUID = UUID()
    var birdGroupName: String
    var date: Date
    var value: String
    var category: RecordCategory
    var notes: String
    var createdAt: Date = Date()
}

// MARK: - Task Priority
enum TaskPriority: String, Codable, CaseIterable, Identifiable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"
    var id: String { rawValue }
    var color: Color {
        switch self {
        case .low: return AppTheme.technicalSoft
        case .medium: return AppTheme.statusRisk
        case .high: return AppTheme.statusDanger
        }
    }
}

// MARK: - Task Category
enum TaskCategory: String, Codable, CaseIterable, Identifiable {
    case cleaning = "Clean Coop"
    case water = "Check Water"
    case feeding = "Prepare Feed"
    case health = "Health Check"
    case transport = "Transport Prep"
    case other = "Other"
    var id: String { rawValue }
    var icon: String {
        switch self {
        case .cleaning: return "sparkles"
        case .water: return "drop.fill"
        case .feeding: return "fork.knife"
        case .health: return "stethoscope"
        case .transport: return "truck.box"
        case .other: return "checkmark.circle"
        }
    }
}

// MARK: - Task Item
struct TaskItem: Identifiable, Codable {
    var id: UUID = UUID()
    var title: String
    var description: String
    var category: TaskCategory
    var dueDate: Date
    var isCompleted: Bool
    var priority: TaskPriority
    var birdGroupName: String?
    var createdAt: Date = Date()

    static var sampleData: [TaskItem] = [
        TaskItem(title: "Clean Coop A", description: "Full cleaning of Coop A", category: .cleaning, dueDate: Date(), isCompleted: false, priority: .high, birdGroupName: "Flock Alpha"),
        TaskItem(title: "Check Water Supply", description: "Verify all waterers are full", category: .water, dueDate: Date(), isCompleted: true, priority: .medium, birdGroupName: nil),
        TaskItem(title: "Prepare Feed Mix", description: "Mix grower feed for Batch 1", category: .feeding, dueDate: Date().addingTimeInterval(3600), isCompleted: false, priority: .medium, birdGroupName: "Turkey Batch 1"),
        TaskItem(title: "Health Check", description: "Weekly health inspection", category: .health, dueDate: Date().addingTimeInterval(7200), isCompleted: false, priority: .high, birdGroupName: "Flock Alpha"),
    ]
}

// MARK: - Alert Type
enum AlertType: String, Codable, CaseIterable {
    case risk = "Risk"
    case missed = "Missed"
    case checkRequired = "Check Required"

    var icon: String {
        switch self {
        case .risk: return "exclamationmark.triangle.fill"
        case .missed: return "xmark.circle.fill"
        case .checkRequired: return "magnifyingglass.circle.fill"
        }
    }
    var color: Color {
        switch self {
        case .risk: return AppTheme.statusRisk
        case .missed: return AppTheme.statusDanger
        case .checkRequired: return AppTheme.technical
        }
    }
}

// MARK: - Alert Item
struct AlertItem: Identifiable, Codable {
    var id: UUID = UUID()
    var title: String
    var message: String
    var type: AlertType
    var isResolved: Bool = false
    var isSnoozed: Bool = false
    var snoozeUntil: Date? = nil
    var createdAt: Date = Date()

    var isActive: Bool {
        if isResolved { return false }
        if isSnoozed, let until = snoozeUntil, until > Date() { return false }
        return true
    }

    static var sampleData: [AlertItem] = [
        AlertItem(title: "Temperature Risk", message: "Coop B temperature exceeds 28°C. Check ventilation.", type: .risk),
        AlertItem(title: "Missed Health Check", message: "Turkey Batch 1 health check overdue by 2 days.", type: .missed),
        AlertItem(title: "Cleaning Required", message: "Coop A scheduled cleaning is due today.", type: .checkRequired),
    ]
}

// MARK: - Expense Category
enum ExpenseCategory: String, Codable, CaseIterable, Identifiable {
    case feed = "Feed"
    case medicine = "Medicine"
    case transport = "Transport"
    case equipment = "Equipment"
    case other = "Other"
    var id: String { rawValue }
    var color: Color {
        switch self {
        case .feed: return AppTheme.action
        case .medicine: return AppTheme.statusDanger
        case .transport: return AppTheme.technical
        case .equipment: return AppTheme.primary
        case .other: return AppTheme.textInactive
        }
    }
    var icon: String {
        switch self {
        case .feed: return "bag.fill"
        case .medicine: return "cross.case.fill"
        case .transport: return "truck.box.fill"
        case .equipment: return "wrench.and.screwdriver.fill"
        case .other: return "dollarsign.circle.fill"
        }
    }
}

// MARK: - Expense
struct Expense: Identifiable, Codable {
    var id: UUID = UUID()
    var title: String
    var amount: Double
    var category: ExpenseCategory
    var date: Date
    var notes: String
    var createdAt: Date = Date()

    static var sampleData: [Expense] = [
        Expense(title: "Layer Feed — 50kg", amount: 85.00, category: .feed, date: Date().addingTimeInterval(-86400*2), notes: ""),
        Expense(title: "Vitamin Supplement", amount: 32.50, category: .medicine, date: Date().addingTimeInterval(-86400), notes: "Batch purchase"),
        Expense(title: "Transport — April Run", amount: 120.00, category: .transport, date: Date().addingTimeInterval(-86400*5), notes: "Fuel + driver"),
        Expense(title: "Waterer Repair", amount: 45.00, category: .equipment, date: Date().addingTimeInterval(-86400*7), notes: "Coop A"),
    ]
}

// MARK: - Note
struct FMNote: Identifiable, Codable {
    var id: UUID = UUID()
    var title: String
    var content: String
    var birdGroupName: String?
    var createdAt: Date = Date()
    var updatedAt: Date = Date()

    static var sampleData: [FMNote] = [
        FMNote(title: "Pre-transport checklist", content: "Check water, secure latches, verify container count, record temperatures.", birdGroupName: "Flock Alpha"),
        FMNote(title: "Vet notes — June", content: "All birds cleared for transport. Recommend early morning departures.", birdGroupName: nil),
    ]
}

// MARK: - History Action
enum HistoryAction: String, Codable, CaseIterable {
    case created = "Created"
    case updated = "Updated"
    case completed = "Completed"
    case deleted = "Deleted"
    var icon: String {
        switch self {
        case .created: return "plus.circle.fill"
        case .updated: return "pencil.circle.fill"
        case .completed: return "checkmark.circle.fill"
        case .deleted: return "trash.circle.fill"
        }
    }
    var color: Color {
        switch self {
        case .created: return AppTheme.primary
        case .updated: return AppTheme.technical
        case .completed: return AppTheme.statusOk
        case .deleted: return AppTheme.statusDanger
        }
    }
}

// MARK: - History Entry
struct HistoryEntry: Identifiable, Codable {
    var id: UUID = UUID()
    var action: HistoryAction
    var entityName: String
    var entityType: String
    var timestamp: Date = Date()
    var details: String

    static var sampleData: [HistoryEntry] = [
        HistoryEntry(action: .created, entityName: "Flock Alpha", entityType: "Bird Group", details: "Added 120 chickens"),
        HistoryEntry(action: .completed, entityName: "Clean Coop A", entityType: "Task", timestamp: Date().addingTimeInterval(-3600), details: "Completed on schedule"),
        HistoryEntry(action: .created, entityName: "Spring Delivery #1", entityType: "Transport Plan", timestamp: Date().addingTimeInterval(-7200), details: "120 birds, 8 containers"),
        HistoryEntry(action: .updated, entityName: "Turkey Batch 1", entityType: "Bird Group", timestamp: Date().addingTimeInterval(-86400), details: "Status changed to At Risk"),
    ]
}

// MARK: - Recommendation
struct Recommendation: Identifiable, Codable {
    var id: UUID = UUID()
    var title: String
    var description: String
    var category: String
    var priority: TaskPriority
    var isAddedToTasks: Bool = false
    var isSaved: Bool = false

    static var sampleData: [Recommendation] = [
        Recommendation(title: "Increase Ventilation", description: "Coop B temperature is consistently high. Add extra ventilation to reduce heat stress.", category: "Environment", priority: .high),
        Recommendation(title: "Schedule Vet Check", description: "Turkey Batch 1 has not had a health check in 2 weeks. Book a vet visit.", category: "Health", priority: .medium),
        Recommendation(title: "Replenish Feed Stock", description: "Current feed supply will last approximately 5 days. Order more to avoid shortage.", category: "Supplies", priority: .medium),
        Recommendation(title: "Optimize Transport Route", description: "Rerouting via Highway 12 saves 45 minutes and reduces bird stress time.", category: "Transport", priority: .low),
    ]
}

// MARK: - Date Formatter Helpers
extension Date {
    var shortDisplay: String {
        let fmt = DateFormatter()
        fmt.dateStyle = .medium
        fmt.timeStyle = .none
        return fmt.string(from: self)
    }

    var timeDisplay: String {
        let fmt = DateFormatter()
        fmt.dateStyle = .none
        fmt.timeStyle = .short
        return fmt.string(from: self)
    }

    var dateTimeDisplay: String {
        let fmt = DateFormatter()
        fmt.dateStyle = .medium
        fmt.timeStyle = .short
        return fmt.string(from: self)
    }
}
