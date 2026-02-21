import Foundation

final class PersistenceService {
    static let shared = PersistenceService()

    private let defaults = UserDefaults.standard
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    private enum Keys {
        static let sessions = "saved_sessions"
        static let tasks = "saved_tasks"
        static let achievements = "saved_achievements"
        static let customPresets = "custom_presets"
        static let currentStreak = "current_streak"
        static let lastSessionDate = "last_session_date"
        static let longestStreak = "longest_streak"
        static let totalSessions = "total_sessions"
        static let totalFocusMinutes = "total_focus_minutes"
        static let dailyGoal = "daily_goal"
        static let onboardingComplete = "onboarding_complete"
    }

    private init() {}

    // MARK: - Sessions

    func saveSessions(_ sessions: [FocusSession]) {
        save(sessions, forKey: Keys.sessions)
    }

    func loadSessions() -> [FocusSession] {
        load(forKey: Keys.sessions) ?? []
    }

    func appendSession(_ session: FocusSession) {
        var sessions = loadSessions()
        sessions.append(session)
        // Keep last 1000 sessions to avoid unbounded growth
        if sessions.count > 1000 {
            sessions = Array(sessions.suffix(1000))
        }
        saveSessions(sessions)
    }

    // MARK: - Tasks

    func saveTasks(_ tasks: [FocusTask]) {
        save(tasks, forKey: Keys.tasks)
    }

    func loadTasks() -> [FocusTask] {
        load(forKey: Keys.tasks) ?? []
    }

    // MARK: - Achievements

    func saveAchievements(_ achievements: [Achievement]) {
        save(achievements, forKey: Keys.achievements)
    }

    func loadAchievements() -> [Achievement] {
        let saved: [Achievement]? = load(forKey: Keys.achievements)
        if let saved, !saved.isEmpty {
            return saved
        }
        return AchievementDefinitions.all
    }

    // MARK: - Custom Presets

    func saveCustomPresets(_ presets: [TimerPreset]) {
        save(presets, forKey: Keys.customPresets)
    }

    func loadCustomPresets() -> [TimerPreset] {
        load(forKey: Keys.customPresets) ?? []
    }

    // MARK: - Streak

    var currentStreak: Int {
        get { defaults.integer(forKey: Keys.currentStreak) }
        set { defaults.set(newValue, forKey: Keys.currentStreak) }
    }

    var longestStreak: Int {
        get { defaults.integer(forKey: Keys.longestStreak) }
        set { defaults.set(newValue, forKey: Keys.longestStreak) }
    }

    var lastSessionDate: Date? {
        get { defaults.object(forKey: Keys.lastSessionDate) as? Date }
        set { defaults.set(newValue, forKey: Keys.lastSessionDate) }
    }

    var totalSessions: Int {
        get { defaults.integer(forKey: Keys.totalSessions) }
        set { defaults.set(newValue, forKey: Keys.totalSessions) }
    }

    var totalFocusMinutes: Int {
        get { defaults.integer(forKey: Keys.totalFocusMinutes) }
        set { defaults.set(newValue, forKey: Keys.totalFocusMinutes) }
    }

    var dailyGoal: Int {
        get {
            let val = defaults.integer(forKey: Keys.dailyGoal)
            return val > 0 ? val : 4 // default 4 sessions
        }
        set { defaults.set(newValue, forKey: Keys.dailyGoal) }
    }

    var onboardingComplete: Bool {
        get { defaults.bool(forKey: Keys.onboardingComplete) }
        set { defaults.set(newValue, forKey: Keys.onboardingComplete) }
    }

    // MARK: - Streak Calculation

    func updateStreak(sessionDate: Date = Date()) {
        let calendar = Calendar.current

        if let lastDate = lastSessionDate {
            let daysBetween = calendar.dateComponents([.day], from: calendar.startOfDay(for: lastDate), to: calendar.startOfDay(for: sessionDate)).day ?? 0

            if daysBetween == 0 {
                // Same day, streak unchanged
            } else if daysBetween == 1 {
                currentStreak += 1
            } else {
                // Missed a day, reset streak
                currentStreak = 1
            }
        } else {
            currentStreak = 1
        }

        if currentStreak > longestStreak {
            longestStreak = currentStreak
        }

        lastSessionDate = sessionDate
    }

    // MARK: - Generic Helpers

    private func save<T: Codable>(_ value: T, forKey key: String) {
        if let data = try? encoder.encode(value) {
            defaults.set(data, forKey: key)
        }
    }

    private func load<T: Codable>(forKey key: String) -> T? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? decoder.decode(T.self, from: data)
    }

    // MARK: - Reset

    func resetAllData() {
        let domain = Bundle.main.bundleIdentifier ?? ""
        defaults.removePersistentDomain(forName: domain)
    }
}
