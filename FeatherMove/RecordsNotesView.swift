import SwiftUI

// MARK: - Add Record View
struct AddRecordView: View {
    @Environment(\.dismiss) var dismiss
    let birdGroups: [BirdGroup]
    let onSave: (BirdRecord) -> Void

    @State private var selectedGroupName = ""
    @State private var value = ""
    @State private var category: RecordCategory = .health
    @State private var notes = ""
    @State private var date = Date()
    @State private var showFeedback = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    VStack(spacing: 14) {
                        // Bird group picker
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Bird Group *").font(.system(size: 13, weight: .semibold)).foregroundColor(AppTheme.textSecondary)
                            if birdGroups.isEmpty {
                                FMTextField(title: "Group name", text: $selectedGroupName, icon: "bird")
                            } else {
                                Menu {
                                    ForEach(birdGroups) { group in
                                        Button(group.name) { selectedGroupName = group.name }
                                    }
                                } label: {
                                    HStack {
                                        Image(systemName: "bird.fill").foregroundColor(AppTheme.primary)
                                        Text(selectedGroupName.isEmpty ? "Select group" : selectedGroupName)
                                            .foregroundColor(selectedGroupName.isEmpty ? AppTheme.textInactive : AppTheme.textPrimary)
                                        Spacer()
                                        Image(systemName: "chevron.down").foregroundColor(AppTheme.textInactive)
                                    }
                                    .font(.system(size: 15))
                                    .padding(14)
                                    .background(RoundedRectangle(cornerRadius: 12).fill(AppTheme.backgroundLight)
                                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(AppTheme.divider, lineWidth: 1.5)))
                                }
                            }
                        }

                        DatePicker("Date", selection: $date, displayedComponents: [.date, .hourAndMinute])
                            .tint(AppTheme.primary)

                        FMTextField(title: "Value *", text: $value, icon: "number")

                        // Category
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Category").font(.system(size: 13, weight: .semibold)).foregroundColor(AppTheme.textSecondary)
                            RecordCategoryGrid(selection: $category)
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Notes").font(.system(size: 13, weight: .semibold)).foregroundColor(AppTheme.textSecondary)
                            ZStack(alignment: .topLeading) {
                                TextEditor(text: $notes)
                                    .frame(minHeight: 70)
                                    .padding(10)
                                    .background(RoundedRectangle(cornerRadius: 12).fill(AppTheme.backgroundLight)
                                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(AppTheme.divider, lineWidth: 1.5)))
                                if notes.isEmpty {
                                    Text("Additional notes...")
                                        .font(.system(size: 14)).foregroundColor(AppTheme.textInactive)
                                        .padding(.horizontal, 14).padding(.top, 18).allowsHitTesting(false)
                                }
                            }
                        }
                    }
                    .padding(16)
                    .background(RoundedRectangle(cornerRadius: 16).fill(AppTheme.card).shadow(color: AppTheme.shadow, radius: 6))
                    .padding(.horizontal, 20)
                    .padding(.top, 16)

                    Button("Save Record") {
                        saveRecord()
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .padding(.horizontal, 20)
                    .disabled(selectedGroupName.isEmpty || value.isEmpty)

                    Spacer().frame(height: 40)
                }
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle("Add Record")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }.foregroundColor(AppTheme.textInactive)
                }
            }
            .overlay(SaveFeedbackOverlay(isVisible: $showFeedback))
        }
    }

    private func saveRecord() {
        let record = BirdRecord(
            birdGroupName: selectedGroupName,
            date: date,
            value: value,
            category: category,
            notes: notes
        )
        onSave(record)
        showFeedback = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { dismiss() }
    }
}

// MARK: - Notes & Photos View
struct NotesPhotosView: View {
    @EnvironmentObject var expenseVM: ExpenseViewModel
    @EnvironmentObject var birdVM: BirdGroupViewModel
    @State private var showAddNote = false
    @State private var editingNote: FMNote? = nil

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                if expenseVM.notes.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "note.text")
                            .font(.system(size: 40)).foregroundColor(AppTheme.dividerStrong)
                        Text("No notes yet")
                            .font(.system(size: 16, weight: .medium)).foregroundColor(AppTheme.textInactive)
                        Text("Add notes and observations about your flock")
                            .font(.system(size: 13)).foregroundColor(AppTheme.textInactive)
                            .multilineTextAlignment(.center)
                    }
                    .padding(40)
                } else {
                    ForEach(expenseVM.notes) { note in
                        NoteCard(note: note, onEdit: {
                            editingNote = note
                        }, onDelete: {
                            expenseVM.deleteNote(note)
                        })
                        .padding(.horizontal, 20)
                    }
                }

                Spacer().frame(height: 100)
            }
            .padding(.top, 16)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("Notes & Observations")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showAddNote = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 20)).foregroundColor(AppTheme.primary)
                }
            }
        }
        .sheet(isPresented: $showAddNote) {
            AddNoteView(birdGroups: birdVM.birdGroups) { note in
                expenseVM.addNote(note)
            }
        }
        .sheet(item: $editingNote) { note in
            EditNoteView(note: note) { updated in
                expenseVM.updateNote(updated)
            }
        }
    }
}

// MARK: - Note Card
struct NoteCard: View {
    let note: FMNote
    let onEdit: () -> Void
    let onDelete: () -> Void
    @State private var showDeleteAlert = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(note.title)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(AppTheme.textPrimary)
                Spacer()
                Text(note.updatedAt.shortDisplay)
                    .font(.system(size: 11))
                    .foregroundColor(AppTheme.textInactive)
            }

            if let group = note.birdGroupName {
                Label(group, systemImage: "bird.fill")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(AppTheme.primary)
            }

            Text(note.content)
                .font(.system(size: 13))
                .foregroundColor(AppTheme.textSecondary)
                .lineLimit(4)
                .lineSpacing(3)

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
                    Image(systemName: "trash").font(.system(size: 13)).foregroundColor(AppTheme.statusDanger)
                }
            }
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 16).fill(AppTheme.card).shadow(color: AppTheme.shadow, radius: 6))
        .alert("Delete Note", isPresented: $showDeleteAlert) {
            Button("Delete", role: .destructive) { onDelete() }
            Button("Cancel", role: .cancel) {}
        }
    }
}

// MARK: - Add Note View
struct AddNoteView: View {
    @Environment(\.dismiss) var dismiss
    let birdGroups: [BirdGroup]
    let onSave: (FMNote) -> Void

    @State private var title = ""
    @State private var content = ""
    @State private var groupName = ""
    @State private var showFeedback = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 14) {
                    FMTextField(title: "Note Title *", text: $title, icon: "note.text")

                    if !birdGroups.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Attach to Group (optional)").font(.system(size: 13, weight: .semibold)).foregroundColor(AppTheme.textSecondary)
                            Menu {
                                Button("No Group") { groupName = "" }
                                ForEach(birdGroups) { g in
                                    Button(g.name) { groupName = g.name }
                                }
                            } label: {
                                HStack {
                                    Image(systemName: "bird.fill").foregroundColor(AppTheme.primary)
                                    Text(groupName.isEmpty ? "Select group..." : groupName)
                                        .foregroundColor(groupName.isEmpty ? AppTheme.textInactive : AppTheme.textPrimary)
                                    Spacer()
                                    Image(systemName: "chevron.down").foregroundColor(AppTheme.textInactive)
                                }
                                .font(.system(size: 15))
                                .padding(14)
                                .background(RoundedRectangle(cornerRadius: 12).fill(AppTheme.backgroundLight)
                                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(AppTheme.divider, lineWidth: 1.5)))
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Note Content *").font(.system(size: 13, weight: .semibold)).foregroundColor(AppTheme.textSecondary)
                        ZStack(alignment: .topLeading) {
                            TextEditor(text: $content)
                                .frame(minHeight: 150)
                                .padding(10)
                                .background(RoundedRectangle(cornerRadius: 12).fill(AppTheme.backgroundLight)
                                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(AppTheme.divider, lineWidth: 1.5)))
                            if content.isEmpty {
                                Text("Write your observation or note here...")
                                    .font(.system(size: 14)).foregroundColor(AppTheme.textInactive)
                                    .padding(.horizontal, 14).padding(.top, 18).allowsHitTesting(false)
                            }
                        }
                    }

                    Button("Add Note") {
                        let note = FMNote(title: title, content: content, birdGroupName: groupName.isEmpty ? nil : groupName)
                        onSave(note)
                        showFeedback = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { dismiss() }
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(title.isEmpty || content.isEmpty)

                    Spacer().frame(height: 40)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle("Add Note")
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

// MARK: - Edit Note View
struct EditNoteView: View {
    @Environment(\.dismiss) var dismiss
    let note: FMNote
    let onSave: (FMNote) -> Void

    @State private var title: String
    @State private var content: String

    init(note: FMNote, onSave: @escaping (FMNote) -> Void) {
        self.note = note
        self.onSave = onSave
        _title = State(initialValue: note.title)
        _content = State(initialValue: note.content)
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 14) {
                    FMTextField(title: "Note Title", text: $title, icon: "note.text")
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Content").font(.system(size: 13, weight: .semibold)).foregroundColor(AppTheme.textSecondary)
                        TextEditor(text: $content)
                            .frame(minHeight: 150)
                            .padding(10)
                            .background(RoundedRectangle(cornerRadius: 12).fill(AppTheme.backgroundLight)
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(AppTheme.divider, lineWidth: 1.5)))
                    }
                    Button("Save Changes") {
                        var updated = note
                        updated.title = title
                        updated.content = content
                        onSave(updated)
                        dismiss()
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .disabled(title.isEmpty || content.isEmpty)

                    Spacer().frame(height: 40)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle("Edit Note")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }.foregroundColor(AppTheme.textInactive)
                }
            }
        }
    }
}

// MARK: - Record Category Grid (extracted to fix type-check timeout)
struct RecordCategoryGrid: View {
    @Binding var selection: RecordCategory
    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
            ForEach(RecordCategory.allCases) { cat in
                RecordCategoryCell(cat: cat, isSelected: selection == cat) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { selection = cat }
                }
            }
        }
    }
}

struct RecordCategoryCell: View {
    let cat: RecordCategory
    let isSelected: Bool
    let onTap: () -> Void
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                Image(systemName: cat.icon).font(.system(size: 16))
                    .foregroundColor(isSelected ? cat.color : AppTheme.textInactive)
                Text(cat.rawValue).font(.system(size: 10, weight: isSelected ? .bold : .regular))
                    .foregroundColor(isSelected ? cat.color : AppTheme.textInactive)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(8)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(isSelected ? cat.color.opacity(0.12) : AppTheme.backgroundLight)
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(isSelected ? cat.color : Color.clear, lineWidth: 1.5))
            )
        }
        .buttonStyle(.plain)
    }
}
