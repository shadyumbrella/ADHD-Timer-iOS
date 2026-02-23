import SwiftUI

@main
struct ADHDTimerApp: App {
    @State private var onboardingComplete = PersistenceService.shared.onboardingComplete

    var body: some Scene {
        WindowGroup {
            if onboardingComplete {
                MainTabView()
                    .preferredColorScheme(.dark)
            } else {
                OnboardingView(isComplete: $onboardingComplete)
                    .preferredColorScheme(.dark)
            }
        }
    }
}
