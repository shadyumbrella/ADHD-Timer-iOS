import Foundation
import SwiftUI

@MainActor
final class StatsViewModel: ObservableObject {

    @Published var sessions: [FocusSession] = []
    @Published var achievements: [Achievement] = []
    @Published var selectedTimeRange: TimeRange = .week
    @Published var newlyUnlockedAchievement: Achievement?

    private let persistence = PersistenceService.shared
    private let haptics = HapticService.shared

    init() {
        reload()
    }

    func reload() {
        sessions = persistence.loadSessions()
        achievements = persistence.loadAchievements()
        checkAchievements()
    }

    // MARK: - Stats

    var totalSessions: Int { persistence.totalSessions }
    var totalFocusMinutes: Int { persistence.totalFocusMinutes }
    var currentStreak: Int { persistence.currentStreak }
    var longestStreak: Int { persistence.longestStreak }

    var totalFocusFormatted: String {
        let hours = totalFocusMinutes / 60
        let mins = totalFocusMinutes % 60
        if hours > 0 {
            return "\(hours)h \(mins)m"
        }
        return "\(mins)m"
    }

    var averageSessionMinutes: Int {
        guard totalSessions > 0 else { return 0 }
        return totalFocusMinutes / totalSessions
    }

    var completedSessions: [FocusSession] {
        sessions.filter(\.isCompleted)
    }

    // MARK: - Time Range Filtering

    var filteredSessions: [FocusSession] {
        let calendar = Calendar.current
        let now = Date()

        return completedSessions.filter { session in
            switch selectedTimeRange {
            case .today:
                return calendar.isDateInToday(session.startedAt)
            case .week:
                guard let weekAgo = calendar.date(byAdding: .day, value: -7, to: now) else { return false }
                return session.startedAt >= weekAgo
            case .month:
                guard let monthAgo = calendar.date(byAdding: .month, value: -1, to: now) else { return false }
                return session.startedAt >= monthAgo
            case .allTime:
                return true
            }
        }
    }

    var filteredFocusMinutes: Int {
        filteredSessions.reduce(0) { $0 + ($1.actualDuration / 60) }
    }

    var filteredSessionCount: Int {
        filteredSessions.count
    }

    // MARK: - Weekly Chart Data

    var weeklyData: [(day: String, minutes: Int)] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        var data: [(String, Int)] = []

        let dayFormatter = DateFormatter()
        dayFormatter.dateFormat = "EEE"

        for i in (0..<7).reversed() {
            guard let date = calendar.date(byAdding: .day, value: -i, to: today) else { continue }
            let dayStr = dayFormatter.string(from: date)

            let minutes = completedSessions
                .filter { calendar.startOfDay(for: $0.startedAt) == date }
                .reduce(0) { $0 + ($1.actualDuration / 60) }

            data.append((dayStr, minutes))
        }

        return data
    }

    var maxWeeklyMinutes: Int {
        max(weeklyData.map(\.minutes).max() ?? 0, 1)
    }

    // MARK: - Mood Distribution

    var moodDistribution: [(mood: SessionMood, count: Int)] {
        var counts: [SessionMood: Int] = [:]
        for session in completedSessions {
            if let mood = session.mood {
                counts[mood, default: 0] += 1
            }
        }
        return SessionMood.allCases.compactMap { mood in
            guard let count = counts[mood], count > 0 else { return nil }
            return (mood, count)
        }
    }

    // MARK: - Achievements

    func checkAchievements() {
        let totalSess = persistence.totalSessions
        let streak = persistence.currentStreak
        let focusMins = persistence.totalFocusMinutes
        let completedTasks = persistence.loadTasks().filter(\.isCompleted).count

        let calendar = Calendar.current
        let todaySessions = completedSessions.filter { calendar.isDateInToday($0.startedAt) }
        let hasEarlySession = completedSessions.contains { session in
            let hour = calendar.component(.hour, from: session.startedAt)
            return hour < 7
        }
        let hasLateSession = completedSessions.contains { session in
            let hour = calendar.component(.hour, from: session.completedAt ?? session.startedAt)
            return hour >= 23
        }

        for i in achievements.indices {
            let old = achievements[i]
            guard !old.isUnlocked else { continue }

            switch old.id {
            // Session milestones
            case "first_session": achievements[i].currentValue = totalSess
            case "ten_sessions": achievements[i].currentValue = totalSess
            case "fifty_sessions": achievements[i].currentValue = totalSess
            case "hundred_sessions": achievements[i].currentValue = totalSess
            case "fivehundred_sessions": achievements[i].currentValue = totalSess

            // Streaks
            case "streak_3": achievements[i].currentValue = streak
            case "streak_7": achievements[i].currentValue = streak
            case "streak_30": achievements[i].currentValue = streak
            case "streak_100": achievements[i].currentValue = streak

            // Focus time (stored in minutes)
            case "focus_1hr": achievements[i].currentValue = focusMins
            case "focus_10hr": achievements[i].currentValue = focusMins
            case "focus_50hr": achievements[i].currentValue = focusMins
            case "focus_100hr": achievements[i].currentValue = focusMins

            // Tasks
            case "tasks_5": achievements[i].currentValue = completedTasks
            case "tasks_25": achievements[i].currentValue = completedTasks
            case "tasks_100": achievements[i].currentValue = completedTasks

            // Special
            case "early_bird": achievements[i].currentValue = hasEarlySession ? 1 : 0
            case "night_owl": achievements[i].currentValue = hasLateSession ? 1 : 0
            case "perfect_day": achievements[i].currentValue = todaySessions.count

            default: break
            }

            if achievements[i].isComplete && !achievements[i].isUnlocked {
                achievements[i].isUnlocked = true
                achievements[i].unlockedAt = Date()
                newlyUnlockedAchievement = achievements[i]
                haptics.achievementUnlocked()
            }
        }

        persistence.saveAchievements(achievements)
    }

    var unlockedCount: Int {
        achievements.filter(\.isUnlocked).count
    }

    var totalAchievements: Int {
        achievements.count
    }

    func dismissAchievement() {
        newlyUnlockedAchievement = nil
    }
}

enum TimeRange: String, CaseIterable {
    case today = "Today"
    case week = "Week"
    case month = "Month"
    case allTime = "All Time"
}
