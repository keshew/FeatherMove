import SwiftUI

// MARK: - Dashboard View
struct DashboardView: View {
    @EnvironmentObject var birdVM: BirdGroupViewModel
    @EnvironmentObject var transportVM: TransportViewModel
    @EnvironmentObject var taskVM: TaskAlertViewModel
    @EnvironmentObject var expenseVM: ExpenseViewModel

    @State private var showAddGroup = false
    @State private var showAddRecord = false
    @State private var showAlerts = false
    @State private var showLoadRoute = false
    @State private var metricAnimated = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("FeatherMove")
                            .font(.system(size: 26, weight: .bold, design: .rounded))
                            .foregroundColor(AppTheme.textPrimary)
                        Text(Date().shortDisplay)
                            .font(.system(size: 13))
                            .foregroundColor(AppTheme.textInactive)
                    }
                    Spacer()
                    Button {
                        showAlerts = true
                    } label: {
                        ZStack(alignment: .topTrailing) {
                            Image(systemName: "bell.fill")
                                .font(.system(size: 20))
                                .foregroundColor(AppTheme.textPrimary)
                                .padding(10)
                                .background(Circle().fill(AppTheme.backgroundLight))
                            if !taskVM.activeAlerts.isEmpty {
                                Circle()
                                    .fill(AppTheme.statusDanger)
                                    .frame(width: 10, height: 10)
                                    .offset(x: 2, y: -2)
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)

                // MARK: Main Metric Card
                ZStack {
                    LinearGradient(
                        colors: [AppTheme.primaryDark, AppTheme.primary],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    )
                    .cornerRadius(20)
                    .shadow(color: AppTheme.greenGlow, radius: 12, x: 0, y: 6)

                    VStack(spacing: 8) {
                        HStack {
                            Text("Total Flock")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.white.opacity(0.8))
                            Spacer()
                            Image(systemName: "bird.fill")
                                .foregroundColor(.white.opacity(0.7))
                        }

                        HStack(alignment: .lastTextBaseline, spacing: 6) {
                            Text(metricAnimated ? "\(birdVM.totalBirds)" : "0")
                                .font(.system(size: 52, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                                .animation(.spring(response: 0.6, dampingFraction: 0.7), value: metricAnimated)

                            Text("birds")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(.white.opacity(0.7))
                        }

                        HStack(spacing: 16) {
                            MetricPill(icon: "checkmark.circle.fill", value: "\(birdVM.healthyCount)", label: "Healthy", color: .white)
                            MetricPill(icon: "exclamationmark.triangle.fill", value: "\(birdVM.atRiskCount)", label: "At Risk", color: Color(hex: "FDE68A"))
                            MetricPill(icon: "list.bullet", value: "\(birdVM.birdGroups.count)", label: "Groups", color: .white)
                        }
                    }
                    .padding(20)
                }
                .padding(.horizontal, 20)
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        metricAnimated = true
                    }
                }

                // MARK: Quick Actions
                HStack(spacing: 12) {
                    QuickActionCard(icon: "plus.circle.fill", title: "Add Group", color: AppTheme.primary) {
                        showAddGroup = true
                    }
                    QuickActionCard(icon: "doc.badge.plus", title: "Add Record", color: AppTheme.technical) {
                        showAddRecord = true
                    }
                    QuickActionCard(icon: "truck.box.fill", title: "Load & Route", color: AppTheme.action) {
                        showLoadRoute = true
                    }
                }
                .padding(.horizontal, 20)

                // MARK: Today Tasks
                VStack(spacing: 12) {
                    SectionHeader(title: "Today's Tasks")
                        .padding(.horizontal, 20)

                    if taskVM.todayTasks.isEmpty {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(AppTheme.primary)
                            Text("All tasks done for today!")
                                .font(.system(size: 14))
                                .foregroundColor(AppTheme.textSecondary)
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity)
                        .background(RoundedRectangle(cornerRadius: 14).fill(AppTheme.backgroundLight))
                        .padding(.horizontal, 20)
                    } else {
                        ForEach(taskVM.todayTasks.prefix(3)) { task in
                            DashboardTaskRow(task: task) {
                                taskVM.toggleTask(task)
                            }
                            .padding(.horizontal, 20)
                        }
                    }
                }

                // MARK: Active Transport
                if !transportVM.activePlans.isEmpty || !transportVM.upcomingPlans.isEmpty {
                    VStack(spacing: 12) {
                        SectionHeader(title: "Transport Plans")
                            .padding(.horizontal, 20)

                        ForEach((transportVM.activePlans + transportVM.upcomingPlans).prefix(2)) { plan in
                            DashboardTripCard(plan: plan)
                                .padding(.horizontal, 20)
                        }
                    }
                }

                // MARK: Bird Groups Overview
                VStack(spacing: 12) {
                    SectionHeader(title: "Bird Groups")
                        .padding(.horizontal, 20)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(birdVM.birdGroups.prefix(5)) { group in
                                BirdGroupMiniCard(group: group)
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                }

                // MARK: Alerts
                if !taskVM.activeAlerts.isEmpty {
                    VStack(spacing: 10) {
                        SectionHeader(title: "Alerts", action: { showAlerts = true })
                            .padding(.horizontal, 20)

                        ForEach(taskVM.activeAlerts.prefix(2)) { alert in
                            AlertBannerRow(alert: alert,
                                           onResolve: { taskVM.resolveAlert(alert) },
                                           onSnooze: { taskVM.snoozeAlert(alert) })
                                .padding(.horizontal, 20)
                        }
                    }
                }

                Spacer().frame(height: 100)
            }
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationBarHidden(true)
        .sheet(isPresented: $showAddGroup) {
            AddGroupView(onSave: { group in birdVM.addGroup(group) })
                .environmentObject(birdVM)
        }
        .sheet(isPresented: $showAddRecord) {
            AddRecordView(birdGroups: birdVM.birdGroups) { record in
                expenseVM.addRecord(record)
            }
        }
        .sheet(isPresented: $showAlerts) {
            AlertsRecommendationsView()
                .environmentObject(taskVM)
        }
        .sheet(isPresented: $showLoadRoute) {
            NavigationView {
                LoadRouteView()
                    .environmentObject(transportVM)
                    .environmentObject(birdVM)
            }
        }
    }
}

// MARK: - Supporting Components
struct MetricPill: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon).font(.system(size: 11)).foregroundColor(color.opacity(0.8))
            VStack(alignment: .leading, spacing: 0) {
                Text(value).font(.system(size: 14, weight: .bold)).foregroundColor(color)
                Text(label).font(.system(size: 9)).foregroundColor(color.opacity(0.7))
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Capsule().fill(Color.white.opacity(0.15)))
    }
}

struct QuickActionCard: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void

    @State private var pressed = false

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                ZStack {
                    Circle().fill(color.opacity(0.15)).frame(width: 44, height: 44)
                    Image(systemName: icon)
                        .font(.system(size: 20))
                        .foregroundColor(color)
                }
                Text(title)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(AppTheme.textPrimary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(AppTheme.card)
                    .shadow(color: AppTheme.shadow, radius: 6, x: 0, y: 2)
            )
        }
        .buttonStyle(ScalePressStyle())
    }
}

struct ScalePressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

struct DashboardTaskRow: View {
    let task: TaskItem
    let onToggle: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button(action: onToggle) {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22))
                    .foregroundColor(task.isCompleted ? AppTheme.primary : AppTheme.dividerStrong)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(task.title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(task.isCompleted ? AppTheme.textInactive : AppTheme.textPrimary)
                    .strikethrough(task.isCompleted, color: AppTheme.textInactive)
                Text(task.category.rawValue)
                    .font(.system(size: 11))
                    .foregroundColor(AppTheme.textInactive)
            }

            Spacer()

            StatusBadge(text: task.priority.rawValue, color: task.priority.color)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(AppTheme.card)
                .shadow(color: AppTheme.shadow, radius: 4, x: 0, y: 1)
        )
    }
}

struct DashboardTripCard: View {
    let plan: TransportPlan

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(AppTheme.action.opacity(0.12))
                    .frame(width: 44, height: 44)
                Image(systemName: "truck.box.fill")
                    .foregroundColor(AppTheme.action)
                    .font(.system(size: 18))
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(plan.title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(AppTheme.textPrimary)
                Text("\(plan.totalBirds) birds · \(plan.containersNeeded) containers")
                    .font(.system(size: 12))
                    .foregroundColor(AppTheme.textInactive)
            }

            Spacer()

            StatusBadge(text: plan.status.rawValue, color: plan.status.color)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(AppTheme.card)
                .shadow(color: AppTheme.shadow, radius: 4, x: 0, y: 1)
        )
    }
}

struct BirdGroupMiniCard: View {
    let group: BirdGroup

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(group.birdType.icon)
                    .font(.system(size: 24))
                Spacer()
                StatusBadge(text: group.status.rawValue, color: group.status.color)
            }

            Text(group.name)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(AppTheme.textPrimary)
                .lineLimit(1)

            HStack(spacing: 4) {
                Image(systemName: "bird.fill").font(.system(size: 10)).foregroundColor(AppTheme.textInactive)
                Text("\(group.count)").font(.system(size: 12, weight: .semibold)).foregroundColor(AppTheme.textPrimary)
                Text("birds").font(.system(size: 11)).foregroundColor(AppTheme.textInactive)
            }

            Text(group.coopName)
                .font(.system(size: 10))
                .foregroundColor(AppTheme.textInactive)
        }
        .padding(14)
        .frame(width: 140)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(AppTheme.card)
                .shadow(color: AppTheme.shadow, radius: 6, x: 0, y: 2)
        )
    }
}

struct AlertBannerRow: View {
    let alert: AlertItem
    let onResolve: () -> Void
    let onSnooze: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: alert.type.icon)
                .font(.system(size: 18))
                .foregroundColor(alert.type.color)

            VStack(alignment: .leading, spacing: 2) {
                Text(alert.title)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(AppTheme.textPrimary)
                Text(alert.message)
                    .font(.system(size: 11))
                    .foregroundColor(AppTheme.textSecondary)
                    .lineLimit(2)
            }

            Spacer()

            VStack(spacing: 4) {
                Button("Resolve", action: onResolve)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(AppTheme.primary)
                Button("Snooze", action: onSnooze)
                    .font(.system(size: 10))
                    .foregroundColor(AppTheme.textInactive)
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(alert.type.color.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(alert.type.color.opacity(0.3), lineWidth: 1)
                )
        )
    }
}
