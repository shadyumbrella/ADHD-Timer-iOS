import Foundation

enum TimerEngineCompletionReason: String, Codable, Equatable {
    case elapsed
    case skipped
    case manualFinish
}

enum TimerEngineTransition: Equatable {
    case unchanged
    case updated
    case completed(TimerEngineCompletionReason)
}

enum TimerEngineEvent {
    case start(phase: TimerPhase, totalSeconds: Int, now: Date)
    case pause(now: Date)
    case resume(now: Date)
    case stop(now: Date)
    case skip(now: Date)
    case finish(now: Date)
    case tick(now: Date)
    case appBackgrounded(now: Date)
    case appForegrounded(now: Date)
    case reset(now: Date)
}

struct TimerEngineSnapshot: Codable, Equatable {
    enum Status: String, Codable {
        case idle
        case running
        case paused
        case completed
        case stopped
    }

    var status: Status
    var phase: TimerPhase
    var totalSeconds: Int
    var remainingSeconds: Int
    var sessionStartDate: Date?
    var expectedEndDate: Date?
    var backgroundedAt: Date?
    var lastUpdatedAt: Date

    static func idle(now: Date = Date()) -> TimerEngineSnapshot {
        TimerEngineSnapshot(
            status: .idle,
            phase: .idle,
            totalSeconds: 0,
            remainingSeconds: 0,
            sessionStartDate: nil,
            expectedEndDate: nil,
            backgroundedAt: nil,
            lastUpdatedAt: now
        )
    }
}

struct TimerEngine {
    private(set) var snapshot: TimerEngineSnapshot

    init(snapshot: TimerEngineSnapshot = .idle()) {
        self.snapshot = snapshot
    }

    var status: TimerEngineSnapshot.Status { snapshot.status }
    var phase: TimerPhase { snapshot.phase }
    var totalSeconds: Int { snapshot.totalSeconds }
    var remainingSeconds: Int { snapshot.remainingSeconds }
    var elapsedSeconds: Int { max(0, snapshot.totalSeconds - snapshot.remainingSeconds) }
    var isRunning: Bool { snapshot.status == .running }

    mutating func send(_ event: TimerEngineEvent) -> TimerEngineTransition {
        switch event {
        case let .start(phase, totalSeconds, now):
            guard phase != .idle, totalSeconds > 0 else { return .unchanged }
            snapshot = TimerEngineSnapshot(
                status: .running,
                phase: phase,
                totalSeconds: totalSeconds,
                remainingSeconds: totalSeconds,
                sessionStartDate: now,
                expectedEndDate: now.addingTimeInterval(TimeInterval(totalSeconds)),
                backgroundedAt: nil,
                lastUpdatedAt: now
            )
            return .updated

        case let .pause(now):
            guard snapshot.status == .running else { return .unchanged }
            let syncResult = synchronizeRunning(now: now)
            if case .completed = syncResult { return syncResult }
            snapshot.status = .paused
            snapshot.expectedEndDate = nil
            snapshot.backgroundedAt = nil
            snapshot.lastUpdatedAt = now
            return .updated

        case let .resume(now):
            guard snapshot.status == .paused, snapshot.remainingSeconds > 0, snapshot.phase != .idle else {
                return .unchanged
            }
            snapshot.status = .running
            if snapshot.sessionStartDate == nil {
                snapshot.sessionStartDate = now
            }
            snapshot.expectedEndDate = now.addingTimeInterval(TimeInterval(snapshot.remainingSeconds))
            snapshot.backgroundedAt = nil
            snapshot.lastUpdatedAt = now
            return .updated

        case let .stop(now):
            guard snapshot.status != .idle else { return .unchanged }
            if snapshot.status == .running {
                _ = synchronizeRunning(now: now)
            }
            snapshot.status = .stopped
            snapshot.expectedEndDate = nil
            snapshot.backgroundedAt = nil
            snapshot.lastUpdatedAt = now
            return .updated

        case let .skip(now):
            return complete(reason: .skipped, now: now)

        case let .finish(now):
            return complete(reason: .manualFinish, now: now)

        case let .tick(now):
            guard snapshot.status == .running else { return .unchanged }
            return synchronizeRunning(now: now)

        case let .appBackgrounded(now):
            snapshot.backgroundedAt = now
            snapshot.lastUpdatedAt = now
            return .updated

        case let .appForegrounded(now):
            snapshot.backgroundedAt = nil
            snapshot.lastUpdatedAt = now
            guard snapshot.status == .running else { return .updated }
            return synchronizeRunning(now: now)

        case let .reset(now):
            snapshot = .idle(now: now)
            return .updated
        }
    }

    private mutating func synchronizeRunning(now: Date) -> TimerEngineTransition {
        guard snapshot.status == .running else { return .unchanged }

        if snapshot.expectedEndDate == nil {
            snapshot.expectedEndDate = now.addingTimeInterval(TimeInterval(snapshot.remainingSeconds))
        }

        let newRemaining = remainingSeconds(from: snapshot.expectedEndDate, now: now)
        let didChange = newRemaining != snapshot.remainingSeconds
        snapshot.remainingSeconds = newRemaining
        snapshot.lastUpdatedAt = now

        if newRemaining == 0 {
            snapshot.status = .completed
            snapshot.expectedEndDate = nil
            snapshot.backgroundedAt = nil
            return .completed(.elapsed)
        }

        return didChange ? .updated : .unchanged
    }

    private mutating func complete(reason: TimerEngineCompletionReason, now: Date) -> TimerEngineTransition {
        guard snapshot.phase != .idle else { return .unchanged }
        if snapshot.status == .running {
            _ = synchronizeRunning(now: now)
        }
        snapshot.remainingSeconds = 0
        snapshot.status = .completed
        snapshot.expectedEndDate = nil
        snapshot.backgroundedAt = nil
        snapshot.lastUpdatedAt = now
        return .completed(reason)
    }

    private func remainingSeconds(from endDate: Date?, now: Date) -> Int {
        guard let endDate else { return snapshot.remainingSeconds }
        let delta = endDate.timeIntervalSince(now)
        if delta <= 0 { return 0 }
        return max(0, Int(ceil(delta)))
    }
}

struct ActiveTimerStateSnapshot: Codable {
    var engine: TimerEngineSnapshot
    var selectedPreset: TimerPreset
    var linkedTaskId: UUID?
    var currentSessionNumber: Int
    var useCustomTime: Bool
    var customMinutes: Int
    var currentSession: FocusSession?
}
