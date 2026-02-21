import Foundation

struct Achievement: Identifiable, Codable {
    let id: String
    var title: String
    var description: String
    var icon: String
    var requiredValue: Int
    var currentValue: Int
    var isUnlocked: Bool
    var unlockedAt: Date?
    var tier: AchievementTier

    var progress: Double {
        guard requiredValue > 0 else { return 0 }
        return min(Double(currentValue) / Double(requiredValue), 1.0)
    }

    var isComplete: Bool { currentValue >= requiredValue }
}

enum AchievementTier: String, Codable {
    case bronze, silver, gold, platinum

    var label: String { rawValue.capitalized }

    var colorName: String {
        switch self {
        case .bronze: return "brown"
        case .silver: return "gray"
        case .gold: return "yellow"
        case .platinum: return "cyan"
        }
    }
}

struct AchievementDefinitions {
    static let all: [Achievement] = [
        // Session milestones
        Achievement(
            id: "first_session", title: "First Step",
            description: "Complete your first focus session",
            icon: "star.fill", requiredValue: 1, currentValue: 0,
            isUnlocked: false, tier: .bronze
        ),
        Achievement(
            id: "ten_sessions", title: "Getting Started",
            description: "Complete 10 focus sessions",
            icon: "flame.fill", requiredValue: 10, currentValue: 0,
            isUnlocked: false, tier: .bronze
        ),
        Achievement(
            id: "fifty_sessions", title: "Focus Warrior",
            description: "Complete 50 focus sessions",
            icon: "shield.fill", requiredValue: 50, currentValue: 0,
            isUnlocked: false, tier: .silver
        ),
        Achievement(
            id: "hundred_sessions", title: "Centurion",
            description: "Complete 100 focus sessions",
            icon: "crown.fill", requiredValue: 100, currentValue: 0,
            isUnlocked: false, tier: .gold
        ),
        Achievement(
            id: "fivehundred_sessions", title: "Focus Legend",
            description: "Complete 500 focus sessions",
            icon: "trophy.fill", requiredValue: 500, currentValue: 0,
            isUnlocked: false, tier: .platinum
        ),

        // Streak achievements
        Achievement(
            id: "streak_3", title: "On a Roll",
            description: "Maintain a 3-day streak",
            icon: "bolt.fill", requiredValue: 3, currentValue: 0,
            isUnlocked: false, tier: .bronze
        ),
        Achievement(
            id: "streak_7", title: "Week Warrior",
            description: "Maintain a 7-day streak",
            icon: "bolt.circle.fill", requiredValue: 7, currentValue: 0,
            isUnlocked: false, tier: .silver
        ),
        Achievement(
            id: "streak_30", title: "Monthly Master",
            description: "Maintain a 30-day streak",
            icon: "bolt.shield.fill", requiredValue: 30, currentValue: 0,
            isUnlocked: false, tier: .gold
        ),
        Achievement(
            id: "streak_100", title: "Unstoppable",
            description: "Maintain a 100-day streak",
            icon: "bolt.ring.closed", requiredValue: 100, currentValue: 0,
            isUnlocked: false, tier: .platinum
        ),

        // Focus time achievements
        Achievement(
            id: "focus_1hr", title: "Hour of Power",
            description: "Accumulate 1 hour of focus time",
            icon: "clock.fill", requiredValue: 60, currentValue: 0,
            isUnlocked: false, tier: .bronze
        ),
        Achievement(
            id: "focus_10hr", title: "Deep Diver",
            description: "Accumulate 10 hours of focus time",
            icon: "clock.badge.checkmark.fill", requiredValue: 600, currentValue: 0,
            isUnlocked: false, tier: .silver
        ),
        Achievement(
            id: "focus_50hr", title: "Time Lord",
            description: "Accumulate 50 hours of focus time",
            icon: "hourglass", requiredValue: 3000, currentValue: 0,
            isUnlocked: false, tier: .gold
        ),
        Achievement(
            id: "focus_100hr", title: "Grand Master",
            description: "Accumulate 100 hours of focus time",
            icon: "sparkles", requiredValue: 6000, currentValue: 0,
            isUnlocked: false, tier: .platinum
        ),

        // Task achievements
        Achievement(
            id: "tasks_5", title: "Task Tackler",
            description: "Complete 5 tasks",
            icon: "checkmark.circle.fill", requiredValue: 5, currentValue: 0,
            isUnlocked: false, tier: .bronze
        ),
        Achievement(
            id: "tasks_25", title: "Productivity Pro",
            description: "Complete 25 tasks",
            icon: "checkmark.seal.fill", requiredValue: 25, currentValue: 0,
            isUnlocked: false, tier: .silver
        ),
        Achievement(
            id: "tasks_100", title: "Task Terminator",
            description: "Complete 100 tasks",
            icon: "medal.fill", requiredValue: 100, currentValue: 0,
            isUnlocked: false, tier: .gold
        ),

        // Special achievements
        Achievement(
            id: "early_bird", title: "Early Bird",
            description: "Start a session before 7 AM",
            icon: "sunrise.fill", requiredValue: 1, currentValue: 0,
            isUnlocked: false, tier: .silver
        ),
        Achievement(
            id: "night_owl", title: "Night Owl",
            description: "Complete a session after 11 PM",
            icon: "moon.stars.fill", requiredValue: 1, currentValue: 0,
            isUnlocked: false, tier: .silver
        ),
        Achievement(
            id: "perfect_day", title: "Perfect Day",
            description: "Complete 8 sessions in one day",
            icon: "sun.max.fill", requiredValue: 8, currentValue: 0,
            isUnlocked: false, tier: .gold
        ),
    ]
}
