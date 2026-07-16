import SwiftUI

// MARK: - Alerts & Recommendations View
struct AlertsRecommendationsView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var taskVM: TaskAlertViewModel
    @State private var activeTab: ARTab = .alerts

    enum ARTab: String, CaseIterable {
        case alerts = "Alerts"
        case recommendations = "Insights"
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                Picker("Tab", selection: $activeTab) {
                    ForEach(ARTab.allCases, id: \.self) { tab in
                        Text(tab.rawValue).tag(tab)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)

                if activeTab == .alerts {
                    AlertsListView()
                        .environmentObject(taskVM)
                } else {
                    RecommendationsListView()
                        .environmentObject(taskVM)
                }
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle("Alerts & Insights")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }.foregroundColor(AppTheme.primary)
                }
            }
        }
    }
}

// MARK: - Alerts List
struct AlertsListView: View {
    @EnvironmentObject var taskVM: TaskAlertViewModel
    @State private var showAddAlert = false
    @State private var showResolved = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                HStack(spacing: 12) {
                    StatChip(value: "\(taskVM.activeAlerts.count)", label: "Active", color: AppTheme.statusDanger)
                    StatChip(value: "\(taskVM.alerts.filter { $0.isResolved }.count)", label: "Resolved", color: AppTheme.primary)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)

                if taskVM.activeAlerts.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "bell.slash.fill")
                            .font(.system(size: 40))
                            .foregroundColor(AppTheme.dividerStrong)
                        Text("No active alerts")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(AppTheme.textInactive)
                        Text("Your flock is doing great!")
                            .font(.system(size: 13))
                            .foregroundColor(AppTheme.textInactive)
                    }
                    .padding(40)
                } else {
                    ForEach(taskVM.activeAlerts) { alert in
                        AlertDetailCard(alert: alert,
                                         onResolve: { taskVM.resolveAlert(alert) },
                                         onSnooze: { taskVM.snoozeAlert(alert) })
                        .padding(.horizontal, 20)
                    }
                }

                // Resolved alerts toggle
                if taskVM.alerts.contains(where: { $0.isResolved }) {
                    Button {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                            showResolved.toggle()
                        }
                    } label: {
                        HStack {
                            Text("Resolved Alerts")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(AppTheme.textInactive)
                            Spacer()
                            Image(systemName: showResolved ? "chevron.up" : "chevron.down")
                                .font(.system(size: 12)).foregroundColor(AppTheme.textInactive)
                        }
                        .padding(.horizontal, 20)
                    }
                    .buttonStyle(.plain)

                    if showResolved {
                        ForEach(taskVM.alerts.filter { $0.isResolved }) { alert in
                            AlertDetailCard(alert: alert, onResolve: {}, onSnooze: {})
                                .opacity(0.6)
                                .padding(.horizontal, 20)
                        }
                    }
                }

                Spacer().frame(height: 80)
            }
        }
    }
}

// MARK: - Alert Detail Card
struct AlertDetailCard: View {
    let alert: AlertItem
    let onResolve: () -> Void
    let onSnooze: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(alert.type.color.opacity(0.15))
                        .frame(width: 40, height: 40)
                    Image(systemName: alert.type.icon)
                        .font(.system(size: 18))
                        .foregroundColor(alert.type.color)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(alert.title)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(AppTheme.textPrimary)
                    Text(alert.createdAt.shortDisplay)
                        .font(.system(size: 11))
                        .foregroundColor(AppTheme.textInactive)
                }
                Spacer()

                if alert.isSnoozed {
                    StatusBadge(text: "Snoozed", color: AppTheme.textInactive)
                } else if alert.isResolved {
                    StatusBadge(text: "Resolved", color: AppTheme.statusOk)
                } else {
                    StatusBadge(text: alert.type.rawValue, color: alert.type.color)
                }
            }

            Text(alert.message)
                .font(.system(size: 13))
                .foregroundColor(AppTheme.textSecondary)
                .lineSpacing(3)

            if !alert.isResolved {
                HStack(spacing: 8) {
                    Button {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                            onResolve()
                        }
                    } label: {
                        Label("Resolve", systemImage: "checkmark.circle")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(AppTheme.primary)
                    }
                    .buttonStyle(IconButtonStyle(color: AppTheme.primary))

                    Button {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                            onSnooze()
                        }
                    } label: {
                        Label("Snooze 4h", systemImage: "clock.badge.checkmark")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(AppTheme.textInactive)
                    }
                    .buttonStyle(IconButtonStyle(color: AppTheme.textInactive))
                }
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(AppTheme.card)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(alert.isResolved ? Color.clear : alert.type.color.opacity(0.3), lineWidth: 1)
                )
                .shadow(color: AppTheme.shadow, radius: 6)
        )
    }
}

// MARK: - Recommendations List
struct RecommendationsListView: View {
    @EnvironmentObject var taskVM: TaskAlertViewModel

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                Text("Based on your flock's data")
                    .font(.system(size: 13))
                    .foregroundColor(AppTheme.textInactive)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                    .padding(.top, 8)

                ForEach(taskVM.recommendations) { rec in
                    RecommendationCard(rec: rec,
                                        onAddToTasks: { taskVM.addRecommendationToTasks(rec) },
                                        onSave: { taskVM.saveRecommendation(rec) })
                    .padding(.horizontal, 20)
                }

                Spacer().frame(height: 80)
            }
        }
    }
}

// MARK: - Recommendation Card
struct RecommendationCard: View {
    let rec: Recommendation
    let onAddToTasks: () -> Void
    let onSave: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(rec.title)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(AppTheme.textPrimary)
                    Text(rec.category)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(AppTheme.textInactive)
                }
                Spacer()
                StatusBadge(text: rec.priority.rawValue, color: rec.priority.color)
            }

            Text(rec.description)
                .font(.system(size: 13))
                .foregroundColor(AppTheme.textSecondary)
                .lineSpacing(3)

            HStack(spacing: 8) {
                if rec.isAddedToTasks {
                    Label("Added to Tasks", systemImage: "checkmark.circle.fill")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(AppTheme.primary)
                } else {
                    Button {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                            onAddToTasks()
                        }
                    } label: {
                        Label("Add to Tasks", systemImage: "plus.circle")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(AppTheme.technical)
                    }
                    .buttonStyle(IconButtonStyle(color: AppTheme.technical))
                }

                if !rec.isSaved {
                    Button {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                            onSave()
                        }
                    } label: {
                        Label("Save", systemImage: "bookmark")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(AppTheme.action)
                    }
                    .buttonStyle(IconButtonStyle(color: AppTheme.action))
                } else {
                    Label("Saved", systemImage: "bookmark.fill")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(AppTheme.action)
                }
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(AppTheme.card)
                .shadow(color: AppTheme.shadow, radius: 6)
        )
    }
}
