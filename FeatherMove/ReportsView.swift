import SwiftUI

// MARK: - Reports View
struct ReportsView: View {
    @EnvironmentObject var expenseVM: ExpenseViewModel
    @EnvironmentObject var birdVM: BirdGroupViewModel
    @EnvironmentObject var transportVM: TransportViewModel
    @EnvironmentObject var appVM: AppViewModel
    @EnvironmentObject var taskVM: TaskAlertViewModel

    @State private var showExportSheet = false
    @State private var exportURL: URL? = nil
    @State private var showShareSheet = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                // Summary cards
                HStack(spacing: 12) {
                    StatChip(value: "\(birdVM.totalBirds)", label: "Total Birds", color: AppTheme.primary)
                    StatChip(value: "$\(String(format: "%.0f", expenseVM.totalExpenses))", label: "Total Spend", color: AppTheme.action)
                    StatChip(value: "\(transportVM.completedPlans.count)", label: "Trips Done", color: AppTheme.technical)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)

                // Weekly expense chart
                WeeklyChartCard(data: expenseVM.weeklyExpenseTotals())
                    .padding(.horizontal, 20)

                // Bird group comparison
                GroupComparisonCard(groups: birdVM.birdGroups)
                    .padding(.horizontal, 20)

                // Risk level overview
                RiskOverviewCard(birdVM: birdVM, taskVM_alerts: taskVM.activeAlerts.count)
                    .padding(.horizontal, 20)

                // Expense breakdown
                ExpenseBreakdownCard(data: expenseVM.expensesByCategory())
                    .padding(.horizontal, 20)

                // Export / Share buttons
                VStack(spacing: 10) {
                    Button {
                        exportData()
                    } label: {
                        HStack {
                            Image(systemName: "square.and.arrow.up")
                            Text("Export Report as PDF")
                        }
                    }
                    .buttonStyle(PrimaryButtonStyle())

                    Button {
                        exportData()
                    } label: {
                        HStack {
                            Image(systemName: "square.and.arrow.up.on.square")
                            Text("Share Data")
                        }
                    }
                    .buttonStyle(SecondaryButtonStyle())
                }
                .padding(.horizontal, 20)

                Spacer().frame(height: 100)
            }
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("Reports")
        .navigationBarTitleDisplayMode(.large)
        .sheet(isPresented: $showShareSheet) {
            if let url = exportURL {
                ShareSheet(items: [url])
            }
        }
    }

    private func exportData() {
        exportURL = appVM.exportData(
            birdGroups: birdVM.birdGroups,
            plans: transportVM.plans,
            expenses: expenseVM.expenses
        )
        showShareSheet = exportURL != nil
    }
}

// MARK: - Weekly Chart Card
struct WeeklyChartCard: View {
    let data: [(String, Double)]
    private var maxValue: Double { data.map { $0.1 }.max() ?? 1 }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Weekly Expenses")
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(AppTheme.textPrimary)

            HStack(alignment: .bottom, spacing: 10) {
                ForEach(Array(data.enumerated()), id: \.offset) { _, item in
                    VStack(spacing: 6) {
                        Text("$\(String(format: "%.0f", item.1))")
                            .font(.system(size: 9, weight: .medium))
                            .foregroundColor(AppTheme.textInactive)

                        GeometryReader { geo in
                            VStack {
                                Spacer()
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(item.1 > 0 ? AppTheme.technical : AppTheme.divider)
                                    .frame(height: max(4, geo.size.height * CGFloat(item.1 / max(maxValue, 1))))
                            }
                        }
                        .frame(height: 100)

                        Text(item.0)
                            .font(.system(size: 10))
                            .foregroundColor(AppTheme.textInactive)
                    }
                    .frame(maxWidth: .infinity)
                }
            }

            HStack {
                Text("Total: $\(String(format: "%.2f", data.reduce(0) { $0 + $1.1 }))")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(AppTheme.textSecondary)
                Spacer()
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 16).fill(AppTheme.card).shadow(color: AppTheme.shadow, radius: 6))
    }
}

// MARK: - Group Comparison Card
struct GroupComparisonCard: View {
    let groups: [BirdGroup]
    private var maxCount: Int { groups.map { $0.count }.max() ?? 1 }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Group Comparison")
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(AppTheme.textPrimary)

            if groups.isEmpty {
                Text("No bird groups added yet")
                    .font(.system(size: 13))
                    .foregroundColor(AppTheme.textInactive)
            } else {
                ForEach(groups) { group in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text(group.birdType.icon).font(.system(size: 14))
                            Text(group.name)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(AppTheme.textPrimary)
                            Spacer()
                            Text("\(group.count) birds")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(AppTheme.textSecondary)
                            StatusBadge(text: group.status.rawValue, color: group.status.color)
                        }
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule().fill(AppTheme.divider).frame(height: 6)
                                Capsule()
                                    .fill(group.status.color)
                                    .frame(width: geo.size.width * CGFloat(group.count) / CGFloat(max(maxCount, 1)), height: 6)
                            }
                        }
                        .frame(height: 6)
                    }
                }
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 16).fill(AppTheme.card).shadow(color: AppTheme.shadow, radius: 6))
    }
}

// MARK: - Risk Overview Card
struct RiskOverviewCard: View {
    let birdVM: BirdGroupViewModel
    let taskVM_alerts: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Risk Overview")
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(AppTheme.textPrimary)

            HStack(spacing: 16) {
                RiskIndicator(label: "Healthy Groups", count: birdVM.healthyCount, color: AppTheme.statusOk)
                RiskIndicator(label: "At Risk", count: birdVM.atRiskCount, color: AppTheme.statusRisk)
                RiskIndicator(label: "Active Alerts", count: taskVM_alerts, color: AppTheme.statusDanger)
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 16).fill(AppTheme.card).shadow(color: AppTheme.shadow, radius: 6))
    }
}

struct RiskIndicator: View {
    let label: String
    let count: Int
    let color: Color

    var body: some View {
        VStack(spacing: 6) {
            Text("\(count)")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(color)
            Text(label)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(AppTheme.textInactive)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 12).fill(color.opacity(0.08)))
    }
}

// MARK: - Expense Breakdown Card
struct ExpenseBreakdownCard: View {
    let data: [(ExpenseCategory, Double)]
    private var total: Double { data.reduce(0) { $0 + $1.1 } }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Expense Breakdown")
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(AppTheme.textPrimary)

            if data.isEmpty {
                Text("No expenses recorded yet")
                    .font(.system(size: 13))
                    .foregroundColor(AppTheme.textInactive)
            } else {
                ForEach(data, id: \.0) { category, amount in
                    HStack(spacing: 10) {
                        ZStack {
                            Circle().fill(category.color.opacity(0.15)).frame(width: 32, height: 32)
                            Image(systemName: category.icon).font(.system(size: 14)).foregroundColor(category.color)
                        }
                        Text(category.rawValue)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(AppTheme.textPrimary)
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("$\(String(format: "%.2f", amount))")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(AppTheme.textPrimary)
                            Text("\(String(format: "%.0f", total > 0 ? (amount / total * 100) : 0))%")
                                .font(.system(size: 10))
                                .foregroundColor(AppTheme.textInactive)
                        }
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule().fill(AppTheme.divider).frame(height: 4)
                                Capsule()
                                    .fill(category.color)
                                    .frame(width: geo.size.width * CGFloat(total > 0 ? amount / total : 0), height: 4)
                            }
                        }
                        .frame(width: 60, height: 4)
                    }
                }
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 16).fill(AppTheme.card).shadow(color: AppTheme.shadow, radius: 6))
    }
}

// MARK: - Share Sheet
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
