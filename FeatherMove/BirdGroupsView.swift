import SwiftUI

// MARK: - Bird Groups View
struct BirdGroupsView: View {
    @EnvironmentObject var birdVM: BirdGroupViewModel
    @State private var showAddGroup = false
    @State private var showFilter = false
    @State private var showContainers = false
    @State private var selectedGroup: BirdGroup? = nil

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                // Search + filter bar
                HStack(spacing: 10) {
                    FMTextField(title: "Search groups...", text: $birdVM.searchText, icon: "magnifyingglass")
                    Button {
                        showFilter = true
                    } label: {
                        Image(systemName: birdVM.filterStatus != nil ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
                            .font(.system(size: 22))
                            .foregroundColor(birdVM.filterStatus != nil ? AppTheme.primary : AppTheme.textInactive)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)

                // Stats row
                HStack(spacing: 12) {
                    StatChip(value: "\(birdVM.totalBirds)", label: "Total Birds", color: AppTheme.primary)
                    StatChip(value: "\(birdVM.birdGroups.count)", label: "Groups", color: AppTheme.technical)
                    StatChip(value: "\(birdVM.coops.count)", label: "Coops", color: AppTheme.action)
                }
                .padding(.horizontal, 20)

                // Coops button
                Button {
                    showContainers = true
                } label: {
                    HStack {
                        Image(systemName: "house.fill")
                            .foregroundColor(AppTheme.action)
                        Text("Manage Coops & Housing")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(AppTheme.textPrimary)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12))
                            .foregroundColor(AppTheme.textInactive)
                    }
                    .padding(14)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(AppTheme.card)
                            .shadow(color: AppTheme.shadow, radius: 4)
                    )
                }
                .padding(.horizontal, 20)
                .buttonStyle(.plain)

                // Group list
                if birdVM.filteredGroups.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "bird")
                            .font(.system(size: 40))
                            .foregroundColor(AppTheme.dividerStrong)
                        Text("No bird groups yet")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(AppTheme.textInactive)
                        Text("Tap + Add Group to get started")
                            .font(.system(size: 13))
                            .foregroundColor(AppTheme.textInactive)
                    }
                    .padding(40)
                } else {
                    ForEach(birdVM.filteredGroups) { group in
                        BirdGroupCard(group: group) {
                            selectedGroup = group
                        } onDelete: {
                            birdVM.deleteGroup(group)
                        }
                        .padding(.horizontal, 20)
                    }
                }

                Spacer().frame(height: 100)
            }
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("Bird Groups")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showAddGroup = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(AppTheme.primary)
                }
            }
        }
        .sheet(isPresented: $showAddGroup) {
            AddGroupView { group in
                birdVM.addGroup(group)
            }
            .environmentObject(birdVM)
        }
        .sheet(item: $selectedGroup) { group in
            GroupDetailView(group: group) { updated in
                birdVM.updateGroup(updated)
            }
            .environmentObject(birdVM)
        }
        .sheet(isPresented: $showContainers) {
            NavigationView {
                ContainersView()
                    .environmentObject(birdVM)
            }
        }
        .confirmationDialog("Filter by Status", isPresented: $showFilter) {
            Button("All Groups") { birdVM.filterStatus = nil }
            Button("Healthy") { birdVM.filterStatus = .healthy }
            Button("At Risk") { birdVM.filterStatus = .atRisk }
            Button("Needs Attention") { birdVM.filterStatus = .needsAttention }
            Button("Cancel", role: .cancel) {}
        }
    }
}

// MARK: - Bird Group Card
struct BirdGroupCard: View {
    let group: BirdGroup
    let onTap: () -> Void
    let onDelete: () -> Void

    @State private var showDeleteAlert = false

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(AppTheme.primary.opacity(0.1))
                        .frame(width: 52, height: 52)
                    Text(group.birdType.icon)
                        .font(.system(size: 28))
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(group.name)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(AppTheme.textPrimary)
                        Spacer()
                        StatusBadge(text: group.status.rawValue, color: group.status.color)
                    }

                    HStack(spacing: 12) {
                        Label("\(group.count)", systemImage: "bird.fill")
                            .font(.system(size: 12))
                            .foregroundColor(AppTheme.textSecondary)
                        Label(group.age, systemImage: "calendar")
                            .font(.system(size: 12))
                            .foregroundColor(AppTheme.textSecondary)
                    }

                    HStack(spacing: 4) {
                        Image(systemName: "house.fill")
                            .font(.system(size: 10))
                            .foregroundColor(AppTheme.textInactive)
                        Text(group.coopName.isEmpty ? "No coop assigned" : group.coopName)
                            .font(.system(size: 11))
                            .foregroundColor(AppTheme.textInactive)
                    }
                }
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(AppTheme.card)
                    .shadow(color: AppTheme.shadow, radius: 6, x: 0, y: 2)
            )
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button {
                onTap()
            } label: {
                Label("Edit Group", systemImage: "pencil")
            }
            Button(role: .destructive) {
                showDeleteAlert = true
            } label: {
                Label("Delete Group", systemImage: "trash")
            }
        }
        .alert("Delete Group", isPresented: $showDeleteAlert) {
            Button("Delete", role: .destructive) { onDelete() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Are you sure you want to delete \(group.name)? This action cannot be undone.")
        }
    }
}

// MARK: - Group Detail / Edit View
struct GroupDetailView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var birdVM: BirdGroupViewModel
    let group: BirdGroup
    let onSave: (BirdGroup) -> Void

    @State private var name: String = ""
    @State private var birdType: BirdType = .chicken
    @State private var count: String = ""
    @State private var age: String = ""
    @State private var coopName: String = ""
    @State private var status: BirdStatus = .healthy
    @State private var notes: String = ""

    init(group: BirdGroup, onSave: @escaping (BirdGroup) -> Void) {
        self.group = group
        self.onSave = onSave
        _name = State(initialValue: group.name)
        _birdType = State(initialValue: group.birdType)
        _count = State(initialValue: "\(group.count)")
        _age = State(initialValue: group.age)
        _coopName = State(initialValue: group.coopName)
        _status = State(initialValue: group.status)
        _notes = State(initialValue: group.notes)
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    GroupFormContent(
                        name: $name, birdType: $birdType, count: $count,
                        age: $age, coopName: $coopName, status: $status,
                        notes: $notes, coopOptions: birdVM.coops.map { $0.name }
                    )
                    .padding(.horizontal, 20)
                    .padding(.top, 16)

                    Button("Save Changes") {
                        saveGroup()
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .padding(.horizontal, 20)
                    .disabled(name.isEmpty)

                    Spacer().frame(height: 40)
                }
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle("Edit Group")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(AppTheme.textInactive)
                }
            }
        }
    }

    private func saveGroup() {
        var updated = group
        updated.name = name
        updated.birdType = birdType
        updated.count = Int(count) ?? group.count
        updated.age = age
        updated.coopName = coopName
        updated.status = status
        updated.notes = notes
        onSave(updated)
        dismiss()
    }
}

// MARK: - Add Group View
struct AddGroupView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var birdVM: BirdGroupViewModel
    let onSave: (BirdGroup) -> Void

    @State private var name: String = ""
    @State private var birdType: BirdType = .chicken
    @State private var count: String = ""
    @State private var age: String = ""
    @State private var coopName: String = ""
    @State private var status: BirdStatus = .healthy
    @State private var notes: String = ""
    @State private var showSavedFeedback = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    GroupFormContent(
                        name: $name, birdType: $birdType, count: $count,
                        age: $age, coopName: $coopName, status: $status,
                        notes: $notes, coopOptions: birdVM.coops.map { $0.name }
                    )
                    .padding(.horizontal, 20)
                    .padding(.top, 16)

                    Button("Save Group") {
                        saveGroup()
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .padding(.horizontal, 20)
                    .disabled(name.isEmpty || count.isEmpty)

                    Spacer().frame(height: 40)
                }
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle("Add Group")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(AppTheme.textInactive)
                }
            }
            .overlay(
                SaveFeedbackOverlay(isVisible: $showSavedFeedback)
            )
        }
    }

    private func saveGroup() {
        let group = BirdGroup(
            name: name,
            birdType: birdType,
            count: Int(count) ?? 0,
            age: age,
            coopName: coopName,
            status: status,
            notes: notes
        )
        onSave(group)
        showSavedFeedback = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            dismiss()
        }
    }
}

// MARK: - Group Form Content
struct GroupFormContent: View {
    @Binding var name: String
    @Binding var birdType: BirdType
    @Binding var count: String
    @Binding var age: String
    @Binding var coopName: String
    @Binding var status: BirdStatus
    @Binding var notes: String
    let coopOptions: [String]

    var body: some View {
        VStack(spacing: 16) {
            // Bird type picker
            VStack(alignment: .leading, spacing: 8) {
                Text("Bird Type").font(.system(size: 13, weight: .semibold)).foregroundColor(AppTheme.textSecondary)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(BirdType.allCases) { type in
                            BirdTypeCell(type: type, isSelected: birdType == type) {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { birdType = type }
                            }
                        }
                    }
                }
            }

            FMTextField(title: "Group Name *", text: $name, icon: "tag")
            FMTextField(title: "Count (number of birds) *", text: $count, icon: "number", keyboardType: .numberPad)
            FMTextField(title: "Age (e.g. 8 weeks)", text: $age, icon: "calendar")

            // Coop picker
            VStack(alignment: .leading, spacing: 8) {
                Text("Coop / Housing").font(.system(size: 13, weight: .semibold)).foregroundColor(AppTheme.textSecondary)
                if coopOptions.isEmpty {
                    FMTextField(title: "Coop name", text: $coopName, icon: "house")
                } else {
                    Menu {
                        Button("No Coop") { coopName = "" }
                        ForEach(coopOptions, id: \.self) { opt in
                            Button(opt) { coopName = opt }
                        }
                    } label: {
                        HStack {
                            Image(systemName: "house").foregroundColor(AppTheme.primary)
                            Text(coopName.isEmpty ? "Select coop" : coopName)
                                .foregroundColor(coopName.isEmpty ? AppTheme.textInactive : AppTheme.textPrimary)
                            Spacer()
                            Image(systemName: "chevron.down").foregroundColor(AppTheme.textInactive)
                        }
                        .font(.system(size: 15))
                        .padding(14)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(AppTheme.backgroundLight)
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(AppTheme.divider, lineWidth: 1.5))
                        )
                    }
                }
            }

            // Status picker
            VStack(alignment: .leading, spacing: 8) {
                Text("Status").font(.system(size: 13, weight: .semibold)).foregroundColor(AppTheme.textSecondary)
                HStack(spacing: 8) {
                    ForEach(BirdStatus.allCases) { s in
                        BirdStatusCell(status: s, isSelected: status == s) {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { status = s }
                        }
                    }
                }
            }

            // Notes
            VStack(alignment: .leading, spacing: 8) {
                Text("Notes").font(.system(size: 13, weight: .semibold)).foregroundColor(AppTheme.textSecondary)
                ZStack(alignment: .topLeading) {
                    TextEditor(text: $notes)
                        .frame(minHeight: 80)
                        .padding(10)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(AppTheme.backgroundLight)
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(AppTheme.divider, lineWidth: 1.5))
                        )
                    if notes.isEmpty {
                        Text("Add any notes about this group...")
                            .font(.system(size: 14))
                            .foregroundColor(AppTheme.textInactive)
                            .padding(.horizontal, 14)
                            .padding(.top, 18)
                            .allowsHitTesting(false)
                    }
                }
            }
        }
    }
}

// MARK: - Save Feedback Overlay
struct SaveFeedbackOverlay: View {
    @Binding var isVisible: Bool

    var body: some View {
        if isVisible {
            VStack(spacing: 10) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 36))
                    .foregroundColor(.white)
                Text("Saved!")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
            }
            .padding(24)
            .background(RoundedRectangle(cornerRadius: 20).fill(AppTheme.primary))
            .shadow(color: AppTheme.greenGlow, radius: 16)
            .transition(.scale.combined(with: .opacity))
            .animation(.spring(response: 0.4, dampingFraction: 0.7), value: isVisible)
        }
    }
}

// MARK: - Stat Chip
struct StatChip: View {
    let value: String
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundColor(color)
            Text(label)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(AppTheme.textInactive)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(AppTheme.card)
                .shadow(color: AppTheme.shadow, radius: 4)
        )
    }
}

// MARK: - Bird Type Cell (extracted to fix type-check timeout)
struct BirdTypeCell: View {
    let type: BirdType
    let isSelected: Bool
    let onTap: () -> Void
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                Text(type.icon).font(.system(size: 24))
                Text(type.rawValue)
                    .font(.system(size: 11, weight: isSelected ? .bold : .regular))
                    .foregroundColor(isSelected ? AppTheme.primary : AppTheme.textInactive)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? AppTheme.primary.opacity(0.12) : AppTheme.backgroundLight)
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(isSelected ? AppTheme.primary : Color.clear, lineWidth: 1.5))
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Bird Status Cell (extracted to fix type-check timeout)
struct BirdStatusCell: View {
    let status: BirdStatus
    let isSelected: Bool
    let onTap: () -> Void
    var body: some View {
        Button(action: onTap) {
            Text(status.rawValue)
                .font(.system(size: 12, weight: isSelected ? .bold : .regular))
                .foregroundColor(isSelected ? status.color : AppTheme.textInactive)
                .padding(.horizontal, 12).padding(.vertical, 8)
                .background(
                    Capsule().fill(isSelected ? status.color.opacity(0.15) : AppTheme.backgroundLight)
                        .overlay(Capsule().stroke(isSelected ? status.color : Color.clear, lineWidth: 1.5))
                )
        }
        .buttonStyle(.plain)
    }
}
