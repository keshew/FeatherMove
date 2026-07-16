import SwiftUI

// MARK: - Expenses View
struct ExpensesView: View {
    @EnvironmentObject var expenseVM: ExpenseViewModel
    @State private var showAddExpense = false
    @State private var filterCategory: ExpenseCategory? = nil

    var filteredExpenses: [Expense] {
        if let cat = filterCategory {
            return expenseVM.expenses.filter { $0.category == cat }
        }
        return expenseVM.expenses
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                // Total card
                ZStack {
                    LinearGradient(
                        colors: [AppTheme.action, AppTheme.actionSoft],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    )
                    .cornerRadius(16)

                    VStack(spacing: 6) {
                        Text("Total Expenses")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.white.opacity(0.8))
                        Text("$\(String(format: "%.2f", expenseVM.totalExpenses))")
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    }
                    .padding(20)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)

                // Category filter
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterChip(title: "All", isActive: filterCategory == nil) {
                            filterCategory = nil
                        }
                        ForEach(ExpenseCategory.allCases) { cat in
                            FilterChip(title: cat.rawValue, color: cat.color, isActive: filterCategory == cat) {
                                filterCategory = filterCategory == cat ? nil : cat
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }

                if filteredExpenses.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "dollarsign.circle")
                            .font(.system(size: 40)).foregroundColor(AppTheme.dividerStrong)
                        Text("No expenses yet")
                            .font(.system(size: 16, weight: .medium)).foregroundColor(AppTheme.textInactive)
                    }
                    .padding(40)
                } else {
                    ForEach(filteredExpenses) { expense in
                        ExpenseRow(expense: expense, onDelete: {
                            expenseVM.deleteExpense(expense)
                        })
                        .padding(.horizontal, 20)
                    }
                }

                Spacer().frame(height: 100)
            }
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("Expenses")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showAddExpense = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 20)).foregroundColor(AppTheme.primary)
                }
            }
        }
        .sheet(isPresented: $showAddExpense) {
            AddExpenseView { expense in
                expenseVM.addExpense(expense)
            }
        }
    }
}

// MARK: - Expense Row
struct ExpenseRow: View {
    let expense: Expense
    let onDelete: () -> Void
    @State private var showDeleteAlert = false

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(expense.category.color.opacity(0.12))
                    .frame(width: 44, height: 44)
                Image(systemName: expense.category.icon)
                    .font(.system(size: 18))
                    .foregroundColor(expense.category.color)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(expense.title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(AppTheme.textPrimary)
                HStack(spacing: 8) {
                    Text(expense.category.rawValue)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(expense.category.color)
                    Text(expense.date.shortDisplay)
                        .font(.system(size: 11))
                        .foregroundColor(AppTheme.textInactive)
                }
            }

            Spacer()

            Text("$\(String(format: "%.2f", expense.amount))")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(AppTheme.textPrimary)

            Button {
                showDeleteAlert = true
            } label: {
                Image(systemName: "trash").font(.system(size: 13)).foregroundColor(AppTheme.textInactive)
            }
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 14).fill(AppTheme.card).shadow(color: AppTheme.shadow, radius: 4))
        .alert("Delete Expense", isPresented: $showDeleteAlert) {
            Button("Delete", role: .destructive) { onDelete() }
            Button("Cancel", role: .cancel) {}
        }
    }
}

// MARK: - Add Expense View
struct AddExpenseView: View {
    @Environment(\.dismiss) var dismiss
    let onSave: (Expense) -> Void

    @State private var title = ""
    @State private var amount = ""
    @State private var category: ExpenseCategory = .feed
    @State private var date = Date()
    @State private var notes = ""
    @State private var showFeedback = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 14) {
                    FMTextField(title: "Expense Title *", text: $title, icon: "tag")
                    FMTextField(title: "Amount ($) *", text: $amount, icon: "dollarsign.circle", keyboardType: .decimalPad)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Category").font(.system(size: 13, weight: .semibold)).foregroundColor(AppTheme.textSecondary)
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                            ForEach(ExpenseCategory.allCases) { cat in
                                ExpenseCategoryCell(cat: cat, isSelected: category == cat) {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { category = cat }
                                }
                            }
                        }
                    }

                    DatePicker("Date", selection: $date, displayedComponents: [.date])
                        .tint(AppTheme.primary)

                    FMTextField(title: "Notes (optional)", text: $notes, icon: "note.text")

                    Button("Add Expense") {
                        let exp = Expense(title: title, amount: Double(amount) ?? 0, category: category, date: date, notes: notes)
                        onSave(exp)
                        showFeedback = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { dismiss() }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(title.isEmpty || amount.isEmpty)

                    Spacer().frame(height: 40)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle("Add Expense")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }.foregroundColor(AppTheme.textInactive)
                }
            }
            .overlay(SaveFeedbackOverlay(isVisible: $showFeedback))
        }
    }
}

// MARK: - Expense Category Cell (extracted to fix type-check timeout)
struct ExpenseCategoryCell: View {
    let cat: ExpenseCategory
    let isSelected: Bool
    let onTap: () -> Void
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 8) {
                Image(systemName: cat.icon).font(.system(size: 16))
                    .foregroundColor(isSelected ? cat.color : AppTheme.textInactive)
                Text(cat.rawValue).font(.system(size: 12, weight: isSelected ? .bold : .regular))
                    .foregroundColor(isSelected ? cat.color : AppTheme.textInactive)
                Spacer()
            }
            .padding(10)
            .background(RoundedRectangle(cornerRadius: 10)
                .fill(isSelected ? cat.color.opacity(0.12) : AppTheme.backgroundLight)
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(isSelected ? cat.color : Color.clear, lineWidth: 1.5)))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - History View
struct HistoryView: View {
    @ObservedObject private var historyStore = AppHistoryStore.shared
    @State private var filterAction: HistoryAction? = nil
    @State private var searchText = ""

    var filteredEntries: [HistoryEntry] {
        var entries = historyStore.entries
        if let action = filterAction {
            entries = entries.filter { $0.action == action }
        }
        if !searchText.isEmpty {
            entries = entries.filter {
                $0.entityName.localizedCaseInsensitiveContains(searchText) ||
                $0.entityType.localizedCaseInsensitiveContains(searchText)
            }
        }
        return entries
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                FMTextField(title: "Search history...", text: $searchText, icon: "magnifyingglass")
                    .padding(.horizontal, 20)
                    .padding(.top, 8)

                // Filter chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterChip(title: "All", isActive: filterAction == nil) {
                            filterAction = nil
                        }
                        ForEach(HistoryAction.allCases, id: \.self) { action in
                            FilterChip(title: action.rawValue, color: action.color, isActive: filterAction == action) {
                                filterAction = filterAction == action ? nil : action
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }

                if filteredEntries.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "clock.arrow.circlepath")
                            .font(.system(size: 40)).foregroundColor(AppTheme.dividerStrong)
                        Text("No history yet").font(.system(size: 16, weight: .medium)).foregroundColor(AppTheme.textInactive)
                    }
                    .padding(40)
                } else {
                    ForEach(filteredEntries) { entry in
                        HistoryEntryRow(entry: entry)
                            .padding(.horizontal, 20)
                    }
                }

                Spacer().frame(height: 100)
            }
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("History")
        .navigationBarTitleDisplayMode(.large)
    }
}

// MARK: - History Entry Row
struct HistoryEntryRow: View {
    let entry: HistoryEntry

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(entry.action.color.opacity(0.15))
                    .frame(width: 40, height: 40)
                Image(systemName: entry.action.icon)
                    .font(.system(size: 16))
                    .foregroundColor(entry.action.color)
            }

            VStack(alignment: .leading, spacing: 3) {
                HStack {
                    Text(entry.entityName)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(AppTheme.textPrimary)
                    StatusBadge(text: entry.action.rawValue, color: entry.action.color)
                }
                Text(entry.entityType)
                    .font(.system(size: 11))
                    .foregroundColor(AppTheme.textInactive)
                if !entry.details.isEmpty {
                    Text(entry.details)
                        .font(.system(size: 11))
                        .foregroundColor(AppTheme.textSecondary)
                }
            }

            Spacer()

            Text(entry.timestamp.shortDisplay)
                .font(.system(size: 10))
                .foregroundColor(AppTheme.textInactive)
                .multilineTextAlignment(.trailing)
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 14).fill(AppTheme.card).shadow(color: AppTheme.shadow, radius: 4))
    }
}
