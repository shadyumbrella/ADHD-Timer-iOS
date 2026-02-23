import SwiftUI

struct MainTabView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var timerVM = TimerViewModel()
    @StateObject private var taskVM = TaskViewModel()
    @StateObject private var statsVM = StatsViewModel()
    @StateObject private var themeManager = ThemeManager.shared

    @State private var selectedTab: AppTab = .timer

    private var theme: AppTheme { themeManager.current }

    var body: some View {
        ZStack(alignment: .bottom) {
            // Tab content
            Group {
                switch selectedTab {
                case .timer:
                    TimerView(
                        timerVM: timerVM,
                        taskVM: taskVM,
                        statsVM: statsVM,
                        themeManager: themeManager
                    )
                case .tasks:
                    TaskListView(taskVM: taskVM, themeManager: themeManager)
                case .stats:
                    StatsView(statsVM: statsVM, themeManager: themeManager)
                case .settings:
                    SettingsView(themeManager: themeManager)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Custom tab bar
            customTabBar
                .padding(.horizontal, 20)
                .padding(.bottom, 8)

            // Achievement unlock overlay
            if let achievement = statsVM.newlyUnlockedAchievement {
                AchievementUnlockView(
                    achievement: achievement,
                    theme: theme,
                    onDismiss: { statsVM.dismissAchievement() }
                )
                .transition(reduceMotion ? .identity : .opacity)
                .zIndex(100)
            }
        }
        .ignoresSafeArea(.keyboard)
        .onChange(of: scenePhase) { _, newPhase in
            switch newPhase {
            case .background, .inactive:
                timerVM.appDidEnterBackground()
            case .active:
                timerVM.appWillEnterForeground()
            @unknown default:
                break
            }
        }
    }

    // MARK: - Custom Tab Bar

    private var customTabBar: some View {
        HStack {
            ForEach(AppTab.allCases, id: \.self) { tab in
                Button {
                    withAnimation(reduceMotion ? nil : .spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedTab = tab

                        if tab == .stats {
                            statsVM.reload()
                        }
                    }
                    HapticService.shared.buttonTap()
                } label: {
                    VStack(spacing: 4) {
                        ZStack {
                            if selectedTab == tab {
                                Circle()
                                    .fill(theme.accent.opacity(0.15))
                                    .frame(width: 44, height: 44)
                            }

                            Image(systemName: tab.icon)
                                .font(.system(size: 20))
                                .foregroundColor(selectedTab == tab ? theme.accent : theme.textSecondary)
                        }

                        Text(tab.label)
                            .font(.caption2)
                            .fontWeight(selectedTab == tab ? .semibold : .regular)
                            .foregroundColor(selectedTab == tab ? theme.accent : theme.textSecondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(theme.cardBackground)
                .shadow(color: .black.opacity(0.2), radius: 20, y: 5)
        )
    }
}

enum AppTab: String, CaseIterable {
    case timer, tasks, stats, settings

    var label: String {
        switch self {
        case .timer: return "Focus"
        case .tasks: return "Tasks"
        case .stats: return "Stats"
        case .settings: return "Settings"
        }
    }

    var icon: String {
        switch self {
        case .timer: return "timer"
        case .tasks: return "checklist"
        case .stats: return "chart.bar.fill"
        case .settings: return "gearshape.fill"
        }
    }
}
