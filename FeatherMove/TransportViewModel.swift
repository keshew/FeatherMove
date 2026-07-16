import SwiftUI
import Combine

// MARK: - Transport ViewModel
final class TransportViewModel: ObservableObject {
    @Published var plans: [TransportPlan] = []
    @Published var containers: [Container] = []

    // Load calculator state
    @Published var calcBirdCount: String = ""
    @Published var calcContainerCapacity: String = "15"
    @Published var calcTravelHours: String = "3"
    @Published var calcTemperature: String = "22"
    @Published var calcResult: LoadCalcResult? = nil

    private let plansKey = "fm_transportPlans"
    private let containersKey = "fm_containers"

    init() {
        loadPlans()
        loadContainers()
        if plans.isEmpty { plans = TransportPlan.sampleData }
        if containers.isEmpty { containers = Container.sampleData }
    }

    // MARK: - Plans
    var activePlans: [TransportPlan] { plans.filter { $0.status == .inProgress } }
    var upcomingPlans: [TransportPlan] { plans.filter { $0.status == .planned } }
    var completedPlans: [TransportPlan] { plans.filter { $0.status == .completed } }

    func addPlan(_ plan: TransportPlan) {
        plans.insert(plan, at: 0)
        savePlans()
        AppHistoryStore.shared.add(action: .created, entityName: plan.title, entityType: "Transport Plan",
                                   details: "\(plan.totalBirds) birds, \(plan.containersNeeded) containers")
    }

    func updatePlan(_ plan: TransportPlan) {
        if let idx = plans.firstIndex(where: { $0.id == plan.id }) {
            plans[idx] = plan
            savePlans()
        }
    }

    func deletePlan(_ plan: TransportPlan) {
        plans.removeAll { $0.id == plan.id }
        savePlans()
    }

    func startTrip(_ plan: TransportPlan) {
        var updated = plan
        updated.status = .inProgress
        updatePlan(updated)
        AppHistoryStore.shared.add(action: .updated, entityName: plan.title, entityType: "Transport Plan", details: "Trip started")
    }

    func completeTrip(_ plan: TransportPlan, arrivalChecked: Bool) {
        var updated = plan
        updated.status = .completed
        updated.arrivalChecked = arrivalChecked
        updatePlan(updated)
        AppHistoryStore.shared.add(action: .completed, entityName: plan.title, entityType: "Transport Plan",
                                   details: "Arrival check: \(arrivalChecked ? "completed" : "skipped")")
    }

    func completeStop(planId: UUID, stopId: UUID) {
        if let planIdx = plans.firstIndex(where: { $0.id == planId }),
           let stopIdx = plans[planIdx].route.firstIndex(where: { $0.id == stopId }) {
            plans[planIdx].route[stopIdx].isCompleted = true
            savePlans()
        }
    }

    // MARK: - Load Calculator
    func calculateLoad() {
        guard let birds = Int(calcBirdCount), birds > 0,
              let capacity = Int(calcContainerCapacity), capacity > 0,
              let hours = Double(calcTravelHours),
              let temp = Double(calcTemperature) else {
            calcResult = nil
            return
        }

        let containersNeeded = Int(ceil(Double(birds) / Double(capacity)))
        let tempRisk = temperatureRisk(temp: temp, hours: hours)
        let recommendations = buildRecommendations(temp: temp, hours: hours, birdCount: birds)

        calcResult = LoadCalcResult(
            birdCount: birds,
            containerCapacity: capacity,
            containersNeeded: containersNeeded,
            travelHours: hours,
            temperature: temp,
            temperatureRisk: tempRisk,
            recommendations: recommendations
        )
    }

    private func temperatureRisk(temp: Double, hours: Double) -> TemperatureRisk {
        if temp > 30 || (temp > 26 && hours > 4) { return .high }
        if temp > 25 || hours > 6 { return .medium }
        return .low
    }

    private func buildRecommendations(temp: Double, hours: Double, birdCount: Int) -> [String] {
        var recs: [String] = []
        if temp > 26 { recs.append("Travel in early morning or evening to avoid peak heat.") }
        if temp > 30 { recs.append("High temperature risk — ensure maximum ventilation in containers.") }
        if hours > 4 { recs.append("Long journey: plan a rest stop every 3-4 hours.") }
        if hours > 4 { recs.append("Provide water access at each rest stop.") }
        if birdCount > 500 { recs.append("Large flock: assign a dedicated attendant during transport.") }
        recs.append("Inspect all containers before loading.")
        recs.append("Record temperature readings every 60 minutes.")
        return recs
    }

    // MARK: - Containers
    func addContainer(_ container: Container) {
        containers.append(container)
        saveContainers()
    }

    func updateContainer(_ container: Container) {
        if let idx = containers.firstIndex(where: { $0.id == container.id }) {
            containers[idx] = container
            saveContainers()
        }
    }

    func deleteContainer(_ container: Container) {
        containers.removeAll { $0.id == container.id }
        saveContainers()
    }

    // MARK: - Persistence
    private func savePlans() {
        if let data = try? JSONEncoder().encode(plans) {
            UserDefaults.standard.set(data, forKey: plansKey)
        }
    }

    private func loadPlans() {
        if let data = UserDefaults.standard.data(forKey: plansKey),
           let items = try? JSONDecoder().decode([TransportPlan].self, from: data) {
            plans = items
        }
    }

    private func saveContainers() {
        if let data = try? JSONEncoder().encode(containers) {
            UserDefaults.standard.set(data, forKey: containersKey)
        }
    }

    private func loadContainers() {
        if let data = UserDefaults.standard.data(forKey: containersKey),
           let items = try? JSONDecoder().decode([Container].self, from: data) {
            containers = items
        }
    }
}

// MARK: - Load Calc Result
struct LoadCalcResult {
    let birdCount: Int
    let containerCapacity: Int
    let containersNeeded: Int
    let travelHours: Double
    let temperature: Double
    let temperatureRisk: TemperatureRisk
    let recommendations: [String]
}
