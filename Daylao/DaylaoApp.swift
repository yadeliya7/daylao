import SwiftData
import SwiftUI

@main
struct DaylaoApp: App {
    @Environment(\.scenePhase) private var scenePhase
    @State private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            Group {
                if appState.isLockEnabled && appState.hasPin && !appState.isUnlocked {
                    PinLockView()
                } else if !appState.isSetupDone {
                    OnboardingView(isEditMode: false)
                } else {
                    MainTabView()
                }
            }
            .environment(appState)
            .preferredColorScheme(appState.appearance.colorScheme)
            .tint(appState.palette.accent)
            .onChange(of: scenePhase) { _, newPhase in
                if newPhase == .active {
                    appState.lockIfNeededOnResume()
                }
            }
        }
        .modelContainer(for: [DailyEntry.self, CustomHabit.self, TodoItem.self])
    }
}
