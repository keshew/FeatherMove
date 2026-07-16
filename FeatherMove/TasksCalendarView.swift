import SwiftUI

// MARK: - Tasks & Calendar View
struct TasksCalendarView: View {
    @EnvironmentObject var taskVM: TaskAlertViewModel
    @State private var viewMode: TaskViewMode = .list
    @State private var showAddTask = false

    enum TaskViewMode: String, CaseIterable {
        case list = "Tasks"
        case calendar = "Calendar"
    }

    var body: some View {
        VStack(spacing: 0) {
            // Mode switcher
            Picker("View", selection: $viewMode) {
                ForEach(TaskViewMode.allCases, id: \.self) { mode in
                    Text(mode.rawValue).tag(mode)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 8)

            if viewMode == .list {
                TaskListSection()
                    .environmentObject(taskVM)
            } else {
                CalendarSection()
                    .environmentObject(taskVM)
            }
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("Tasks & Calendar")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showAddTask = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(AppTheme.primary)
                }
            }
        }
        .sheet(isPresented: $showAddTask) {
            AddTaskView { task in
                taskVM.addTask(task)
            }
        }
    }
}

// MARK: - Task List Section
struct TaskListSection: View {
    @EnvironmentObject var taskVM: TaskAlertViewModel
    @State private var showCompleted = false
    @State private var showAddTask = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                // Stats
                HStack(spacing: 12) {
                    StatChip(value: "\(taskVM.pendingTasks.count)", label: "Pending", color: AppTheme.action)
                    StatChip(value: "\(taskVM.todayTasks.filter { !$0.isCompleted }.count)", label: "Today", color: AppTheme.technical)
                    StatChip(value: "\(taskVM.completedTasks.count)", label: "Done", color: AppTheme.primary)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)

                // Pending tasks
                VStack(spacing: 10) {
                    SectionHeader(title: "Pending Tasks")
                        .padding(.horizontal, 20)

                    if taskVM.pendingTasks.isEmpty {
                        HStack {
                            Image(systemName: "checkmark.circle.fill").foregroundColor(AppTheme.primary)
                            Text("All tasks complete!").font(.system(size: 14)).foregroundColor(AppTheme.textSecondary)
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity)
                        .background(RoundedRectangle(cornerRadius: 14).fill(AppTheme.backgroundLight))
                        .padding(.horizontal, 20)
                    } else {
                        ForEach(taskVM.pendingTasks) { task in
                            FullTaskRow(task: task,
                                        onToggle: { taskVM.toggleTask(task) },
                                        onDelete: { taskVM.deleteTask(task) })
                            .padding(.horizontal, 20)
                        }
                    }
                }

                // Completed tasks toggle
                if !taskVM.completedTasks.isEmpty {
                    Button {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                            showCompleted.toggle()
                        }
                    } label: {
                        HStack {
                            Text("Completed (\(taskVM.completedTasks.count))")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(AppTheme.textInactive)
                            Spacer()
                            Image(systemName: showCompleted ? "chevron.up" : "chevron.down")
                                .font(.system(size: 12))
                                .foregroundColor(AppTheme.textInactive)
                        }
                        .padding(.horizontal, 20)
                    }
                    .buttonStyle(.plain)

                    if showCompleted {
                        ForEach(taskVM.completedTasks) { task in
                            FullTaskRow(task: task,
                                        onToggle: { taskVM.toggleTask(task) },
                                        onDelete: { taskVM.deleteTask(task) })
                            .padding(.horizontal, 20)
                        }
                    }
                }

                Spacer().frame(height: 100)
            }
        }
    }
}

// MARK: - Full Task Row
struct FullTaskRow: View {
    let task: TaskItem
    let onToggle: () -> Void
    let onDelete: () -> Void
    @State private var showDeleteAlert = false

    var body: some View {
        HStack(spacing: 12) {
            Button(action: onToggle) {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22))
                    .foregroundColor(task.isCompleted ? AppTheme.primary : AppTheme.dividerStrong)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(task.isCompleted ? AppTheme.textInactive : AppTheme.textPrimary)
                    .strikethrough(task.isCompleted, color: AppTheme.textInactive)

                HStack(spacing: 8) {
                    HStack(spacing: 3) {
                        Image(systemName: task.category.icon).font(.system(size: 10))
                        Text(task.category.rawValue).font(.system(size: 10))
                    }
                    .foregroundColor(AppTheme.textInactive)

                    if let group = task.birdGroupName {
                        Text("·").foregroundColor(AppTheme.textInactive)
                        Text(group).font(.system(size: 10)).foregroundColor(AppTheme.textSecondary)
                    }

                    Text("·").foregroundColor(AppTheme.textInactive)
                    Text(task.dueDate.shortDisplay).font(.system(size: 10)).foregroundColor(AppTheme.textInactive)
                }
            }

            Spacer()

            StatusBadge(text: task.priority.rawValue, color: task.priority.color)

            Button {
                showDeleteAlert = true
            } label: {
                Image(systemName: "trash")
                    .font(.system(size: 13))
                    .foregroundColor(AppTheme.textInactive)
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(AppTheme.card)
                .shadow(color: AppTheme.shadow, radius: 4)
        )
        .alert("Delete Task", isPresented: $showDeleteAlert) {
            Button("Delete", role: .destructive) { onDelete() }
            Button("Cancel", role: .cancel) {}
        }
    }
}

// MARK: - Add Task View
struct AddTaskView: View {
    @Environment(\.dismiss) var dismiss
    let onSave: (TaskItem) -> Void

    @State private var title = ""
    @State private var description = ""
    @State private var category: TaskCategory = .other
    @State private var priority: TaskPriority = .medium
    @State private var dueDate = Date()
    @State private var birdGroupName = ""
    @State private var showFeedback = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    VStack(spacing: 14) {
                        FMTextField(title: "Task Title *", text: $title, icon: "checkmark.circle")

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Description").font(.system(size: 13, weight: .semibold)).foregroundColor(AppTheme.textSecondary)
                            ZStack(alignment: .topLeading) {
                                TextEditor(text: $description)
                                    .frame(minHeight: 70)
                                    .padding(10)
                                    .background(RoundedRectangle(cornerRadius: 12).fill(AppTheme.backgroundLight)
                                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(AppTheme.divider, lineWidth: 1.5)))
                                if description.isEmpty {
                                    Text("Optional description...")
                                        .font(.system(size: 14)).foregroundColor(AppTheme.textInactive)
                                        .padding(.horizontal, 14).padding(.top, 18).allowsHitTesting(false)
                                }
                            }
                        }

                        // Category picker
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Category").font(.system(size: 13, weight: .semibold)).foregroundColor(AppTheme.textSecondary)
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                                ForEach(TaskCategory.allCases) { cat in
                                    Button {
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { category = cat }
                                    } label: {
                                        VStack(spacing: 4) {
                                            Image(systemName: cat.icon).font(.system(size: 16))
                                                .foregroundColor(category == cat ? AppTheme.primary : AppTheme.textInactive)
                                            Text(cat.rawValue).font(.system(size: 10, weight: category == cat ? .bold : .regular))
                                                .foregroundColor(category == cat ? AppTheme.primary : AppTheme.textInactive)
                                                .multilineTextAlignment(.center)
                                        }
                                        .frame(maxWidth: .infinity)
                                        .padding(8)
                                        .background(RoundedRectangle(cornerRadius: 10)
                                            .fill(category == cat ? AppTheme.primary.opacity(0.12) : AppTheme.backgroundLight)
                                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(category == cat ? AppTheme.primary : Color.clear, lineWidth: 1.5))
                                        )
                                    }.buttonStyle(.plain)
                                }
                            }
                        }

                        // Priority
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Priority").font(.system(size: 13, weight: .semibold)).foregroundColor(AppTheme.textSecondary)
                            HStack(spacing: 8) {
                                ForEach(TaskPriority.allCases) { p in
                                    Button {
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { priority = p }
                                    } label: {
                                        Text(p.rawValue)
                                            .font(.system(size: 12, weight: priority == p ? .bold : .semibold))
                                            .foregroundColor(priority == p ? .white : AppTheme.textInactive)
                                            .padding(.horizontal, 14).padding(.vertical, 8)
                                            .background(Capsule().fill(priority == p ? p.color : AppTheme.backgroundLight))
                                    }.buttonStyle(.plain)
                                }
                            }
                        }

                        DatePicker("Due Date", selection: $dueDate, displayedComponents: [.date, .hourAndMinute])
                            .tint(AppTheme.primary)

                        FMTextField(title: "Bird Group (optional)", text: $birdGroupName, icon: "bird")
                    }
                    .padding(16)
                    .background(RoundedRectangle(cornerRadius: 16).fill(AppTheme.card).shadow(color: AppTheme.shadow, radius: 6))
                    .padding(.horizontal, 20)
                    .padding(.top, 16)

                    Button("Add Task") {
                        saveTask()
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .padding(.horizontal, 20)
                    .disabled(title.isEmpty)

                    Spacer().frame(height: 40)
                }
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle("Add Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }.foregroundColor(AppTheme.textInactive)
                }
            }
            .overlay(SaveFeedbackOverlay(isVisible: $showFeedback))
        }
    }

    private func saveTask() {
        let task = TaskItem(
            title: title,
            description: description,
            category: category,
            dueDate: dueDate,
            isCompleted: false,
            priority: priority,
            birdGroupName: birdGroupName.isEmpty ? nil : birdGroupName
        )
        onSave(task)
        showFeedback = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { dismiss() }
    }
}

// MARK: - Calendar Section
struct CalendarSection: View {
    @EnvironmentObject var taskVM: TaskAlertViewModel
    @State private var displayedMonth = Date()

    private let calendar = Calendar.current
    private let daysOfWeek = ["S", "M", "T", "W", "T", "F", "S"]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                // Month navigation
                HStack {
                    Button {
                        displayedMonth = calendar.date(byAdding: .month, value: -1, to: displayedMonth) ?? displayedMonth
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(AppTheme.primary)
                    }
                    Spacer()
                    Text(monthYearString)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(AppTheme.textPrimary)
                    Spacer()
                    Button {
                        displayedMonth = calendar.date(byAdding: .month, value: 1, to: displayedMonth) ?? displayedMonth
                    } label: {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(AppTheme.primary)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)

                // Calendar grid
                VStack(spacing: 8) {
                    // Day headers
                    HStack(spacing: 0) {
                        ForEach(daysOfWeek, id: \.self) { day in
                            Text(day)
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(AppTheme.textInactive)
                                .frame(maxWidth: .infinity)
                        }
                    }

                    // Days
                    let days = daysInMonth()
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
                        ForEach(days.indices, id: \.self) { idx in
                            if let date = days[idx] {
                                let hasTasks = !taskVM.tasksForDate(date).isEmpty
                                let isToday = calendar.isDateInToday(date)
                                let isSelected = calendar.isDate(date, inSameDayAs: taskVM.selectedDate)

                                Button {
                                    taskVM.selectedDate = date
                                } label: {
                                    VStack(spacing: 2) {
                                        Text("\(calendar.component(.day, from: date))")
                                            .font(.system(size: 14, weight: isToday || isSelected ? .bold : .regular))
                                            .foregroundColor(isSelected ? .white : isToday ? AppTheme.primary : AppTheme.textPrimary)
                                            .frame(width: 32, height: 32)
                                            .background(
                                                Circle().fill(isSelected ? AppTheme.primary : isToday ? AppTheme.primary.opacity(0.15) : Color.clear)
                                            )
                                        if hasTasks {
                                            Circle().fill(AppTheme.action).frame(width: 5, height: 5)
                                        }
                                    }
                                }
                                .buttonStyle(.plain)
                            } else {
                                Color.clear.frame(height: 40)
                            }
                        }
                    }
                }
                .padding(16)
                .background(RoundedRectangle(cornerRadius: 16).fill(AppTheme.card).shadow(color: AppTheme.shadow, radius: 6))
                .padding(.horizontal, 20)

                // Tasks for selected date
                let selectedTasks = taskVM.tasksForDate(taskVM.selectedDate)
                VStack(spacing: 10) {
                    SectionHeader(title: "Tasks for \(taskVM.selectedDate.shortDisplay)")
                        .padding(.horizontal, 20)

                    if selectedTasks.isEmpty {
                        Text("No tasks scheduled")
                            .font(.system(size: 14))
                            .foregroundColor(AppTheme.textInactive)
                            .padding(.horizontal, 20)
                    } else {
                        ForEach(selectedTasks) { task in
                            FullTaskRow(task: task,
                                        onToggle: { taskVM.toggleTask(task) },
                                        onDelete: { taskVM.deleteTask(task) })
                            .padding(.horizontal, 20)
                        }
                    }
                }

                // Today button
                Button("Today") {
                    displayedMonth = Date()
                    taskVM.selectedDate = Date()
                }
                .buttonStyle(SecondaryButtonStyle())
                .padding(.horizontal, 20)

                Spacer().frame(height: 100)
            }
        }
    }

    private var monthYearString: String {
        let fmt = DateFormatter()
        fmt.dateFormat = "MMMM yyyy"
        return fmt.string(from: displayedMonth)
    }

    private func daysInMonth() -> [Date?] {
        guard let monthInterval = calendar.dateInterval(of: .month, for: displayedMonth) else { return [] }
        let startOffset = calendar.component(.weekday, from: monthInterval.start) - 1
        var result: [Date?] = Array(repeating: nil, count: startOffset)
        var day = monthInterval.start
        while day < monthInterval.end {
            result.append(day)
            guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
            day = next
        }
        while result.count % 7 != 0 { result.append(nil) }
        return result
    }
}
