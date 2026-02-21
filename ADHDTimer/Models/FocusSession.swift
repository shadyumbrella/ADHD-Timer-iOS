import Foundation

struct FocusSession: Identifiable, Codable {
    let id: UUID
    var presetName: String
    var focusDuration: Int // seconds planned
    var actualDuration: Int // seconds actually focused
    var breakDuration: Int
    var sessionNumber: Int
    var isCompleted: Bool
    var wasInterrupted: Bool
    var startedAt: Date
    var completedAt: Date?
    var linkedTaskId: UUID?
    var mood: SessionMood?

    init(
        id: UUID = UUID(),
        presetName: String,
        focusDuration: Int,
        breakDuration: Int,
        sessionNumber: Int = 1,
        isCompleted: Bool = false,
        wasInterrupted: Bool = false,
        startedAt: Date = Date(),
        completedAt: Date? = nil,
        linkedTaskId: UUID? = nil,
        mood: SessionMood? = nil
    ) {
        self.id = id
        self.presetName = presetName
        self.focusDuration = focusDuration
        self.actualDuration = 0
        self.breakDuration = breakDuration
        self.sessionNumber = sessionNumber
        self.isCompleted = isCompleted
        self.wasInterrupted = wasInterrupted
        self.startedAt = startedAt
        self.completedAt = completedAt
        self.linkedTaskId = linkedTaskId
        self.mood = mood
    }

    var completionPercentage: Double {
        guard focusDuration > 0 else { return 0 }
        return min(Double(actualDuration) / Double(focusDuration), 1.0)
    }

    var formattedDuration: String {
        let minutes = actualDuration / 60
        let seconds = actualDuration % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    var dayKey: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: startedAt)
    }
}

enum SessionMood: String, Codable, CaseIterable {
    case great = "great"
    case good = "good"
    case okay = "okay"
    case struggling = "struggling"
    case rough = "rough"

    var emoji: String {
        switch self {
        case .great: return "🔥"
        case .good: return "😊"
        case .okay: return "😐"
        case .struggling: return "😤"
        case .rough: return "😵"
        }
    }

    var label: String {
        switch self {
        case .great: return "On Fire"
        case .good: return "Good"
        case .okay: return "Okay"
        case .struggling: return "Struggling"
        case .rough: return "Rough"
        }
    }
}

enum TimerPhase: String, Codable {
    case focus
    case shortBreak
    case longBreak
    case idle

    var label: String {
        switch self {
        case .focus: return "Focus Time"
        case .shortBreak: return "Short Break"
        case .longBreak: return "Long Break"
        case .idle: return "Ready"
        }
    }
}
