import SwiftUI

struct SettingsView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ObservedObject var themeManager: ThemeManager

    @AppStorage("daily_goal") private var dailyGoal: Int = 4
    @AppStorage("sounds_enabled") private var soundsEnabled: Bool = true
    @AppStorage("haptics_enabled") private var hapticsEnabled: Bool = true
    @AppStorage("respect_silent_mode") private var respectSilentMode: Bool = true
    @AppStorage("auto_start_breaks") private var autoStartBreaks: Bool = true
    @AppStorage("show_encouragement") private var showEncouragement: Bool = true
    @AppStorage("timer_complete_notifications_enabled") private var timerCompleteNotificationsEnabled: Bool = false
    @AppStorage("hyperfocus_alert_enabled") private var hyperfocusAlertEnabled: Bool = false
    @AppStorage("hyperfocus_alert_minutes") private var hyperfocusAlertMinutes: Int = 90
    @AppStorage("daily_reminder_enabled") private var dailyReminderEnabled: Bool = false
    @AppStorage("daily_reminder_hour") private var dailyReminderHour: Int = 9
    @AppStorage("daily_reminder_minute") private var dailyReminderMinute: Int = 0

    @State private var showResetConfirmation = false

    private var theme: AppTheme { themeManager.current }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                headerSection
                themeSection
                timerSection
                notificationSection
                feedbackSection
                dataSection
                aboutSection
            }
            .padding(.bottom, 100)
        }
        .background(theme.background.ignoresSafeArea())
        .alert("Reset All Data?", isPresented: $showResetConfirmation) {
            Button("Cancel", role: .cancel) {}
            Button("Reset", role: .destructive) {
                NotificationService.shared.cancelAll()
                PersistenceService.shared.resetAllData()
                themeManager.selectedThemeId = "ocean"
            }
        } message: {
            Text("This will permanently delete all your sessions, tasks, achievements, and settings. This cannot be undone.")
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Settings")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(theme.textPrimary)

            Text("Customize your experience")
                .font(.subheadline)
                .foregroundColor(theme.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal)
        .padding(.top, 20)
    }

    // MARK: - Theme

    private var themeSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("Appearance", icon: "paintpalette.fill")

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(ThemeManager.themeOrder, id: \.self) { themeId in
                        let t = ThemeManager.themes[themeId]!
                        Button {
                            withAnimation(reduceMotion ? nil : .spring(response: 0.3)) {
                                themeManager.selectedThemeId = themeId
                            }
                        } label: {
                            VStack(spacing: 8) {
                                ZStack {
                                    Circle()
                                        .fill(t.background)
                                        .frame(width: 52, height: 52)

                                    Circle()
                                        .fill(
                                            LinearGradient(
                                                colors: t.timerRingGradient,
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .frame(width: 32, height: 32)
                                }
                                .overlay(
                                    Circle()
                                        .strokeBorder(
                                            themeManager.selectedThemeId == themeId
                                            ? t.accent : Color.clear,
                                            lineWidth: 2
                                        )
                                        .frame(width: 56, height: 56)
                                )

                                Text(t.name)
                                    .font(.caption)
                                    .foregroundColor(
                                        themeManager.selectedThemeId == themeId
                                        ? theme.textPrimary
                                        : theme.textSecondary
                                    )
                            }
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
    }

    // MARK: - Timer Settings

    private var timerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("Timer", icon: "timer")

            settingsCard {
                VStack(spacing: 0) {
                    // Daily goal
                    HStack {
                        Label("Daily Goal", systemImage: "target")
                            .foregroundColor(theme.textPrimary)
                        Spacer()
                        Stepper(
                            "\(dailyGoal) sessions",
                            value: $dailyGoal,
                            in: 1...20
                        )
                        .foregroundColor(theme.textSecondary)
                    }
                    .padding(.vertical, 8)

                    Divider().background(theme.textSecondary.opacity(0.2))

                    // Auto-start breaks
                    Toggle(isOn: $autoStartBreaks) {
                        Label("Auto-start Breaks", systemImage: "play.circle")
                            .foregroundColor(theme.textPrimary)
                    }
                    .tint(theme.accent)
                    .padding(.vertical, 8)

                    Divider().background(theme.textSecondary.opacity(0.2))

                    // Encouragement messages
                    Toggle(isOn: $showEncouragement) {
                        Label("Encouraging Messages", systemImage: "heart.fill")
                            .foregroundColor(theme.textPrimary)
                    }
                    .tint(theme.accent)
                    .padding(.vertical, 8)
                }
            }
        }
    }

    // MARK: - Notifications

    private var notificationSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("Notifications", icon: "bell.fill")

            settingsCard {
                VStack(spacing: 0) {
                    // Hyperfocus alert
                    Toggle(isOn: $timerCompleteNotificationsEnabled) {
                        VStack(alignment: .leading, spacing: 2) {
                            Label("Timer Complete Alerts", systemImage: "timer")
                                .foregroundColor(theme.textPrimary)
                            Text("Notify when focus or break timers end (optional)")
                                .font(.caption)
                                .foregroundColor(theme.textSecondary)
                        }
                    }
                    .tint(theme.accent)
                    .padding(.vertical, 8)
                    .onChange(of: timerCompleteNotificationsEnabled) { _, enabled in
                        NotificationService.shared.timerCompletionNotificationsEnabled = enabled
                        if enabled {
                            NotificationService.shared.requestPermissionIfNeeded()
                        } else {
                            NotificationService.shared.cancelTimerNotifications()
                        }
                    }

                    Divider().background(theme.textSecondary.opacity(0.2))

                    // Hyperfocus alert
                    Toggle(isOn: $hyperfocusAlertEnabled) {
                        VStack(alignment: .leading, spacing: 2) {
                            Label("Hyperfocus Alert", systemImage: "brain.head.profile")
                                .foregroundColor(theme.textPrimary)
                            Text("Reminds you to take breaks during long focus sessions")
                                .font(.caption)
                                .foregroundColor(theme.textSecondary)
                        }
                    }
                    .tint(theme.accent)
                    .padding(.vertical, 8)
                    .onChange(of: hyperfocusAlertEnabled) { _, enabled in
                        if enabled {
                            NotificationService.shared.requestPermissionIfNeeded()
                        } else {
                            NotificationService.shared.cancelHyperfocusAlert()
                        }
                    }

                    if hyperfocusAlertEnabled {
                        HStack {
                            Text("Alert after")
                                .foregroundColor(theme.textSecondary)
                            Spacer()
                            Stepper(
                                "\(hyperfocusAlertMinutes) min",
                                value: $hyperfocusAlertMinutes,
                                in: 30...240,
                                step: 15
                            )
                            .foregroundColor(theme.textSecondary)
                        }
                        .padding(.vertical, 4)
                        .padding(.leading, 28)
                    }

                    Divider().background(theme.textSecondary.opacity(0.2))

                    // Daily reminder
                    Toggle(isOn: $dailyReminderEnabled) {
                        VStack(alignment: .leading, spacing: 2) {
                            Label("Daily Reminder", systemImage: "alarm.fill")
                                .foregroundColor(theme.textPrimary)
                            Text("Gentle nudge to start your focus time")
                                .font(.caption)
                                .foregroundColor(theme.textSecondary)
                        }
                    }
                    .tint(theme.accent)
                    .padding(.vertical, 8)
                    .onChange(of: dailyReminderEnabled) { _, enabled in
                        if enabled {
                            NotificationService.shared.requestPermissionIfNeeded()
                            NotificationService.shared.scheduleDailyReminder(
                                hour: dailyReminderHour,
                                minute: dailyReminderMinute
                            )
                        } else {
                            NotificationService.shared.cancelDailyReminder()
                        }
                    }
                    .onChange(of: dailyReminderHour) { _, _ in
                        if dailyReminderEnabled {
                            NotificationService.shared.scheduleDailyReminder(
                                hour: dailyReminderHour,
                                minute: dailyReminderMinute
                            )
                        }
                    }
                    .onChange(of: dailyReminderMinute) { _, _ in
                        if dailyReminderEnabled {
                            NotificationService.shared.scheduleDailyReminder(
                                hour: dailyReminderHour,
                                minute: dailyReminderMinute
                            )
                        }
                    }
                }
            }
        }
    }

    // MARK: - Feedback

    private var feedbackSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("Feedback", icon: "hand.tap.fill")

            settingsCard {
                VStack(spacing: 0) {
                    Toggle(isOn: $soundsEnabled) {
                        Label("Sounds", systemImage: "speaker.wave.2.fill")
                            .foregroundColor(theme.textPrimary)
                    }
                    .tint(theme.accent)
                    .padding(.vertical, 8)
                    .onChange(of: soundsEnabled) { _, val in
                        SoundService.shared.isEnabled = val
                    }

                    Divider().background(theme.textSecondary.opacity(0.2))

                    Toggle(isOn: $respectSilentMode) {
                        Label("Respect Silent Mode", systemImage: "bell.slash.fill")
                            .foregroundColor(theme.textPrimary)
                    }
                    .tint(theme.accent)
                    .padding(.vertical, 8)
                    .onChange(of: respectSilentMode) { _, val in
                        SoundService.shared.respectsSilentMode = val
                    }

                    Divider().background(theme.textSecondary.opacity(0.2))

                    Toggle(isOn: $hapticsEnabled) {
                        Label("Haptics", systemImage: "iphone.radiowaves.left.and.right")
                            .foregroundColor(theme.textPrimary)
                    }
                    .tint(theme.accent)
                    .padding(.vertical, 8)
                    .onChange(of: hapticsEnabled) { _, val in
                        HapticService.shared.isEnabled = val
                    }
                }
            }
        }
    }

    // MARK: - Data

    private var dataSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("Data", icon: "externaldrive.fill")

            settingsCard {
                Button {
                    showResetConfirmation = true
                } label: {
                    HStack {
                        Label("Reset All Data", systemImage: "trash.fill")
                            .foregroundColor(.red)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundColor(theme.textSecondary)
                    }
                    .padding(.vertical, 8)
                }
            }
        }
    }

    // MARK: - About

    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("About", icon: "info.circle.fill")

            settingsCard {
                VStack(spacing: 0) {
                    HStack {
                        Text("ADHD Timer")
                            .foregroundColor(theme.textPrimary)
                        Spacer()
                        Text("v1.0.0")
                            .foregroundColor(theme.textSecondary)
                    }
                    .padding(.vertical, 8)

                    Divider().background(theme.textSecondary.opacity(0.2))

                    HStack {
                        Text("Built with")
                            .foregroundColor(theme.textPrimary)
                        Spacer()
                        Text("SwiftUI")
                            .foregroundColor(theme.textSecondary)
                    }
                    .padding(.vertical, 8)
                }
            }

            Text("Designed for minds that work differently.")
                .font(.caption)
                .foregroundColor(theme.textSecondary)
                .frame(maxWidth: .infinity)
                .padding(.top, 8)
        }
    }

    // MARK: - Helpers

    private func sectionHeader(_ title: String, icon: String) -> some View {
        Label(title, systemImage: icon)
            .font(.headline)
            .foregroundColor(theme.textPrimary)
            .padding(.horizontal)
    }

    private func settingsCard<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .padding(.horizontal, 16)
            .padding(.vertical, 4)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(theme.cardBackground)
            )
            .padding(.horizontal)
    }
}

#Preview("Settings Screen") {
    SettingsViewPreviewHost()
}

private struct SettingsViewPreviewHost: View {
    @StateObject private var themeManager = ThemeManager()

    var body: some View {
        SettingsView(themeManager: themeManager)
    }
}
