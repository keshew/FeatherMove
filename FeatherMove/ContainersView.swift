import SwiftUI

// MARK: - Containers / Coops View
struct ContainersView: View {
    @EnvironmentObject var birdVM: BirdGroupViewModel
    @State private var showAddCoop = false
    @State private var editingCoop: Coop? = nil

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                // Summary
                HStack(spacing: 12) {
                    let totalCapacity = birdVM.coops.reduce(0) { $0 + $1.capacity }
                    let totalOccupied = birdVM.coops.reduce(0) { $0 + $1.occupied }
                    StatChip(value: "\(birdVM.coops.count)", label: "Coops", color: AppTheme.action)
                    StatChip(value: "\(totalCapacity)", label: "Capacity", color: AppTheme.technical)
                    StatChip(value: "\(totalOccupied)", label: "Occupied", color: AppTheme.primary)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)

                if birdVM.coops.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "house").font(.system(size: 40)).foregroundColor(AppTheme.dividerStrong)
                        Text("No coops added yet").font(.system(size: 16, weight: .medium)).foregroundColor(AppTheme.textInactive)
                    }
                    .padding(40)
                } else {
                    ForEach(birdVM.coops) { coop in
                        CoopCard(coop: coop) {
                            editingCoop = coop
                        } onDelete: {
                            birdVM.deleteCoop(coop)
                        }
                        .padding(.horizontal, 20)
                    }
                }

                Spacer().frame(height: 100)
            }
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("Coops & Housing")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showAddCoop = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(AppTheme.primary)
                }
            }
        }
        .sheet(isPresented: $showAddCoop) {
            AddCoopView { coop in
                birdVM.addCoop(coop)
            }
        }
        .sheet(item: $editingCoop) { coop in
            EditCoopView(coop: coop) { updated in
                birdVM.updateCoop(updated)
            }
        }
    }
}

// MARK: - Coop Card
struct CoopCard: View {
    let coop: Coop
    let onEdit: () -> Void
    let onDelete: () -> Void

    @State private var showDeleteAlert = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(AppTheme.action.opacity(0.12))
                        .frame(width: 44, height: 44)
                    Image(systemName: "house.fill")
                        .font(.system(size: 20))
                        .foregroundColor(AppTheme.action)
                }
                VStack(alignment: .leading, spacing: 3) {
                    Text(coop.name)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(AppTheme.textPrimary)
                    if !coop.location.isEmpty {
                        Text(coop.location)
                            .font(.system(size: 12))
                            .foregroundColor(AppTheme.textInactive)
                    }
                }
                Spacer()
                StatusBadge(text: coop.condition.rawValue, color: coop.condition.color)
            }

            // Occupancy bar
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("Occupancy")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(AppTheme.textInactive)
                    Spacer()
                    Text("\(coop.occupied) / \(coop.capacity)")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(AppTheme.textPrimary)
                }
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(AppTheme.divider).frame(height: 8)
                        Capsule()
                            .fill(occupancyColor)
                            .frame(width: geo.size.width * CGFloat(coop.occupancyPercent), height: 8)
                    }
                }
                .frame(height: 8)
            }

            if !coop.notes.isEmpty {
                Text(coop.notes)
                    .font(.system(size: 12))
                    .foregroundColor(AppTheme.textSecondary)
                    .lineLimit(2)
            }

            HStack(spacing: 8) {
                Button {
                    onEdit()
                } label: {
                    Label("Edit", systemImage: "pencil")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(AppTheme.technical)
                }
                .buttonStyle(IconButtonStyle(color: AppTheme.technical))

                Spacer()

                Button {
                    showDeleteAlert = true
                } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 14))
                        .foregroundColor(AppTheme.statusDanger)
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(AppTheme.card)
                .shadow(color: AppTheme.shadow, radius: 6, x: 0, y: 2)
        )
        .alert("Delete Coop", isPresented: $showDeleteAlert) {
            Button("Delete", role: .destructive) { onDelete() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Delete \(coop.name)? Bird groups assigned here will lose their coop.")
        }
    }

    private var occupancyColor: Color {
        let pct = coop.occupancyPercent
        if pct > 0.9 { return AppTheme.statusDanger }
        if pct > 0.7 { return AppTheme.statusRisk }
        return AppTheme.statusOk
    }
}

// MARK: - Add / Edit Coop Views
struct AddCoopView: View {
    @Environment(\.dismiss) var dismiss
    let onSave: (Coop) -> Void

    @State private var name = ""
    @State private var capacity = ""
    @State private var occupied = ""
    @State private var condition: CoopCondition = .good
    @State private var location = ""
    @State private var notes = ""
    @State private var showFeedback = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    CoopFormContent(name: $name, capacity: $capacity, occupied: $occupied,
                                    condition: $condition, location: $location, notes: $notes)
                    .padding(.horizontal, 20)
                    .padding(.top, 16)

                    Button("Save Coop") {
                        let coop = Coop(name: name, capacity: Int(capacity) ?? 0,
                                        occupied: Int(occupied) ?? 0, condition: condition,
                                        location: location, notes: notes)
                        onSave(coop)
                        showFeedback = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { dismiss() }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .padding(.horizontal, 20)
                    .disabled(name.isEmpty)

                    Spacer().frame(height: 40)
                }
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle("Add Coop")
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

struct EditCoopView: View {
    @Environment(\.dismiss) var dismiss
    let coop: Coop
    let onSave: (Coop) -> Void

    @State private var name: String
    @State private var capacity: String
    @State private var occupied: String
    @State private var condition: CoopCondition
    @State private var location: String
    @State private var notes: String

    init(coop: Coop, onSave: @escaping (Coop) -> Void) {
        self.coop = coop
        self.onSave = onSave
        _name = State(initialValue: coop.name)
        _capacity = State(initialValue: "\(coop.capacity)")
        _occupied = State(initialValue: "\(coop.occupied)")
        _condition = State(initialValue: coop.condition)
        _location = State(initialValue: coop.location)
        _notes = State(initialValue: coop.notes)
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    CoopFormContent(name: $name, capacity: $capacity, occupied: $occupied,
                                    condition: $condition, location: $location, notes: $notes)
                    .padding(.horizontal, 20)
                    .padding(.top, 16)

                    Button("Save Changes") {
                        var updated = coop
                        updated.name = name
                        updated.capacity = Int(capacity) ?? coop.capacity
                        updated.occupied = Int(occupied) ?? coop.occupied
                        updated.condition = condition
                        updated.location = location
                        updated.notes = notes
                        onSave(updated)
                        dismiss()
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .padding(.horizontal, 20)
                    .disabled(name.isEmpty)

                    Spacer().frame(height: 40)
                }
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle("Edit Coop")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }.foregroundColor(AppTheme.textInactive)
                }
            }
        }
    }
}

struct CoopFormContent: View {
    @Binding var name: String
    @Binding var capacity: String
    @Binding var occupied: String
    @Binding var condition: CoopCondition
    @Binding var location: String
    @Binding var notes: String

    var body: some View {
        VStack(spacing: 14) {
            FMTextField(title: "Coop Name *", text: $name, icon: "house")
            FMTextField(title: "Capacity (max birds)", text: $capacity, icon: "person.3", keyboardType: .numberPad)
            FMTextField(title: "Currently Occupied", text: $occupied, icon: "bird", keyboardType: .numberPad)
            FMTextField(title: "Location", text: $location, icon: "mappin")

            VStack(alignment: .leading, spacing: 8) {
                Text("Condition").font(.system(size: 13, weight: .semibold)).foregroundColor(AppTheme.textSecondary)
                HStack(spacing: 8) {
                    ForEach(CoopCondition.allCases) { c in
                        CoopConditionCell(condition: c, isSelected: condition == c) {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { condition = c }
                        }
                    }
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Notes").font(.system(size: 13, weight: .semibold)).foregroundColor(AppTheme.textSecondary)
                ZStack(alignment: .topLeading) {
                    TextEditor(text: $notes)
                        .frame(minHeight: 70)
                        .padding(10)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(AppTheme.backgroundLight)
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(AppTheme.divider, lineWidth: 1.5))
                        )
                    if notes.isEmpty {
                        Text("Notes about this coop...")
                            .font(.system(size: 14)).foregroundColor(AppTheme.textInactive)
                            .padding(.horizontal, 14).padding(.top, 18)
                            .allowsHitTesting(false)
                    }
                }
            }
        }
    }
}

// MARK: - Coop Condition Cell (extracted to fix type-check timeout)
struct CoopConditionCell: View {
    let condition: CoopCondition
    let isSelected: Bool
    let onTap: () -> Void
    var body: some View {
        Button(action: onTap) {
            Text(condition.rawValue)
                .font(.system(size: 11, weight: isSelected ? .bold : .regular))
                .foregroundColor(isSelected ? condition.color : AppTheme.textInactive)
                .padding(.horizontal, 10).padding(.vertical, 7)
                .background(
                    Capsule().fill(isSelected ? condition.color.opacity(0.15) : AppTheme.backgroundLight)
                        .overlay(Capsule().stroke(isSelected ? condition.color : Color.clear, lineWidth: 1.5))
                )
        }
        .buttonStyle(.plain)
    }
}
