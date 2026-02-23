import SwiftUI

struct TimerView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @ObservedObject var timerVM: TimerViewModel
    @ObservedObject var taskVM: TaskViewModel
    @ObservedObject var statsVM: StatsViewModel
    @ObservedObject var themeManager: ThemeManager

    @State private var showTaskPicker = false
    @State private var showStopConfirmation = false

    private var theme: AppTheme { themeManager.current }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                headerSection
                timerRingSection
                controlsSection

                if timerVM.phase == .idle {
                    PresetPickerView(timerVM: timerVM, themeManager: themeManager)
                    taskLinkSection
                    dailyGoalSection
                }
            }
            .padding(.bottom, 40)
        }
        .background(theme.background.ignoresSafeArea())
        .sheet(isPresented: $timerVM.showMoodPicker) {
            MoodPickerSheet(timerVM: timerVM, theme: theme)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $timerVM.showCompletionSheet) {
            BreakCompleteSheet(timerVM: timerVM, statsVM: statsVM, theme: theme)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $showTaskPicker) {
            TaskPickerSheet(taskVM: taskVM, timerVM: timerVM, theme: theme)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
        }
        .confirmationDialog("Stop this timer?", isPresented: $showStopConfirmation) {
            Button("Keep Going", role: .cancel) {}
            Button("Stop Timer", role: .destructive) {
                timerVM.stop()
            }
        } message: {
            Text("Current progress for this session will be saved as interrupted.")
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(spacing: 4) {
            Text(timerVM.phaseLabel)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(theme.textPrimary)

            if timerVM.phase == .focus {
                Text("Session \(timerVM.sessionProgressText)")
                    .font(.subheadline)
                    .foregroundColor(theme.textSecondary)
            }

            if let taskId = timerVM.linkedTaskId,
               let task = taskVM.tasks.first(where: { $0.id == taskId }) {
                HStack(spacing: 6) {
                    Image(systemName: task.category.icon)
                        .font(.caption)
                    Text(task.title)
                        .font(.caption)
                        .lineLimit(1)
                }
                .foregroundColor(theme.accent)
                .padding(.top, 4)
            }
        }
        .padding(.top, 20)
    }

    // MARK: - Timer Ring

    private var timerRingSection: some View {
        ZStack {
            // Ring
            ProgressRingView(
                progress: timerVM.progress,
                gradientColors: timerVM.isBreak ? theme.breakRingGradient : theme.timerRingGradient,
                lineWidth: 14,
                size: 260
            )

            // Center content
            VStack(spacing: 8) {
                if timerVM.phase == .idle {
                    let displayMinutes = timerVM.useCustomTime
                        ? timerVM.customMinutes
                        : timerVM.selectedPreset.focusMinutes
                    Text("\(displayMinutes)")
                        .font(.system(size: 72, weight: .thin, design: .rounded))
                        .foregroundColor(theme.textPrimary)
                    Text("minutes")
                        .font(.subheadline)
                        .foregroundColor(theme.textSecondary)
                } else {
                    Text(timerVM.formattedTime)
                        .font(.system(size: 64, weight: .thin, design: .rounded))
                        .foregroundColor(theme.textPrimary)
                        .monospacedDigit()
                        .scaleEffect(reduceMotion ? 1.0 : (timerVM.isPulsing ? 1.05 : 1.0))

                    if timerVM.isBreak {
                        Text("Enjoy your break")
                            .font(.caption)
                            .foregroundColor(theme.textSecondary)
                    }
                }
            }
        }
        .padding(.vertical, 10)
    }

    // MARK: - Controls

    private var controlsSection: some View {
        HStack(spacing: 24) {
            if timerVM.phase != .idle {
                // Stop button
                Button {
                    showStopConfirmation = true
                } label: {
                    Image(systemName: "stop.fill")
                        .font(.title3)
                        .foregroundColor(.white)
                        .frame(width: 56, height: 56)
                        .background(
                            Circle()
                                .fill(Color.red.opacity(0.8))
                        )
                }

                // Play / Pause
                Button {
                    if timerVM.isRunning {
                        timerVM.pause()
                    } else {
                        timerVM.start()
                    }
                } label: {
                    Image(systemName: timerVM.isRunning ? "pause.fill" : "play.fill")
                        .font(.title)
                        .foregroundColor(.white)
                        .frame(width: 72, height: 72)
                        .background(
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: timerVM.isBreak ? theme.breakRingGradient : theme.timerRingGradient,
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        )
                        .shadow(color: theme.accent.opacity(0.3), radius: 10)
                }

                // Skip
                Button {
                    timerVM.skipPhase()
                } label: {
                    Image(systemName: "forward.fill")
                        .font(.title3)
                        .foregroundColor(.white)
                        .frame(width: 56, height: 56)
                        .background(
                            Circle()
                                .fill(theme.cardBackground)
                        )
                }
            } else {
                // Start button (idle state)
                Button {
                    timerVM.start()
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "play.fill")
                            .font(.title2)
                        Text("Start Focus")
                            .font(.headline)
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 40)
                    .padding(.vertical, 18)
                    .background(
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: theme.timerRingGradient,
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                    )
                    .shadow(color: theme.accent.opacity(0.4), radius: 15, y: 5)
                }
            }
        }
    }

    // MARK: - Task Link

    private var taskLinkSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Link to Task")
                .font(.headline)
                .foregroundColor(theme.textPrimary)
                .padding(.horizontal)

            Button {
                showTaskPicker = true
            } label: {
                HStack {
                    if let taskId = timerVM.linkedTaskId,
                       let task = taskVM.tasks.first(where: { $0.id == taskId }) {
                        Image(systemName: task.category.icon)
                            .foregroundColor(Color.fromName(task.category.colorName))
                        Text(task.title)
                            .foregroundColor(theme.textPrimary)
                            .lineLimit(1)
                        Spacer()
                        Button {
                            timerVM.linkedTaskId = nil
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(theme.textSecondary)
                        }
                    } else {
                        Image(systemName: "link")
                            .foregroundColor(theme.textSecondary)
                        Text("Select a task to focus on...")
                            .foregroundColor(theme.textSecondary)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundColor(theme.textSecondary)
                    }
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(theme.cardBackground)
                )
                .padding(.horizontal)
            }
        }
    }

    // MARK: - Daily Goal

    private var dailyGoalSection: some View {
        VStack(spacing: 8) {
            HStack {
                Text("Daily Goal")
                    .font(.headline)
                    .foregroundColor(theme.textPrimary)
                Spacer()
                Text("\(timerVM.dailySessionsCompleted)/\(PersistenceService.shared.dailyGoal) sessions")
                    .font(.subheadline)
                    .foregroundColor(theme.textSecondary)
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(theme.cardBackground)
                        .frame(height: 8)

                    RoundedRectangle(cornerRadius: 8)
                        .fill(
                            LinearGradient(
                                colors: theme.timerRingGradient,
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geo.size.width * timerVM.dailyGoalProgress, height: 8)
                        .animation(.spring(response: 0.5), value: timerVM.dailyGoalProgress)
                }
            }
            .frame(height: 8)
        }
        .padding(.horizontal)
        .padding(.top, 8)
    }
}

// MARK: - Mood Picker Sheet

struct MoodPickerSheet: View {
    @ObservedObject var timerVM: TimerViewModel
    let theme: AppTheme

    var body: some View {
        VStack(spacing: 24) {
            Text("How was that session?")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(theme.textPrimary)

            Text("Quick check-in to track how you're feeling")
                .font(.subheadline)
                .foregroundColor(theme.textSecondary)

            HStack(spacing: 16) {
                ForEach(SessionMood.allCases, id: \.self) { mood in
                    Button {
                        timerVM.submitMood(mood)
                    } label: {
                        VStack(spacing: 8) {
                            Text(mood.emoji)
                                .font(.system(size: 36))
                            Text(mood.label)
                                .font(.caption)
                                .foregroundColor(theme.textSecondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(theme.cardBackground)
                        )
                    }
                }
            }
            .padding(.horizontal)

            Button("Skip") {
                timerVM.skipMood()
            }
            .font(.subheadline)
            .foregroundColor(theme.textSecondary)
        }
        .padding()
        .background(theme.background.ignoresSafeArea())
    }
}

// MARK: - Break Complete Sheet

struct BreakCompleteSheet: View {
    @ObservedObject var timerVM: TimerViewModel
    @ObservedObject var statsVM: StatsViewModel
    let theme: AppTheme

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "cup.and.saucer.fill")
                .font(.system(size: 48))
                .foregroundColor(theme.accent)

            Text("Break Complete!")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(theme.textPrimary)

            Text("Ready for another round?")
                .font(.subheadline)
                .foregroundColor(theme.textSecondary)

            VStack(spacing: 12) {
                Button {
                    timerVM.continueAfterBreak()
                    statsVM.reload()
                } label: {
                    Text("Continue Focusing")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: theme.timerRingGradient,
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                        )
                }

                Button {
                    timerVM.finishForNow()
                    statsVM.reload()
                } label: {
                    Text("I'm Done for Now")
                        .font(.headline)
                        .foregroundColor(theme.textSecondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            Capsule()
                                .fill(theme.cardBackground)
                        )
                }
            }
            .padding(.horizontal)
        }
        .padding()
        .background(theme.background.ignoresSafeArea())
    }
}

// MARK: - Task Picker Sheet

struct TaskPickerSheet: View {
    @ObservedObject var taskVM: TaskViewModel
    @ObservedObject var timerVM: TimerViewModel
    let theme: AppTheme
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            List {
                if taskVM.activeTasks.isEmpty {
                    Text("No active tasks. Add some in the Tasks tab!")
                        .foregroundColor(theme.textSecondary)
                } else {
                    ForEach(taskVM.activeTasks) { task in
                        Button {
                            timerVM.linkedTaskId = task.id
                            dismiss()
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: task.category.icon)
                                    .foregroundColor(Color.fromName(task.category.colorName))
                                    .frame(width: 28)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(task.title)
                                        .foregroundColor(theme.textPrimary)
                                    if !task.subtasks.isEmpty {
                                        Text("\(task.completedSubtasks)/\(task.subtasks.count) subtasks")
                                            .font(.caption)
                                            .foregroundColor(theme.textSecondary)
                                    }
                                }

                                Spacer()

                                if timerVM.linkedTaskId == task.id {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(theme.accent)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Link Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

#Preview("Timer Screen") {
    TimerViewPreviewHost()
}

private struct TimerViewPreviewHost: View {
    @StateObject private var timerVM = TimerViewModel()
    @StateObject private var taskVM = TaskViewModel()
    @StateObject private var statsVM = StatsViewModel()
    @StateObject private var themeManager = ThemeManager()

    var body: some View {
        TimerView(
            timerVM: timerVM,
            taskVM: taskVM,
            statsVM: statsVM,
            themeManager: themeManager
        )
    }
}
