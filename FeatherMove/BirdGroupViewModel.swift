import SwiftUI
import Combine

// MARK: - Bird Group ViewModel
final class BirdGroupViewModel: ObservableObject {
    @Published var birdGroups: [BirdGroup] = []
    @Published var coops: [Coop] = []
    @Published var filterStatus: BirdStatus? = nil
    @Published var searchText: String = ""

    private let groupsKey = "fm_birdGroups"
    private let coopsKey = "fm_coops"

    init() {
        loadGroups()
        loadCoops()
        if birdGroups.isEmpty { birdGroups = BirdGroup.sampleData }
        if coops.isEmpty { coops = Coop.sampleData }
    }

    var filteredGroups: [BirdGroup] {
        var result = birdGroups
        if let status = filterStatus {
            result = result.filter { $0.status == status }
        }
        if !searchText.isEmpty {
            result = result.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.birdType.rawValue.localizedCaseInsensitiveContains(searchText)
            }
        }
        return result
    }

    var totalBirds: Int { birdGroups.reduce(0) { $0 + $1.count } }
    var healthyCount: Int { birdGroups.filter { $0.status == .healthy }.count }
    var atRiskCount: Int { birdGroups.filter { $0.status != .healthy }.count }

    func addGroup(_ group: BirdGroup) {
        birdGroups.append(group)
        saveGroups()
        AppHistoryStore.shared.add(action: .created, entityName: group.name, entityType: "Bird Group", details: "Added \(group.count) \(group.birdType.rawValue)s")
    }

    func updateGroup(_ group: BirdGroup) {
        if let idx = birdGroups.firstIndex(where: { $0.id == group.id }) {
            birdGroups[idx] = group
            saveGroups()
            AppHistoryStore.shared.add(action: .updated, entityName: group.name, entityType: "Bird Group", details: "Updated details")
        }
    }

    func deleteGroup(at offsets: IndexSet) {
        let names = offsets.map { filteredGroups[$0].name }
        birdGroups.removeAll { group in
            filteredGroups.indices.contains(where: { filteredGroups[$0].id == group.id }) &&
            names.contains(group.name)
        }
        // Simpler delete:
        for name in names {
            birdGroups.removeAll { $0.name == name }
        }
        saveGroups()
    }

    func deleteGroup(_ group: BirdGroup) {
        birdGroups.removeAll { $0.id == group.id }
        saveGroups()
        AppHistoryStore.shared.add(action: .deleted, entityName: group.name, entityType: "Bird Group", details: "Removed from system")
    }

    // MARK: - Coops
    func addCoop(_ coop: Coop) {
        coops.append(coop)
        saveCoops()
        AppHistoryStore.shared.add(action: .created, entityName: coop.name, entityType: "Coop", details: "Capacity: \(coop.capacity)")
    }

    func updateCoop(_ coop: Coop) {
        if let idx = coops.firstIndex(where: { $0.id == coop.id }) {
            coops[idx] = coop
            saveCoops()
        }
    }

    func deleteCoop(_ coop: Coop) {
        coops.removeAll { $0.id == coop.id }
        saveCoops()
    }

    // MARK: - Persistence
    private func saveGroups() {
        if let data = try? JSONEncoder().encode(birdGroups) {
            UserDefaults.standard.set(data, forKey: groupsKey)
        }
    }

    private func loadGroups() {
        if let data = UserDefaults.standard.data(forKey: groupsKey),
           let groups = try? JSONDecoder().decode([BirdGroup].self, from: data) {
            birdGroups = groups
        }
    }

    private func saveCoops() {
        if let data = try? JSONEncoder().encode(coops) {
            UserDefaults.standard.set(data, forKey: coopsKey)
        }
    }

    private func loadCoops() {
        if let data = UserDefaults.standard.data(forKey: coopsKey),
           let items = try? JSONDecoder().decode([Coop].self, from: data) {
            coops = items
        }
    }
}

// MARK: - App History Store (shared singleton for cross-VM history)
final class AppHistoryStore: ObservableObject {
    static let shared = AppHistoryStore()
    @Published var entries: [HistoryEntry] = []
    private let key = "fm_history"

    init() {
        load()
        if entries.isEmpty { entries = HistoryEntry.sampleData }
    }

    func add(action: HistoryAction, entityName: String, entityType: String, details: String) {
        let entry = HistoryEntry(action: action, entityName: entityName, entityType: entityType, details: details)
        entries.insert(entry, at: 0)
        if entries.count > 200 { entries = Array(entries.prefix(200)) }
        save()
    }

    private func save() {
        if let data = try? JSONEncoder().encode(entries) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    private func load() {
        if let data = UserDefaults.standard.data(forKey: key),
           let items = try? JSONDecoder().decode([HistoryEntry].self, from: data) {
            entries = items
        }
    }
}
