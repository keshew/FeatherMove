import SwiftUI

// MARK: - Tab Definition
enum AppTab: Int, CaseIterable {
    case dashboard = 0
    case transport = 1
    case birds = 2
    case reports = 3
    case settings = 4

    var title: String {
        switch self {
        case .dashboard: return "Dashboard"
        case .transport: return "Transport"
        case .birds: return "Birds"
        case .reports: return "Reports"
        case .settings: return "Settings"
        }
    }

    var icon: String {
        switch self {
        case .dashboard: return "square.grid.2x2.fill"
        case .transport: return "shippingbox.fill"
        case .birds: return "pawprint.fill"
        case .reports: return "chart.bar.fill"
        case .settings: return "gearshape.fill"
        }
    }
}

// MARK: - Main Tab View
struct MainTabView: View {
    @EnvironmentObject var appVM: AppViewModel
    @StateObject private var birdVM = BirdGroupViewModel()
    @StateObject private var transportVM = TransportViewModel()
    @StateObject private var taskVM = TaskAlertViewModel()
    @StateObject private var expenseVM = ExpenseViewModel()

    @State private var selectedTab: AppTab = .dashboard

    var body: some View {
        ZStack(alignment: .bottom) {
            // MARK: Content
            Group {
                switch selectedTab {
                case .dashboard:
                    NavigationView { DashboardView() }
                case .transport:
                    NavigationView { TransportPlansView() }
                case .birds:
                    NavigationView { BirdGroupsView() }
                case .reports:
                    NavigationView { ReportsView() }
                case .settings:
                    NavigationView { SettingsNotificationsView() }
                }
            }
            .environmentObject(appVM)
            .environmentObject(birdVM)
            .environmentObject(transportVM)
            .environmentObject(taskVM)
            .environmentObject(expenseVM)
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // MARK: Custom Tab Bar
            CustomTabBar(selectedTab: $selectedTab)
        }
        .ignoresSafeArea(.keyboard)
        .preferredColorScheme(appVM.preferredColorScheme)
    }
}

// MARK: - Custom Tab Bar
struct CustomTabBar: View {
    @Binding var selectedTab: AppTab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases, id: \.self) { tab in
                TabBarItem(tab: tab, isSelected: selectedTab == tab) {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                        selectedTab = tab
                    }
                }
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 28)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.12), radius: 20, x: 0, y: -4)
        )
        .padding(.horizontal, 16)
        .padding(.bottom, 8)
    }
}

// MARK: - Tab Bar Item
struct TabBarItem: View {
    let tab: AppTab
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                ZStack {
                    if isSelected {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(AppTheme.primary.opacity(0.15))
                            .frame(width: 44, height: 32)
                    }
                    Image(systemName: tab.icon)
                        .font(.system(size: 18, weight: isSelected ? .bold : .regular))
                        .foregroundColor(isSelected ? AppTheme.primary : AppTheme.textInactive)
                        .frame(width: 44, height: 32)
                }

                Text(tab.title)
                    .font(.system(size: 10, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(isSelected ? AppTheme.primary : AppTheme.textInactive)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
}
