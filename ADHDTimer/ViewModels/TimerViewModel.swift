import Foundation
import Combine
import SwiftUI

@MainActor
final class TimerViewModel: ObservableObject {

    // MARK: - Published State

    @Published var phase: TimerPhase = .idle
    @Published var timeRemaining: Int = 0
    @Published var totalTime: Int = 0
    @Published var isRunning: Bool = false
    @Published var currentSessionNumber: Int = 1
    @Published var selectedPreset: TimerPreset = .pomodoro
    @Published var linkedTaskId: UUID?
    @Published var showCompletionSheet: Bool = false
    @Published var showMoodPicker: Bool = false
    @Published var elapsedInSession: Int = 0
    @Published var dailySessionsCompleted: Int = 0
    @Published var isPulsing: Bool = false

    // Custom timer
    @Published var customMinutes: Int = 25
    @Published var useCustomTime: Bool = false

    // MARK: - Private

    private var timer: AnyCancellable?
    private var currentSession: FocusSession?
    private var backgroundDate: Date?
    private let persistence = PersistenceService.shared
    private let notifications = NotificationService.shared
    private let haptics = HapticService.shared
    private let sounds = SoundService.shared

    // MARK: - Computed

    var progress: Double {
        guard totalTime > 0 else { return 0 }
        return 1.0 - (Double(timeRemaining) / Double(totalTime))
    }

    var formattedTime: String {
        let minutes = timeRemaining / 60
        let seconds = timeRemaining % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    var phaseLabel: String {
        switch phase {
        case .idle: return "Ready to Focus"
        case .focus: return "Focus Time"
        case .shortBreak: return "Short Break"
        case .longBreak: return "Long Break"
        }
    }

    var sessionProgressText: String {
        "\(currentSessionNumber) of \(selectedPreset.sessionsBeforeLongBreak)"
    }

    var dailyGoalProgress: Double {
        let goal = persistence.dailyGoal
        guard goal > 0 else { return 0 }
        return min(Double(dailySessionsCompleted) / Double(goal), 1.0)
    }

    var isBreak: Bool {
        phase == .shortBreak || phase == .longBreak
    }

    // MARK: - Init

    init() {
        loadDailyProgress()
        notifications.requestPermission()
    }

    // MARK: - Timer Controls

    func start() {
        if phase == .idle {
            startFocusPhase()
        }
        resumeTimer()
        haptics.timerStart()
        sounds.playTimerStart()
    }

    func pause() {
        isRunning = false
        timer?.cancel()
        timer = nil
        notifications.cancelTimerNotifications()
        haptics.timerPause()
    }

    func stop() {
        let wasRunning = phase != .idle

        timer?.cancel()
        timer = nil
        isRunning = false
        notifications.cancelTimerNotifications()

        if wasRunning, let session = currentSession {
            var finishedSession = session
            finishedSession.actualDuration = elapsedInSession
            finishedSession.wasInterrupted = true
            finishedSession.isCompleted = false
            finishedSession.completedAt = Date()
            persistence.appendSession(finishedSession)
        }

        resetToIdle()
        haptics.warning()
    }

    func skipPhase() {
        timer?.cancel()
        timer = nil
        notifications.cancelTimerNotifications()
        phaseComplete()
    }

    func selectPreset(_ preset: TimerPreset) {
        guard phase == .idle else { return }
        selectedPreset = preset
        useCustomTime = false
        haptics.buttonTap()
    }

    func setCustomTime(minutes: Int) {
        guard phase == .idle else { return }
        customMinutes = max(1, min(minutes, 180))
        useCustomTime = true
        haptics.buttonTap()
    }

    // MARK: - Background Support

    func appDidEnterBackground() {
        backgroundDate = Date()
    }

    func appWillEnterForeground() {
        guard let bg = backgroundDate, isRunning else {
            backgroundDate = nil
            return
        }

        let elapsed = Int(Date().timeIntervalSince(bg))
        backgroundDate = nil

        if elapsed >= timeRemaining {
            timeRemaining = 0
            elapsedInSession += timeRemaining
            phaseComplete()
        } else {
            timeRemaining -= elapsed
            elapsedInSession += elapsed
        }
    }

    // MARK: - Private Logic

    private func startFocusPhase() {
        phase = .focus

        let focusTime: Int
        if useCustomTime {
            focusTime = customMinutes * 60
        } else {
            focusTime = selectedPreset.focusSeconds
        }

        totalTime = focusTime
        timeRemaining = focusTime
        elapsedInSession = 0

        currentSession = FocusSession(
            presetName: useCustomTime ? "Custom (\(customMinutes)m)" : selectedPreset.name,
            focusDuration: focusTime,
            breakDuration: selectedPreset.breakSeconds,
            sessionNumber: currentSessionNumber,
            startedAt: Date(),
            linkedTaskId: linkedTaskId
        )

        notifications.scheduleTimerComplete(in: TimeInterval(focusTime), phase: .focus)
    }

    private func startBreakPhase() {
        let isLong = currentSessionNumber >= selectedPreset.sessionsBeforeLongBreak
        phase = isLong ? .longBreak : .shortBreak

        let breakTime = isLong ? selectedPreset.longBreakSeconds : selectedPreset.breakSeconds
        totalTime = breakTime
        timeRemaining = breakTime
        elapsedInSession = 0

        sounds.playBreakStart()
        notifications.scheduleTimerComplete(in: TimeInterval(breakTime), phase: phase)
    }

    private func resumeTimer() {
        isRunning = true
        timer?.cancel()

        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.tick()
            }
    }

    private func tick() {
        guard timeRemaining > 0 else {
            phaseComplete()
            return
        }

        timeRemaining -= 1
        elapsedInSession += 1

        // Pulse effect in last 5 seconds
        if timeRemaining <= 5 && timeRemaining > 0 {
            withAnimation(.easeInOut(duration: 0.3)) {
                isPulsing = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
                self?.isPulsing = false
            }
            haptics.tick()
        }
    }

    private func phaseComplete() {
        timer?.cancel()
        timer = nil
        isRunning = false
        haptics.timerComplete()
        sounds.playTimerComplete()

        switch phase {
        case .focus:
            completeFocusSession()
        case .shortBreak, .longBreak:
            completeBreak()
        case .idle:
            break
        }
    }

    private func completeFocusSession() {
        guard var session = currentSession else { return }

        session.actualDuration = totalTime
        session.isCompleted = true
        session.completedAt = Date()
        persistence.appendSession(session)

        persistence.totalSessions += 1
        persistence.totalFocusMinutes += totalTime / 60
        persistence.updateStreak()

        dailySessionsCompleted += 1
        showMoodPicker = true
    }

    func submitMood(_ mood: SessionMood?) {
        showMoodPicker = false

        // Update last session with mood if provided
        if let mood {
            var sessions = persistence.loadSessions()
            if var last = sessions.popLast() {
                last.mood = mood
                sessions.append(last)
                persistence.saveSessions(sessions)
            }
        }

        // Transition to break
        startBreakPhase()
        resumeTimer()
    }

    func skipMood() {
        submitMood(nil)
    }

    private func completeBreak() {
        if phase == .longBreak {
            currentSessionNumber = 1
        } else {
            currentSessionNumber += 1
        }

        showCompletionSheet = true
    }

    func continueAfterBreak() {
        showCompletionSheet = false
        startFocusPhase()
        resumeTimer()
    }

    func finishForNow() {
        showCompletionSheet = false
        resetToIdle()
    }

    private func resetToIdle() {
        phase = .idle
        timeRemaining = 0
        totalTime = 0
        elapsedInSession = 0
        currentSession = nil
        isRunning = false
    }

    private func loadDailyProgress() {
        let sessions = persistence.loadSessions()
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())

        dailySessionsCompleted = sessions.filter { session in
            session.isCompleted && calendar.startOfDay(for: session.startedAt) == today
        }.count
    }
}
