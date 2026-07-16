import SwiftUI
import Combine

// MARK: - Expense & Records ViewModel
final class ExpenseViewModel: ObservableObject {
    @Published var expenses: [Expense] = []
    @Published var records: [BirdRecord] = []
    @Published var notes: [FMNote] = []

    private let expensesKey = "fm_expenses"
    private let recordsKey = "fm_records"
    private let notesKey = "fm_notes"

    init() {
        loadExpenses()
        loadRecords()
        loadNotes()
        if expenses.isEmpty { expenses = Expense.sampleData }
        if notes.isEmpty { notes = FMNote.sampleData }
    }

    // MARK: - Expenses
    var totalExpenses: Double { expenses.reduce(0) { $0 + $1.amount } }

    func expensesByCategory() -> [(ExpenseCategory, Double)] {
        ExpenseCategory.allCases.compactMap { cat in
            let total = expenses.filter { $0.category == cat }.reduce(0) { $0 + $1.amount }
            return total > 0 ? (cat, total) : nil
        }
    }

    func weeklyExpenseTotals() -> [(String, Double)] {
        let cal = Calendar.current
        let now = Date()
        return (0..<7).reversed().map { daysBack -> (String, Double) in
            let date = cal.date(byAdding: .day, value: -daysBack, to: now)!
            let total = expenses
                .filter { cal.isDate($0.date, inSameDayAs: date) }
                .reduce(0) { $0 + $1.amount }
            let fmt = DateFormatter()
            fmt.dateFormat = "EEE"
            return (fmt.string(from: date), total)
        }
    }

    func addExpense(_ expense: Expense) {
        expenses.insert(expense, at: 0)
        saveExpenses()
        AppHistoryStore.shared.add(action: .created, entityName: expense.title, entityType: "Expense",
                                   details: "$\(String(format: "%.2f", expense.amount))")
    }

    func deleteExpense(_ expense: Expense) {
        expenses.removeAll { $0.id == expense.id }
        saveExpenses()
    }

    // MARK: - Records
    func addRecord(_ record: BirdRecord) {
        records.insert(record, at: 0)
        saveRecords()
        AppHistoryStore.shared.add(action: .created, entityName: record.birdGroupName, entityType: "Record",
                                   details: "\(record.category.rawValue): \(record.value)")
    }

    func deleteRecord(_ record: BirdRecord) {
        records.removeAll { $0.id == record.id }
        saveRecords()
    }

    func recordsForGroup(_ groupName: String) -> [BirdRecord] {
        records.filter { $0.birdGroupName == groupName }
    }

    // MARK: - Notes
    func addNote(_ note: FMNote) {
        notes.insert(note, at: 0)
        saveNotes()
        AppHistoryStore.shared.add(action: .created, entityName: note.title, entityType: "Note", details: "")
    }

    func updateNote(_ note: FMNote) {
        if let idx = notes.firstIndex(where: { $0.id == note.id }) {
            var updated = note
            updated.updatedAt = Date()
            notes[idx] = updated
            saveNotes()
        }
    }

    func deleteNote(_ note: FMNote) {
        notes.removeAll { $0.id == note.id }
        saveNotes()
    }

    // MARK: - Persistence
    private func saveExpenses() {
        if let data = try? JSONEncoder().encode(expenses) {
            UserDefaults.standard.set(data, forKey: expensesKey)
        }
    }

    private func loadExpenses() {
        if let data = UserDefaults.standard.data(forKey: expensesKey),
           let items = try? JSONDecoder().decode([Expense].self, from: data) {
            expenses = items
        }
    }

    private func saveRecords() {
        if let data = try? JSONEncoder().encode(records) {
            UserDefaults.standard.set(data, forKey: recordsKey)
        }
    }

    private func loadRecords() {
        if let data = UserDefaults.standard.data(forKey: recordsKey),
           let items = try? JSONDecoder().decode([BirdRecord].self, from: data) {
            records = items
        }
    }

    private func saveNotes() {
        if let data = try? JSONEncoder().encode(notes) {
            UserDefaults.standard.set(data, forKey: notesKey)
        }
    }

    private func loadNotes() {
        if let data = UserDefaults.standard.data(forKey: notesKey),
           let items = try? JSONDecoder().decode([FMNote].self, from: data) {
            notes = items
        }
    }
}
