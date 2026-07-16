import SwiftUI

// MARK: - Load & Route View (main feature screen)
struct LoadRouteView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var transportVM: TransportViewModel
    @EnvironmentObject var birdVM: BirdGroupViewModel

    @State private var activeTab: LRTab = .calculator
    @State private var showCreatePlan = false
    @State private var showSavedFeedback = false

    enum LRTab: String, CaseIterable {
        case calculator = "Calculator"
        case conditions = "Conditions"
        case arrival = "Arrival"
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                // Tab switcher
                HStack(spacing: 0) {
                    ForEach(LRTab.allCases, id: \.self) { tab in
                        Button {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                                activeTab = tab
                            }
                        } label: {
                            Text(tab.rawValue)
                                .font(.system(size: 13, weight: activeTab == tab ? .bold : .semibold))
                                .foregroundColor(activeTab == tab ? .white : AppTheme.textInactive)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(activeTab == tab ? AppTheme.action : Color.clear)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(4)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(AppTheme.backgroundLight)
                )
                .padding(.horizontal, 20)
                .padding(.top, 8)

                // Tab content
                switch activeTab {
                case .calculator:
                    LoadCalculatorSection()
                        .environmentObject(transportVM)
                case .conditions:
                    ConditionsSection()
                case .arrival:
                    ArrivalSection(plans: transportVM.activePlans + transportVM.upcomingPlans) { plan in
                        transportVM.completeTrip(plan, arrivalChecked: true)
                    }
                }

                // Create trip button
                if activeTab == .calculator, let result = transportVM.calcResult {
                    Button {
                        showCreatePlan = true
                    } label: {
                        HStack {
                            Image(systemName: "truck.box.fill")
                            Text("Start Trip with These Settings")
                        }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .padding(.horizontal, 20)
                }

                Spacer().frame(height: 100)
            }
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("Load & Route")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Done") { dismiss() }
                    .foregroundColor(AppTheme.primary)
            }
        }
        .sheet(isPresented: $showCreatePlan) {
            if let result = transportVM.calcResult {
                CreateTripFromCalcView(result: result, birdGroups: birdVM.birdGroups) { plan in
                    transportVM.addPlan(plan)
                    showSavedFeedback = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        showCreatePlan = false
                        dismiss()
                    }
                }
                .environmentObject(transportVM)
            }
        }
    }
}

// MARK: - Load Calculator Section
struct LoadCalculatorSection: View {
    @EnvironmentObject var transportVM: TransportViewModel

    var body: some View {
        VStack(spacing: 16) {
            // Input card
            VStack(spacing: 14) {
                Text("Transport Parameters")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)

                FMTextField(title: "Total bird count *", text: $transportVM.calcBirdCount, icon: "bird.fill", keyboardType: .numberPad)
                FMTextField(title: "Container capacity (birds/container)", text: $transportVM.calcContainerCapacity, icon: "shippingbox", keyboardType: .numberPad)
                FMTextField(title: "Travel time (hours)", text: $transportVM.calcTravelHours, icon: "clock", keyboardType: .decimalPad)
                FMTextField(title: "Ambient temperature (°C)", text: $transportVM.calcTemperature, icon: "thermometer", keyboardType: .decimalPad)

                Button("Calculate Load") {
                    transportVM.calculateLoad()
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                }
                .buttonStyle(PrimaryButtonStyle())
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(AppTheme.card)
                    .shadow(color: AppTheme.shadow, radius: 6)
            )
            .padding(.horizontal, 20)

            // Results
            if let result = transportVM.calcResult {
                LoadResultCard(result: result)
                    .padding(.horizontal, 20)
                    .transition(.scale.combined(with: .opacity))
                    .animation(.spring(response: 0.5, dampingFraction: 0.7), value: result.birdCount)
            }
        }
    }
}

// MARK: - Load Result Card
struct LoadResultCard: View {
    let result: LoadCalcResult

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Load Calculation Result")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)
                Spacer()
                StatusBadge(text: result.temperatureRisk.rawValue + " Risk", color: result.temperatureRisk.color)
            }

            // Key metrics
            HStack(spacing: 12) {
                ResultMetricTile(
                    value: "\(result.containersNeeded)",
                    label: "Containers Needed",
                    icon: "shippingbox.fill",
                    color: AppTheme.technical
                )
                ResultMetricTile(
                    value: "\(result.birdCount)",
                    label: "Total Birds",
                    icon: "bird.fill",
                    color: AppTheme.primary
                )
                ResultMetricTile(
                    value: "\(String(format: "%.1f", result.travelHours))h",
                    label: "Travel Time",
                    icon: "clock.fill",
                    color: AppTheme.action
                )
            }

            // Temperature gauge
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: result.temperatureRisk.icon)
                        .foregroundColor(result.temperatureRisk.color)
                    Text("Temperature: \(String(format: "%.1f", result.temperature))°C")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(AppTheme.textPrimary)
                    Spacer()
                }
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(AppTheme.divider).frame(height: 8)
                        Capsule()
                            .fill(result.temperatureRisk.color)
                            .frame(width: geo.size.width * CGFloat(min(result.temperature / 40.0, 1.0)), height: 8)
                    }
                }
                .frame(height: 8)
            }

            Divider()

            // Recommendations
            VStack(alignment: .leading, spacing: 8) {
                Text("Recommendations")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)

                ForEach(Array(result.recommendations.enumerated()), id: \.offset) { _, rec in
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 12))
                            .foregroundColor(AppTheme.primary)
                            .padding(.top, 2)
                        Text(rec)
                            .font(.system(size: 12))
                            .foregroundColor(AppTheme.textSecondary)
                    }
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(AppTheme.card)
                .shadow(color: AppTheme.shadow, radius: 8)
        )
    }
}

struct ResultMetricTile: View {
    let value: String
    let label: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(color)
            Text(value)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(AppTheme.textPrimary)
            Text(label)
                .font(.system(size: 9, weight: .medium))
                .foregroundColor(AppTheme.textInactive)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(color.opacity(0.08))
        )
    }
}

// MARK: - Conditions Section
struct ConditionsSection: View {
    @State private var tempReading = ""
    @State private var humidityReading = ""
    @State private var ventilationOk = true
    @State private var waterAvailable = true
    @State private var stressObserved = false
    @State private var readings: [ConditionReading] = []
    @State private var savedFeedback = false

    var body: some View {
        VStack(spacing: 16) {
            VStack(spacing: 14) {
                Text("Log Current Conditions")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)

                FMTextField(title: "Temperature (°C)", text: $tempReading, icon: "thermometer", keyboardType: .decimalPad)
                FMTextField(title: "Humidity (%)", text: $humidityReading, icon: "humidity", keyboardType: .decimalPad)

                Toggle(isOn: $ventilationOk) {
                    Label("Ventilation OK", systemImage: "wind")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(AppTheme.textPrimary)
                }
                .tint(AppTheme.primary)

                Toggle(isOn: $waterAvailable) {
                    Label("Water Available", systemImage: "drop.fill")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(AppTheme.textPrimary)
                }
                .tint(AppTheme.primary)

                Toggle(isOn: $stressObserved) {
                    Label("Stress Signs Observed", systemImage: "exclamationmark.triangle")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(AppTheme.textPrimary)
                }
                .tint(AppTheme.statusDanger)

                Button("Log Reading") {
                    logReading()
                }
                .buttonStyle(PrimaryButtonStyle())
            }
            .padding(16)
            .background(RoundedRectangle(cornerRadius: 16).fill(AppTheme.card).shadow(color: AppTheme.shadow, radius: 6))
            .padding(.horizontal, 20)

            if !readings.isEmpty {
                VStack(spacing: 10) {
                    Text("Recent Readings")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(AppTheme.textPrimary)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    ForEach(readings.prefix(5)) { r in
                        ConditionReadingRow(reading: r)
                    }
                }
                .padding(.horizontal, 20)
            }

            if savedFeedback {
                HStack {
                    Image(systemName: "checkmark.circle.fill").foregroundColor(AppTheme.primary)
                    Text("Reading logged!").font(.system(size: 13, weight: .semibold)).foregroundColor(AppTheme.primary)
                }
                .padding(.horizontal, 20)
            }
        }
    }

    private func logReading() {
        let reading = ConditionReading(
            temperature: Double(tempReading) ?? 0,
            humidity: Double(humidityReading) ?? 0,
            ventilationOk: ventilationOk,
            waterAvailable: waterAvailable,
            stressObserved: stressObserved,
            timestamp: Date()
        )
        readings.insert(reading, at: 0)
        savedFeedback = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { savedFeedback = false }
        tempReading = ""
        humidityReading = ""
    }
}

struct ConditionReading: Identifiable {
    let id = UUID()
    let temperature: Double
    let humidity: Double
    let ventilationOk: Bool
    let waterAvailable: Bool
    let stressObserved: Bool
    let timestamp: Date
}

struct ConditionReadingRow: View {
    let reading: ConditionReading
    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 10) {
                    Label("\(String(format: "%.1f", reading.temperature))°C", systemImage: "thermometer")
                        .font(.system(size: 12, weight: .semibold)).foregroundColor(AppTheme.technical)
                    Label("\(String(format: "%.0f", reading.humidity))%", systemImage: "humidity")
                        .font(.system(size: 12)).foregroundColor(AppTheme.technicalSoft)
                }
                HStack(spacing: 8) {
                    iconStatus("wind", ok: reading.ventilationOk)
                    iconStatus("drop.fill", ok: reading.waterAvailable)
                    if reading.stressObserved {
                        Label("Stress!", systemImage: "exclamationmark.triangle.fill")
                            .font(.system(size: 10)).foregroundColor(AppTheme.statusDanger)
                    }
                }
            }
            Spacer()
            Text(reading.timestamp.timeDisplay)
                .font(.system(size: 11)).foregroundColor(AppTheme.textInactive)
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 12).fill(AppTheme.backgroundLight))
    }

    @ViewBuilder
    private func iconStatus(_ icon: String, ok: Bool) -> some View {
        Image(systemName: icon)
            .font(.system(size: 11))
            .foregroundColor(ok ? AppTheme.statusOk : AppTheme.statusDanger)
    }
}

// MARK: - Arrival Section
struct ArrivalSection: View {
    let plans: [TransportPlan]
    let onComplete: (TransportPlan) -> Void

    @State private var expandedPlanId: UUID? = nil
    @State private var completedChecks: Set<UUID> = []

    var body: some View {
        VStack(spacing: 16) {
            if plans.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "checkmark.seal").font(.system(size: 40)).foregroundColor(AppTheme.dividerStrong)
                    Text("No active transport plans").font(.system(size: 14)).foregroundColor(AppTheme.textInactive)
                }
                .padding(40)
            } else {
                ForEach(plans) { plan in
                    ArrivalCheckCard(
                        plan: plan,
                        isExpanded: expandedPlanId == plan.id,
                        isCompleted: completedChecks.contains(plan.id),
                        onExpand: {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                expandedPlanId = expandedPlanId == plan.id ? nil : plan.id
                            }
                        },
                        onComplete: {
                            completedChecks.insert(plan.id)
                            onComplete(plan)
                        }
                    )
                    .padding(.horizontal, 20)
                }
            }
        }
    }
}

struct ArrivalCheckCard: View {
    let plan: TransportPlan
    let isExpanded: Bool
    let isCompleted: Bool
    let onExpand: () -> Void
    let onComplete: () -> Void

    @State private var allBirdsPresent = false
    @State private var noVisibleInjuries = false
    @State private var waterGiven = false
    @State private var temperatureNormal = false
    @State private var documentationComplete = false

    var allChecked: Bool { allBirdsPresent && noVisibleInjuries && waterGiven && temperatureNormal && documentationComplete }

    var body: some View {
        VStack(spacing: 0) {
            Button(action: onExpand) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(plan.title)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(AppTheme.textPrimary)
                        Text("\(plan.totalBirds) birds · \(plan.status.rawValue)")
                            .font(.system(size: 12))
                            .foregroundColor(AppTheme.textInactive)
                    }
                    Spacer()
                    if isCompleted {
                        Image(systemName: "checkmark.seal.fill").foregroundColor(AppTheme.primary)
                    } else {
                        Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                            .font(.system(size: 12))
                            .foregroundColor(AppTheme.textInactive)
                    }
                }
                .padding(14)
            }
            .buttonStyle(.plain)

            if isExpanded && !isCompleted {
                VStack(spacing: 12) {
                    Divider()
                    Text("Arrival Checklist")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(AppTheme.textPrimary)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    ChecklistRow(label: "All birds present and accounted for", isChecked: $allBirdsPresent)
                    ChecklistRow(label: "No visible injuries or distress", isChecked: $noVisibleInjuries)
                    ChecklistRow(label: "Water provided immediately", isChecked: $waterGiven)
                    ChecklistRow(label: "Temperature within safe range", isChecked: $temperatureNormal)
                    ChecklistRow(label: "Transport documentation complete", isChecked: $documentationComplete)

                    Button("Complete Arrival Check") {
                        onComplete()
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(!allChecked)
                    .opacity(allChecked ? 1.0 : 0.5)
                }
                .padding(.horizontal, 14)
                .padding(.bottom, 14)
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(isCompleted ? AppTheme.statusOk.opacity(0.08) : AppTheme.card)
                .shadow(color: AppTheme.shadow, radius: 6)
        )
    }
}

struct ChecklistRow: View {
    let label: String
    @Binding var isChecked: Bool

    var body: some View {
        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                isChecked.toggle()
            }
        } label: {
            HStack(spacing: 10) {
                Image(systemName: isChecked ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20))
                    .foregroundColor(isChecked ? AppTheme.primary : AppTheme.dividerStrong)
                Text(label)
                    .font(.system(size: 13))
                    .foregroundColor(isChecked ? AppTheme.textInactive : AppTheme.textPrimary)
                    .strikethrough(isChecked, color: AppTheme.textInactive)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Create Trip from Calc View
struct CreateTripFromCalcView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var transportVM: TransportViewModel
    let result: LoadCalcResult
    let birdGroups: [BirdGroup]
    let onSave: (TransportPlan) -> Void

    @State private var title = ""
    @State private var selectedGroupNames: Set<String> = []
    @State private var scheduledDate = Date()
    @State private var routeStops: [RouteStop] = [
        RouteStop(name: "Departure Point", address: "", estimatedTime: "08:00"),
        RouteStop(name: "Arrival Point", address: "", estimatedTime: "")
    ]
    @State private var notes = ""

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    // Summary from calculator
                    HStack(spacing: 12) {
                        ResultMetricTile(value: "\(result.birdCount)", label: "Birds", icon: "bird.fill", color: AppTheme.primary)
                        ResultMetricTile(value: "\(result.containersNeeded)", label: "Containers", icon: "shippingbox.fill", color: AppTheme.technical)
                        ResultMetricTile(value: result.temperatureRisk.rawValue, label: "Temp Risk", icon: result.temperatureRisk.icon, color: result.temperatureRisk.color)
                    }
                    .padding(.horizontal, 20)

                    VStack(spacing: 14) {
                        FMTextField(title: "Trip Title *", text: $title, icon: "tag")

                        // Bird groups
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Bird Groups").font(.system(size: 13, weight: .semibold)).foregroundColor(AppTheme.textSecondary)
                            ForEach(birdGroups) { group in
                                Button {
                                    if selectedGroupNames.contains(group.name) {
                                        selectedGroupNames.remove(group.name)
                                    } else {
                                        selectedGroupNames.insert(group.name)
                                    }
                                } label: {
                                    HStack {
                                        Image(systemName: selectedGroupNames.contains(group.name) ? "checkmark.circle.fill" : "circle")
                                            .foregroundColor(selectedGroupNames.contains(group.name) ? AppTheme.primary : AppTheme.dividerStrong)
                                        Text(group.name).font(.system(size: 14)).foregroundColor(AppTheme.textPrimary)
                                        Spacer()
                                        Text("\(group.count) birds").font(.system(size: 12)).foregroundColor(AppTheme.textInactive)
                                    }
                                    .padding(.vertical, 4)
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        DatePicker("Scheduled Date", selection: $scheduledDate, displayedComponents: [.date, .hourAndMinute])
                            .tint(AppTheme.primary)

                        // Route stops
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Route Stops").font(.system(size: 13, weight: .semibold)).foregroundColor(AppTheme.textSecondary)
                            ForEach($routeStops) { $stop in
                                VStack(spacing: 6) {
                                    FMTextField(title: "Stop Name", text: $stop.name, icon: "mappin")
                                    FMTextField(title: "Address", text: $stop.address, icon: "building")
                                    FMTextField(title: "Est. Time (HH:MM)", text: $stop.estimatedTime, icon: "clock")
                                }
                                .padding(10)
                                .background(RoundedRectangle(cornerRadius: 12).fill(AppTheme.backgroundLight))
                            }
                            Button {
                                routeStops.append(RouteStop(name: "Stop \(routeStops.count + 1)", address: "", estimatedTime: ""))
                            } label: {
                                Label("Add Stop", systemImage: "plus.circle")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(AppTheme.primary)
                            }
                        }

                        FMTextField(title: "Notes", text: $notes, icon: "note.text")
                    }
                    .padding(16)
                    .background(RoundedRectangle(cornerRadius: 16).fill(AppTheme.card).shadow(color: AppTheme.shadow, radius: 6))
                    .padding(.horizontal, 20)

                    Button("Create Trip") {
                        savePlan()
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .padding(.horizontal, 20)
                    .disabled(title.isEmpty)

                    Spacer().frame(height: 40)
                }
                .padding(.top, 16)
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle("Create Trip")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }.foregroundColor(AppTheme.textInactive)
                }
            }
        }
    }

    private func savePlan() {
        let plan = TransportPlan(
            title: title,
            birdGroupNames: Array(selectedGroupNames),
            totalBirds: result.birdCount,
            containersNeeded: result.containersNeeded,
            containerCapacity: result.containerCapacity,
            travelTimeHours: result.travelHours,
            temperature: result.temperature,
            temperatureRisk: result.temperatureRisk,
            route: routeStops,
            scheduledDate: scheduledDate,
            status: .planned,
            notes: notes
        )
        onSave(plan)
    }
}
