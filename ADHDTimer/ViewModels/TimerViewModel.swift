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
    @Published private(set) var timerStatus: TimerEngineSnapshot.Status = .idle

    // Custom timer
    @Published var customMinutes: Int = 25
    @Published var useCustomTime: Bool = false

    // MARK: - Private

    private var ticker: AnyCancellable?
    private var currentSession: FocusSession?
    private var engine = TimerEngine()
    private var lastPulseSecond: Int?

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

    private var autoStartBreaksEnabled: Bool {
        UserDefaults.standard.object(forKey: "auto_start_breaks") as? Bool ?? true
    }

    private var hyperfocusAlertEnabled: Bool {
        UserDefaults.standard.bool(forKey: "hyperfocus_alert_enabled")
    }

    private var hyperfocusAlertMinutes: Int {
        let minutes = UserDefaults.standard.integer(forKey: "hyperfocus_alert_minutes")
        return minutes > 0 ? minutes : 90
    }

    // MARK: - Init

    init() {
        loadDailyProgress()
        restoreActiveTimerIfNeeded()
    }

    deinit {
        ticker?.cancel()
    }

    // MARK: - Timer Controls

    func start() {
        let now = Date()

        switch engine.status {
        case .idle, .stopped, .completed:
            startFocusPhase(now: now)
            if !isRunning { return }
            haptics.timerStart()
            sounds.playTimerStart()

        case .paused:
            let transition = engine.send(.resume(now: now))
            guard transition != .unchanged else { return }
            syncFromEngine()
            startTicker()
            scheduleNotificationsForCurrentPhase()
            persistActiveTimerIfNeeded()
            haptics.timerStart()
            sounds.playTimerStart()

        case .running:
            return
        }
    }

    func pause() {
        let transition = engine.send(.pause(now: Date()))
        guard transition != .unchanged else { return }

        stopTicker()
        notifications.cancelTimerNotifications()
        notifications.cancelHyperfocusAlert()
        syncFromEngine()
        persistActiveTimerIfNeeded()
        haptics.timerPause()
    }

    func stop() {
        let now = Date()
        let interruptedDuration = elapsedInSession
        let hadActivePhase = phase != .idle
        let sessionToInterrupt = currentSession

        _ = engine.send(.stop(now: now))
        stopTicker()
        notifications.cancelTimerNotifications()
        notifications.cancelHyperfocusAlert()
        syncFromEngine()

        if hadActivePhase, phase == .focus, interruptedDuration > 0, var session = sessionToInterrupt {
            session.actualDuration = interruptedDuration
            session.wasInterrupted = true
            session.isCompleted = false
            session.completedAt = now
            persistence.appendSession(session)
        }

        resetToIdle()
        haptics.warning()
    }

    func skipPhase() {
        let transition = engine.send(.skip(now: Date()))
        guard transition != .unchanged else { return }

        stopTicker()
        notifications.cancelTimerNotifications()
        notifications.cancelHyperfocusAlert()
        syncFromEngine()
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
        _ = engine.send(.appBackgrounded(now: Date()))
        persistActiveTimerIfNeeded()
    }

    func appWillEnterForeground() {
        let transition = engine.send(.appForegrounded(now: Date()))
        syncFromEngine()

        switch transition {
        case .completed:
            stopTicker()
            notifications.cancelTimerNotifications()
            notifications.cancelHyperfocusAlert()
            phaseComplete()
        case .updated, .unchanged:
            if engine.isRunning {
                startTicker()
                scheduleNotificationsForCurrentPhase()
                persistActiveTimerIfNeeded()
            }
        }
    }

    // MARK: - Completion / Flow

    func submitMood(_ mood: SessionMood?) {
        showMoodPicker = false

        if let mood {
            var sessions = persistence.loadSessions()
            if var last = sessions.popLast() {
                last.mood = mood
                sessions.append(last)
                persistence.saveSessions(sessions)
            }
        }

        startBreakPhase(now: Date(), autoStart: autoStartBreaksEnabled)
    }

    func skipMood() {
        submitMood(nil)
    }

    func continueAfterBreak() {
        showCompletionSheet = false
        startFocusPhase(now: Date())
    }

    func finishForNow() {
        showCompletionSheet = false
        resetToIdle()
    }

    // MARK: - Private Logic

    private func startFocusPhase(now: Date) {
        phase = .focus
        showCompletionSheet = false
        showMoodPicker = false

        let focusTime = (useCustomTime ? customMinutes * 60 : selectedPreset.focusSeconds)

        totalTime = focusTime
        timeRemaining = focusTime
        elapsedInSession = 0
        lastPulseSecond = nil

        currentSession = FocusSession(
            presetName: useCustomTime ? "Custom (\(customMinutes)m)" : selectedPreset.name,
            focusDuration: focusTime,
            breakDuration: selectedPreset.breakSeconds,
            sessionNumber: currentSessionNumber,
            startedAt: now,
            linkedTaskId: linkedTaskId
        )

        _ = engine.send(.start(phase: .focus, totalSeconds: focusTime, now: now))
        syncFromEngine()
        startTicker()
        scheduleNotificationsForCurrentPhase()
        persistActiveTimerIfNeeded()
    }

    private func startBreakPhase(now: Date, autoStart: Bool) {
        let isLong = currentSessionNumber >= selectedPreset.sessionsBeforeLongBreak
        let breakPhase: TimerPhase = isLong ? .longBreak : .shortBreak
        let breakTime = isLong ? selectedPreset.longBreakSeconds : selectedPreset.breakSeconds

        phase = breakPhase
        totalTime = breakTime
        timeRemaining = breakTime
        elapsedInSession = 0
        lastPulseSecond = nil

        _ = engine.send(.start(phase: breakPhase, totalSeconds: breakTime, now: now))
        syncFromEngine()
        sounds.playBreakStart()

        if autoStart {
            startTicker()
            scheduleNotificationsForCurrentPhase()
            persistActiveTimerIfNeeded()
        } else {
            _ = engine.send(.pause(now: now))
            stopTicker()
            syncFromEngine()
            notifications.cancelTimerNotifications()
            notifications.cancelHyperfocusAlert()
            persistActiveTimerIfNeeded()
        }
    }

    private func startTicker() {
        ticker?.cancel()
        ticker = Timer.publish(every: 0.5, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.tick()
            }
    }

    private func stopTicker() {
        ticker?.cancel()
        ticker = nil
    }

    private func tick() {
        let transition = engine.send(.tick(now: Date()))
        syncFromEngine()

        if case .completed = transition {
            stopTicker()
            notifications.cancelTimerNotifications()
            notifications.cancelHyperfocusAlert()
            phaseComplete()
            return
        }

        maybePulseForFinalCountdown()
        persistActiveTimerIfNeeded()
    }

    private func maybePulseForFinalCountdown() {
        guard isRunning, timeRemaining > 0, timeRemaining <= 5 else {
            lastPulseSecond = nil
            return
        }
        guard lastPulseSecond != timeRemaining else { return }
        lastPulseSecond = timeRemaining

        withAnimation(.easeInOut(duration: 0.25)) {
            isPulsing = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { [weak self] in
            self?.isPulsing = false
        }
        haptics.tick()
    }

    private func phaseComplete() {
        stopTicker()
        notifications.cancelTimerNotifications()
        notifications.cancelHyperfocusAlert()
        clearPersistedActiveTimer()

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

        syncFromEngine()
    }

    private func completeFocusSession() {
        guard var session = currentSession else { return }

        let actualDuration = min(totalTime, max(elapsedInSession, totalTime - timeRemaining))
        session.actualDuration = actualDuration
        session.isCompleted = true
        session.completedAt = Date()
        persistence.appendSession(session)

        persistence.totalSessions += 1
        persistence.totalFocusMinutes += max(0, actualDuration / 60)
        persistence.updateStreak()

        dailySessionsCompleted += 1
        showMoodPicker = true
    }

    private func completeBreak() {
        if phase == .longBreak {
            currentSessionNumber = 1
        } else {
            currentSessionNumber += 1
        }

        showCompletionSheet = true
    }

    private func resetToIdle() {
        _ = engine.send(.reset(now: Date()))
        phase = .idle
        timeRemaining = 0
        totalTime = 0
        elapsedInSession = 0
        currentSession = nil
        isRunning = false
        isPulsing = false
        lastPulseSecond = nil
        timerStatus = .idle
        clearPersistedActiveTimer()
    }

    private func syncFromEngine() {
        timerStatus = engine.status
        isRunning = engine.isRunning
        totalTime = engine.totalSeconds
        timeRemaining = engine.remainingSeconds
        elapsedInSession = engine.elapsedSeconds
        if engine.phase != .idle {
            phase = engine.phase
        }
    }

    private func scheduleNotificationsForCurrentPhase() {
        guard isRunning, phase != .idle, timeRemaining > 0 else { return }

        notifications.cancelTimerNotifications()
        notifications.cancelHyperfocusAlert()
        notifications.scheduleTimerComplete(in: TimeInterval(timeRemaining), phase: phase)

        if phase == .focus, hyperfocusAlertEnabled {
            let thresholdSeconds = hyperfocusAlertMinutes * 60
            if thresholdSeconds > 0 && thresholdSeconds < timeRemaining {
                notifications.scheduleHyperfocusAlert(afterMinutes: hyperfocusAlertMinutes)
            }
        }
    }

    private func persistActiveTimerIfNeeded() {
        guard phase != .idle, [.running, .paused].contains(engine.status) else {
            clearPersistedActiveTimer()
            return
        }

        let snapshot = ActiveTimerStateSnapshot(
            engine: engine.snapshot,
            selectedPreset: selectedPreset,
            linkedTaskId: linkedTaskId,
            currentSessionNumber: currentSessionNumber,
            useCustomTime: useCustomTime,
            customMinutes: customMinutes,
            currentSession: currentSession
        )
        persistence.saveActiveTimerSnapshot(snapshot)
    }

    private func clearPersistedActiveTimer() {
        persistence.clearActiveTimerSnapshot()
    }

    private func restoreActiveTimerIfNeeded() {
        guard let saved = persistence.loadActiveTimerSnapshot() else { return }

        selectedPreset = saved.selectedPreset
        linkedTaskId = saved.linkedTaskId
        currentSessionNumber = max(saved.currentSessionNumber, 1)
        useCustomTime = saved.useCustomTime
        customMinutes = saved.customMinutes
        currentSession = saved.currentSession
        showCompletionSheet = false
        showMoodPicker = false

        engine = TimerEngine(snapshot: saved.engine)
        syncFromEngine()

        switch engine.status {
        case .running:
            let transition = engine.send(.appForegrounded(now: Date()))
            syncFromEngine()
            if case .completed = transition {
                phaseComplete()
            } else {
                startTicker()
                scheduleNotificationsForCurrentPhase()
                persistActiveTimerIfNeeded()
            }
        case .paused:
            persistActiveTimerIfNeeded()
        case .idle, .completed, .stopped:
            clearPersistedActiveTimer()
            if engine.status != .idle {
                resetToIdle()
            }
        }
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
