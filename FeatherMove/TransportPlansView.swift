import SwiftUI

// MARK: - Transport Plans View
struct TransportPlansView: View {
    @EnvironmentObject var transportVM: TransportViewModel
    @EnvironmentObject var birdVM: BirdGroupViewModel
    @State private var showLoadRoute = false
    @State private var selectedPlan: TransportPlan? = nil
    @State private var filterStatus: TripStatus? = nil

    var filteredPlans: [TransportPlan] {
        if let status = filterStatus {
            return transportVM.plans.filter { $0.status == status }
        }
        return transportVM.plans
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                // Status filter chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        FilterChip(title: "All", isActive: filterStatus == nil) {
                            filterStatus = nil
                        }
                        ForEach(TripStatus.allCases) { status in
                            FilterChip(title: status.rawValue, color: status.color, isActive: filterStatus == status) {
                                filterStatus = filterStatus == status ? nil : status
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.top, 8)

                // Stats
                HStack(spacing: 12) {
                    StatChip(value: "\(transportVM.activePlans.count)", label: "Active", color: AppTheme.action)
                    StatChip(value: "\(transportVM.upcomingPlans.count)", label: "Planned", color: AppTheme.technical)
                    StatChip(value: "\(transportVM.completedPlans.count)", label: "Done", color: AppTheme.primary)
                }
                .padding(.horizontal, 20)

                // Main Load & Route CTA
                Button {
                    showLoadRoute = true
                } label: {
                    HStack(spacing: 12) {
                        ZStack {
                            Circle().fill(AppTheme.action.opacity(0.15)).frame(width: 44, height: 44)
                            Image(systemName: "truck.box.fill").font(.system(size: 20)).foregroundColor(AppTheme.action)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Load & Route Calculator")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(AppTheme.textPrimary)
                            Text("Calculate containers, check temperature risk")
                                .font(.system(size: 11))
                                .foregroundColor(AppTheme.textInactive)
                        }
                        Spacer()
                        Image(systemName: "arrow.right.circle.fill")
                            .font(.system(size: 20))
                            .foregroundColor(AppTheme.action)
                    }
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(AppTheme.card)
                            .shadow(color: AppTheme.shadow, radius: 6)
                    )
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 20)

                // Plans list
                if filteredPlans.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "truck.box")
                            .font(.system(size: 40))
                            .foregroundColor(AppTheme.dividerStrong)
                        Text("No transport plans")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(AppTheme.textInactive)
                        Text("Use Load & Route to create your first trip")
                            .font(.system(size: 13))
                            .foregroundColor(AppTheme.textInactive)
                            .multilineTextAlignment(.center)
                    }
                    .padding(40)
                } else {
                    ForEach(filteredPlans) { plan in
                        TransportPlanCard(plan: plan, onTap: {
                            selectedPlan = plan
                        }, onStart: {
                            transportVM.startTrip(plan)
                        }, onDelete: {
                            transportVM.deletePlan(plan)
                        })
                        .padding(.horizontal, 20)
                    }
                }

                Spacer().frame(height: 100)
            }
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("Transport Plans")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showLoadRoute = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(AppTheme.primary)
                }
            }
        }
        .sheet(isPresented: $showLoadRoute) {
            NavigationView {
                LoadRouteView()
                    .environmentObject(transportVM)
                    .environmentObject(birdVM)
            }
        }
        .sheet(item: $selectedPlan) { plan in
            PlanDetailView(plan: plan)
                .environmentObject(transportVM)
        }
    }
}

// MARK: - Transport Plan Card
struct TransportPlanCard: View {
    let plan: TransportPlan
    let onTap: () -> Void
    let onStart: () -> Void
    let onDelete: () -> Void

    @State private var showDeleteAlert = false

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(plan.title)
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(AppTheme.textPrimary)
                        Text(plan.scheduledDate.shortDisplay)
                            .font(.system(size: 12))
                            .foregroundColor(AppTheme.textInactive)
                    }
                    Spacer()
                    StatusBadge(text: plan.status.rawValue, color: plan.status.color)
                }

                HStack(spacing: 16) {
                    Label("\(plan.totalBirds) birds", systemImage: "bird.fill")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(AppTheme.textSecondary)
                    Label("\(plan.containersNeeded) containers", systemImage: "shippingbox")
                        .font(.system(size: 12))
                        .foregroundColor(AppTheme.textSecondary)
                    Label("\(String(format: "%.1f", plan.travelTimeHours))h", systemImage: "clock")
                        .font(.system(size: 12))
                        .foregroundColor(AppTheme.textSecondary)
                }

                // Temperature risk
                HStack(spacing: 6) {
                    Image(systemName: plan.temperatureRisk.icon)
                        .font(.system(size: 12))
                        .foregroundColor(plan.temperatureRisk.color)
                    Text("\(String(format: "%.0f", plan.temperature))°C — \(plan.temperatureRisk.rawValue) Risk")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(plan.temperatureRisk.color)
                }

                if plan.status == .planned {
                    HStack(spacing: 8) {
                        Button("Start Trip") { onStart() }
                            .buttonStyle(IconButtonStyle(color: AppTheme.action))
                        Spacer()
                        Button {
                            showDeleteAlert = true
                        } label: {
                            Image(systemName: "trash").font(.system(size: 14)).foregroundColor(AppTheme.statusDanger)
                        }
                    }
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(AppTheme.card)
                    .shadow(color: AppTheme.shadow, radius: 6, x: 0, y: 2)
            )
        }
        .buttonStyle(.plain)
        .alert("Delete Plan", isPresented: $showDeleteAlert) {
            Button("Delete", role: .destructive) { onDelete() }
            Button("Cancel", role: .cancel) {}
        }
    }
}

// MARK: - Plan Detail View
struct PlanDetailView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var transportVM: TransportViewModel
    let plan: TransportPlan

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    // Header
                    VStack(spacing: 8) {
                        HStack {
                            StatusBadge(text: plan.status.rawValue, color: plan.status.color)
                            Spacer()
                            Text(plan.scheduledDate.shortDisplay)
                                .font(.system(size: 13))
                                .foregroundColor(AppTheme.textInactive)
                        }

                        HStack(spacing: 12) {
                            ResultMetricTile(value: "\(plan.totalBirds)", label: "Birds", icon: "bird.fill", color: AppTheme.primary)
                            ResultMetricTile(value: "\(plan.containersNeeded)", label: "Containers", icon: "shippingbox.fill", color: AppTheme.technical)
                            ResultMetricTile(value: "\(String(format: "%.1f", plan.travelTimeHours))h", label: "Travel", icon: "clock.fill", color: AppTheme.action)
                        }
                    }
                    .padding(16)
                    .background(RoundedRectangle(cornerRadius: 16).fill(AppTheme.card).shadow(color: AppTheme.shadow, radius: 6))
                    .padding(.horizontal, 20)

                    // Route
                    if !plan.route.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Route").font(.system(size: 15, weight: .bold)).foregroundColor(AppTheme.textPrimary)
                            ForEach(Array(plan.route.enumerated()), id: \.element.id) { idx, stop in
                                RouteStopRow(stop: stop, index: idx, isLast: idx == plan.route.count - 1) {
                                    transportVM.completeStop(planId: plan.id, stopId: stop.id)
                                }
                            }
                        }
                        .padding(16)
                        .background(RoundedRectangle(cornerRadius: 16).fill(AppTheme.card).shadow(color: AppTheme.shadow, radius: 6))
                        .padding(.horizontal, 20)
                    }

                    // Bird groups
                    if !plan.birdGroupNames.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Bird Groups").font(.system(size: 15, weight: .bold)).foregroundColor(AppTheme.textPrimary)
                            ForEach(plan.birdGroupNames, id: \.self) { name in
                                HStack {
                                    Image(systemName: "bird.fill").foregroundColor(AppTheme.primary).font(.system(size: 13))
                                    Text(name).font(.system(size: 13)).foregroundColor(AppTheme.textPrimary)
                                }
                            }
                        }
                        .padding(16)
                        .background(RoundedRectangle(cornerRadius: 16).fill(AppTheme.card).shadow(color: AppTheme.shadow, radius: 6))
                        .padding(.horizontal, 20)
                    }

                    if !plan.notes.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Notes").font(.system(size: 13, weight: .semibold)).foregroundColor(AppTheme.textSecondary)
                            Text(plan.notes).font(.system(size: 14)).foregroundColor(AppTheme.textPrimary)
                        }
                        .padding(16)
                        .background(RoundedRectangle(cornerRadius: 16).fill(AppTheme.card).shadow(color: AppTheme.shadow, radius: 6))
                        .padding(.horizontal, 20)
                    }

                    // Arrival check status
                    if plan.status == .completed {
                        HStack {
                            Image(systemName: plan.arrivalChecked ? "checkmark.seal.fill" : "seal")
                                .foregroundColor(plan.arrivalChecked ? AppTheme.primary : AppTheme.textInactive)
                            Text(plan.arrivalChecked ? "Arrival check completed" : "Arrival check not done")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(plan.arrivalChecked ? AppTheme.primary : AppTheme.textInactive)
                        }
                        .padding(14)
                        .background(RoundedRectangle(cornerRadius: 14).fill(AppTheme.backgroundLight))
                        .padding(.horizontal, 20)
                    }

                    Spacer().frame(height: 60)
                }
                .padding(.top, 16)
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle(plan.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }.foregroundColor(AppTheme.primary)
                }
            }
        }
    }
}

struct RouteStopRow: View {
    let stop: RouteStop
    let index: Int
    let isLast: Bool
    let onComplete: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(spacing: 0) {
                ZStack {
                    Circle()
                        .fill(stop.isCompleted ? AppTheme.primary : AppTheme.backgroundLight)
                        .frame(width: 28, height: 28)
                    if stop.isCompleted {
                        Image(systemName: "checkmark").font(.system(size: 12, weight: .bold)).foregroundColor(.white)
                    } else {
                        Text("\(index + 1)").font(.system(size: 12, weight: .bold)).foregroundColor(AppTheme.textSecondary)
                    }
                }
                if !isLast {
                    Rectangle().fill(AppTheme.divider).frame(width: 2, height: 30)
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(stop.name)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(AppTheme.textPrimary)
                if !stop.address.isEmpty {
                    Text(stop.address).font(.system(size: 11)).foregroundColor(AppTheme.textInactive)
                }
                if !stop.estimatedTime.isEmpty {
                    Label(stop.estimatedTime, systemImage: "clock")
                        .font(.system(size: 11))
                        .foregroundColor(AppTheme.technicalSoft)
                }
                if !stop.isCompleted {
                    Button("Mark Arrived") { onComplete() }
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(AppTheme.primary)
                        .padding(.top, 2)
                }
            }
        }
    }
}

// MARK: - Filter Chip
struct FilterChip: View {
    let title: String
    var color: Color = AppTheme.primary
    let isActive: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 12, weight: isActive ? .bold : .semibold))
                .foregroundColor(isActive ? .white : AppTheme.textSecondary)
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(
                    Capsule().fill(isActive ? color : AppTheme.backgroundLight)
                )
        }
        .buttonStyle(.plain)
    }
}
