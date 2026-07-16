import SwiftUI

@main
struct FeatherMoveApp: App {
    @StateObject private var appViewModel = AppViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appViewModel)
                .preferredColorScheme(appViewModel.preferredColorScheme)
        }
    }
}
