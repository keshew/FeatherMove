import SwiftUI
import UserNotifications

// MARK: - Settings & Notifications View
struct SettingsNotificationsView: View {
    @EnvironmentObject var appVM: AppViewModel
    @EnvironmentObject var birdVM: BirdGroupViewModel
    @EnvironmentObject var expenseVM: ExpenseViewModel
    @EnvironmentObject var transportVM: TransportViewModel
    @EnvironmentObject var taskVM: TaskAlertViewModel

    @State private var activeSection: SettingsSection = .general
    @State private var showExportConfirm = false
    @State private var exportURL: URL? = nil
    @State private var showShareSheet = false
    @State private var showSavedToast = false
    @State private var showTasksCalendar = false
    @State private var showExpenses = false
    @State private var showHistory = false
    @State private var showNotes = false

    enum SettingsSection: String, CaseIterable {
        case general = "General"
        case notifications = "Alerts"
        case data = "Data"
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                // Section tabs
                HStack(spacing: 0) {
                    ForEach(SettingsSection.allCases, id: \.self) { section in
                        Button {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                                activeSection = section
                            }
                        } label: {
                            Text(section.rawValue)
                                .font(.system(size: 13, weight: activeSection == section ? .bold : .semibold))
                                .foregroundColor(activeSection == section ? .white : AppTheme.textInactive)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(activeSection == section ? AppTheme.primary : Color.clear)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(4)
                .background(RoundedRectangle(cornerRadius: 14).fill(AppTheme.backgroundLight))
                .padding(.horizontal, 20)
                .padding(.top, 8)

                switch activeSection {
                case .general:
                    GeneralSettingsSection()
                        .environmentObject(appVM)
                case .notifications:
                    NotificationsSettingsSection()
                        .environmentObject(appVM)
                case .data:
                    DataSettingsSection(
                        showTasksCalendar: $showTasksCalendar,
                        showExpenses: $showExpenses,
                        showHistory: $showHistory,
                        showNotes: $showNotes,
                        showShareSheet: $showShareSheet,
                        exportURL: $exportURL
                    )
                    .environmentObject(expenseVM)
                    .environmentObject(birdVM)
                    .environmentObject(transportVM)
                    .environmentObject(appVM)
                }

                // Save button (visible on all sections)
                Button {
                    appVM.scheduleNotifications()
                    showSavedToast = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        showSavedToast = false
                    }
                } label: {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                        Text("Save Settings")
                    }
                }
                .buttonStyle(PrimaryButtonStyle())
                .padding(.horizontal, 20)

                Spacer().frame(height: 100)
            }
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.large)
        .overlay(
            VStack {
                Spacer()
                if showSavedToast {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill").foregroundColor(.white)
                        Text("Settings saved!").font(.system(size: 14, weight: .semibold)).foregroundColor(.white)
                    }
                    .padding(.horizontal, 20).padding(.vertical, 12)
                    .background(Capsule().fill(AppTheme.primaryDark))
                    .shadow(color: AppTheme.greenGlow, radius: 10)
                    .padding(.bottom, 120)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .animation(.spring(response: 0.4, dampingFraction: 0.7), value: showSavedToast)
                }
            }
        )
        .sheet(isPresented: $showShareSheet) {
            if let url = exportURL {
                ShareSheet(items: [url])
            }
        }
        .sheet(isPresented: $showTasksCalendar) {
            NavigationView {
                TasksCalendarView()
                    .environmentObject(taskVM)
            }
        }
        .sheet(isPresented: $showExpenses) {
            NavigationView {
                ExpensesView()
                    .environmentObject(expenseVM)
            }
        }
        .sheet(isPresented: $showHistory) {
            NavigationView {
                HistoryView()
            }
        }
        .sheet(isPresented: $showNotes) {
            NavigationView {
                NotesPhotosView()
                    .environmentObject(expenseVM)
                    .environmentObject(birdVM)
            }
        }
    }
}

// MARK: - General Settings Section
struct GeneralSettingsSection: View {
    @EnvironmentObject var appVM: AppViewModel

    var body: some View {
        VStack(spacing: 14) {
            // Appearance
            SettingsCard(title: "Appearance") {
                VStack(spacing: 12) {
                    SettingsRow(icon: "paintbrush.fill", iconColor: AppTheme.technical, title: "Theme") {
                        Picker("", selection: $appVM.colorSchemeRaw) {
                            Text("System").tag("system")
                            Text("Light").tag("light")
                            Text("Dark").tag("dark")
                        }
                        .pickerStyle(.segmented)
                        .frame(width: 180)
                    }
                }
            }

            // Units
            SettingsCard(title: "Units & Measurement") {
                VStack(spacing: 12) {
                    SettingsRow(icon: "thermometer.medium", iconColor: AppTheme.statusDanger, title: "Temperature") {
                        Picker("", selection: $appVM.temperatureUnit) {
                            Text("°C").tag("Celsius")
                            Text("°F").tag("Fahrenheit")
                        }
                        .pickerStyle(.segmented)
                        .frame(width: 100)
                    }

                    Divider()

                    SettingsRow(icon: "ruler", iconColor: AppTheme.technical, title: "Distance") {
                        Picker("", selection: $appVM.distanceUnit) {
                            Text("km").tag("km")
                            Text("mi").tag("miles")
                        }
                        .pickerStyle(.segmented)
                        .frame(width: 100)
                    }
                }
            }

            // Language
            SettingsCard(title: "Language") {
                SettingsRow(icon: "globe", iconColor: AppTheme.primary, title: "Language") {
                    Picker("", selection: $appVM.language) {
                        Text("English").tag("English")
                        Text("Español").tag("Spanish")
                        Text("Русский").tag("Russian")
                    }
                    .pickerStyle(.menu)
                }
            }
        }
        .padding(.horizontal, 20)
    }
}

// MARK: - Notifications Settings Section
struct NotificationsSettingsSection: View {
    @EnvironmentObject var appVM: AppViewModel

    var body: some View {
        VStack(spacing: 14) {
            SettingsCard(title: "Reminders") {
                VStack(spacing: 14) {
                    SettingsRow(icon: "bell.badge.fill", iconColor: AppTheme.action, title: "Enable Notifications") {
                        Toggle("", isOn: $appVM.notificationsEnabled)
                            .tint(AppTheme.primary)
                            .onChange(of: appVM.notificationsEnabled) { _ in
                                appVM.scheduleNotifications()
                            }
                    }

                    if appVM.notificationsEnabled {
                        Divider()

                        SettingsRow(icon: "sun.max.fill", iconColor: AppTheme.statusRisk, title: "Daily Care Reminder") {
                            Toggle("", isOn: $appVM.dailyCareReminder)
                                .tint(AppTheme.primary)
                                .onChange(of: appVM.dailyCareReminder) { _ in
                                    appVM.scheduleNotifications()
                                }
                        }

                        Divider()

                        SettingsRow(icon: "heart.fill", iconColor: AppTheme.statusDanger, title: "Health Check Reminder") {
                            Toggle("", isOn: $appVM.healthCheckReminder)
                                .tint(AppTheme.primary)
                                .onChange(of: appVM.healthCheckReminder) { _ in
                                    appVM.scheduleNotifications()
                                }
                        }

                        Divider()

                        SettingsRow(icon: "bag.fill", iconColor: AppTheme.action, title: "Low Stock Alert") {
                            Toggle("", isOn: $appVM.lowStockReminder)
                                .tint(AppTheme.primary)
                                .onChange(of: appVM.lowStockReminder) { _ in
                                    appVM.scheduleNotifications()
                                }
                        }

                        Divider()

                        SettingsRow(icon: "clock.fill", iconColor: AppTheme.primary, title: "Reminder Time") {
                            DatePicker("", selection: Binding(
                                get: { appVM.reminderTime },
                                set: { appVM.reminderTime = $0 }
                            ), displayedComponents: .hourAndMinute)
                            .tint(AppTheme.primary)
                            .labelsHidden()
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 20)
    }
}

// MARK: - Data Settings Section
struct DataSettingsSection: View {
    @EnvironmentObject var expenseVM: ExpenseViewModel
    @EnvironmentObject var birdVM: BirdGroupViewModel
    @EnvironmentObject var transportVM: TransportViewModel
    @EnvironmentObject var appVM: AppViewModel

    @Binding var showTasksCalendar: Bool
    @Binding var showExpenses: Bool
    @Binding var showHistory: Bool
    @Binding var showNotes: Bool
    @Binding var showShareSheet: Bool
    @Binding var exportURL: URL?

    var body: some View {
        VStack(spacing: 14) {
            SettingsCard(title: "Quick Access") {
                VStack(spacing: 0) {
                    NavigationButton(icon: "calendar.badge.checkmark", iconColor: AppTheme.technical, title: "Tasks & Calendar") {
                        showTasksCalendar = true
                    }
                    Divider().padding(.leading, 50)
                    NavigationButton(icon: "dollarsign.circle.fill", iconColor: AppTheme.action, title: "Expenses") {
                        showExpenses = true
                    }
                    Divider().padding(.leading, 50)
                    NavigationButton(icon: "clock.arrow.circlepath", iconColor: AppTheme.textSecondary, title: "Activity History") {
                        showHistory = true
                    }
                    Divider().padding(.leading, 50)
                    NavigationButton(icon: "note.text", iconColor: AppTheme.primary, title: "Notes & Observations") {
                        showNotes = true
                    }
                }
            }

            SettingsCard(title: "Export & Backup") {
                VStack(spacing: 12) {
                    Button {
                        exportURL = appVM.exportData(
                            birdGroups: birdVM.birdGroups,
                            plans: transportVM.plans,
                            expenses: expenseVM.expenses
                        )
                        showShareSheet = exportURL != nil
                    } label: {
                        HStack {
                            Image(systemName: "square.and.arrow.up.fill")
                                .foregroundColor(AppTheme.primary)
                                .frame(width: 28)
                            Text("Export All Data")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(AppTheme.textPrimary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 12))
                                .foregroundColor(AppTheme.textInactive)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }

            // App info
            VStack(spacing: 4) {
                Text("FeatherMove")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(AppTheme.textInactive)
                Text("Version 1.0 · Poultry Logistics Platform")
                    .font(.system(size: 11))
                    .foregroundColor(AppTheme.textInactive)
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 4)
        }
        .padding(.horizontal, 20)
    }
}

// MARK: - Settings Components
struct SettingsCard<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title.uppercased())
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(AppTheme.textInactive)

            VStack(spacing: 0) {
                content
            }
            .padding(14)
            .background(RoundedRectangle(cornerRadius: 16).fill(AppTheme.card).shadow(color: AppTheme.shadow, radius: 6))
        }
    }
}

struct SettingsRow<Trailing: View>: View {
    let icon: String
    let iconColor: Color
    let title: String
    @ViewBuilder let trailing: Trailing

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 7)
                    .fill(iconColor.opacity(0.15))
                    .frame(width: 32, height: 32)
                Image(systemName: icon)
                    .font(.system(size: 14))
                    .foregroundColor(iconColor)
            }
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(AppTheme.textPrimary)
            Spacer()
            trailing
        }
    }
}

struct NavigationButton: View {
    let icon: String
    let iconColor: Color
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 7)
                        .fill(iconColor.opacity(0.15))
                        .frame(width: 32, height: 32)
                    Image(systemName: icon)
                        .font(.system(size: 14))
                        .foregroundColor(iconColor)
                }
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(AppTheme.textPrimary)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 12))
                    .foregroundColor(AppTheme.textInactive)
            }
            .padding(.vertical, 4)
        }
        .buttonStyle(.plain)
    }
}
