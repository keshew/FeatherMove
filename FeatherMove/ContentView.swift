import SwiftUI

// MARK: - Root App Coordinator
struct ContentView: View {
    @EnvironmentObject var appVM: AppViewModel
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding: Bool = false
    @State private var showSplash: Bool = true

    var body: some View {
        ZStack {
            if showSplash {
                LaunchView(isActive: $showSplash)
                    .transition(.opacity)
                    .zIndex(2)
            } else if !hasCompletedOnboarding {
                OnboardingView()
                    .transition(.opacity)
                    .zIndex(1)
            } else {
                MainTabView()
                    .transition(.opacity)
                    .zIndex(0)
            }
        }
        .animation(.easeInOut(duration: 0.4), value: showSplash)
        .animation(.easeInOut(duration: 0.4), value: hasCompletedOnboarding)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .environmentObject(AppViewModel())
    }
}
