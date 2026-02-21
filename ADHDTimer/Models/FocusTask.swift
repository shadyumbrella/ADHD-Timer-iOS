import Foundation

struct FocusTask: Identifiable, Codable {
    let id: UUID
    var title: String
    var note: String
    var subtasks: [Subtask]
    var priority: TaskPriority
    var category: TaskCategory
    var isCompleted: Bool
    var createdAt: Date
    var completedAt: Date?
    var totalFocusTime: Int // seconds spent on this task
    var sessionsCompleted: Int

    init(
        id: UUID = UUID(),
        title: String,
        note: String = "",
        subtasks: [Subtask] = [],
        priority: TaskPriority = .medium,
        category: TaskCategory = .general,
        isCompleted: Bool = false,
        createdAt: Date = Date(),
        completedAt: Date? = nil,
        totalFocusTime: Int = 0,
        sessionsCompleted: Int = 0
    ) {
        self.id = id
        self.title = title
        self.note = note
        self.subtasks = subtasks
        self.priority = priority
        self.category = category
        self.isCompleted = isCompleted
        self.createdAt = createdAt
        self.completedAt = completedAt
        self.totalFocusTime = totalFocusTime
        self.sessionsCompleted = sessionsCompleted
    }

    var completedSubtasks: Int {
        subtasks.filter(\.isCompleted).count
    }

    var subtaskProgress: Double {
        guard !subtasks.isEmpty else { return isCompleted ? 1.0 : 0.0 }
        return Double(completedSubtasks) / Double(subtasks.count)
    }

    var formattedFocusTime: String {
        let hours = totalFocusTime / 3600
        let minutes = (totalFocusTime % 3600) / 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }
        return "\(minutes)m"
    }
}

struct Subtask: Identifiable, Codable {
    let id: UUID
    var title: String
    var isCompleted: Bool

    init(id: UUID = UUID(), title: String, isCompleted: Bool = false) {
        self.id = id
        self.title = title
        self.isCompleted = isCompleted
    }
}

enum TaskPriority: String, Codable, CaseIterable {
    case low, medium, high, urgent

    var label: String { rawValue.capitalized }

    var icon: String {
        switch self {
        case .low: return "arrow.down"
        case .medium: return "minus"
        case .high: return "arrow.up"
        case .urgent: return "exclamationmark.2"
        }
    }

    var colorName: String {
        switch self {
        case .low: return "gray"
        case .medium: return "blue"
        case .high: return "orange"
        case .urgent: return "red"
        }
    }

    var sortOrder: Int {
        switch self {
        case .urgent: return 0
        case .high: return 1
        case .medium: return 2
        case .low: return 3
        }
    }
}

enum TaskCategory: String, Codable, CaseIterable {
    case general = "General"
    case work = "Work"
    case study = "Study"
    case health = "Health"
    case creative = "Creative"
    case chores = "Chores"
    case selfCare = "Self Care"

    var icon: String {
        switch self {
        case .general: return "folder.fill"
        case .work: return "briefcase.fill"
        case .study: return "book.fill"
        case .health: return "heart.fill"
        case .creative: return "paintbrush.fill"
        case .chores: return "house.fill"
        case .selfCare: return "sparkles"
        }
    }

    var colorName: String {
        switch self {
        case .general: return "gray"
        case .work: return "blue"
        case .study: return "purple"
        case .health: return "green"
        case .creative: return "pink"
        case .chores: return "orange"
        case .selfCare: return "cyan"
        }
    }
}
