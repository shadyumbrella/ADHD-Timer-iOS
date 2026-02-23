import Foundation

final class PersistenceService {
    static let shared = PersistenceService()

    private let defaults = UserDefaults.standard
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    private let currentSchemaVersion = 1

    private enum Keys {
        static let schemaVersion = "schema_version"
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
        static let activeTimerSnapshot = "active_timer_snapshot"
    }

    private enum SettingKeys {
        static let selectedTheme = "selected_theme"
        static let soundsEnabled = "sounds_enabled"
        static let hapticsEnabled = "haptics_enabled"
        static let autoStartBreaks = "auto_start_breaks"
        static let showEncouragement = "show_encouragement"
        static let hyperfocusAlertEnabled = "hyperfocus_alert_enabled"
        static let hyperfocusAlertMinutes = "hyperfocus_alert_minutes"
        static let dailyReminderEnabled = "daily_reminder_enabled"
        static let dailyReminderHour = "daily_reminder_hour"
        static let dailyReminderMinute = "daily_reminder_minute"
        static let timerCompleteNotificationsEnabled = "timer_complete_notifications_enabled"
        static let respectSilentMode = "respect_silent_mode"
    }

    private init() {
        registerDefaults()
        migrateIfNeeded()
    }

    // MARK: - Sessions

    func saveSessions(_ sessions: [FocusSession]) {
        save(normalizedSessions(sessions), forKey: Keys.sessions)
    }

    func loadSessions() -> [FocusSession] {
        normalizedSessions(load(forKey: Keys.sessions) ?? [])
    }

    func appendSession(_ session: FocusSession) {
        var sessions = loadSessions()
        if let index = sessions.firstIndex(where: { $0.id == session.id }) {
            sessions[index] = session
        } else {
            sessions.append(session)
        }
        // Keep last 1000 sessions to avoid unbounded growth
        if sessions.count > 1000 {
            sessions = Array(sessions.suffix(1000))
        }
        saveSessions(sessions)
    }

    // MARK: - Tasks

    func saveTasks(_ tasks: [FocusTask]) {
        save(normalizedTasks(tasks), forKey: Keys.tasks)
    }

    func loadTasks() -> [FocusTask] {
        normalizedTasks(load(forKey: Keys.tasks) ?? [])
    }

    // MARK: - Achievements

    func saveAchievements(_ achievements: [Achievement]) {
        save(normalizedAchievements(achievements), forKey: Keys.achievements)
    }

    func loadAchievements() -> [Achievement] {
        let saved: [Achievement]? = load(forKey: Keys.achievements)
        if let saved, !saved.isEmpty {
            return mergedAchievements(withSaved: normalizedAchievements(saved))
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

    // MARK: - Active Timer Snapshot

    func saveActiveTimerSnapshot(_ snapshot: ActiveTimerStateSnapshot) {
        save(snapshot, forKey: Keys.activeTimerSnapshot)
    }

    func loadActiveTimerSnapshot() -> ActiveTimerStateSnapshot? {
        load(forKey: Keys.activeTimerSnapshot)
    }

    func clearActiveTimerSnapshot() {
        defaults.removeObject(forKey: Keys.activeTimerSnapshot)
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
        let keysToRemove = [
            Keys.sessions,
            Keys.tasks,
            Keys.achievements,
            Keys.customPresets,
            Keys.currentStreak,
            Keys.lastSessionDate,
            Keys.longestStreak,
            Keys.totalSessions,
            Keys.totalFocusMinutes,
            Keys.dailyGoal,
            Keys.onboardingComplete,
            Keys.activeTimerSnapshot,
            SettingKeys.selectedTheme,
            SettingKeys.soundsEnabled,
            SettingKeys.hapticsEnabled,
            SettingKeys.autoStartBreaks,
            SettingKeys.showEncouragement,
            SettingKeys.hyperfocusAlertEnabled,
            SettingKeys.hyperfocusAlertMinutes,
            SettingKeys.dailyReminderEnabled,
            SettingKeys.dailyReminderHour,
            SettingKeys.dailyReminderMinute,
            SettingKeys.timerCompleteNotificationsEnabled,
            SettingKeys.respectSilentMode,
        ]
        keysToRemove.forEach { defaults.removeObject(forKey: $0) }
        registerDefaults()
        defaults.set(currentSchemaVersion, forKey: Keys.schemaVersion)
    }

    // MARK: - Migrations / Defaults

    private func registerDefaults() {
        defaults.register(defaults: [
            Keys.dailyGoal: 4,
            SettingKeys.soundsEnabled: true,
            SettingKeys.hapticsEnabled: true,
            SettingKeys.autoStartBreaks: true,
            SettingKeys.showEncouragement: true,
            SettingKeys.hyperfocusAlertEnabled: false,
            SettingKeys.hyperfocusAlertMinutes: 90,
            SettingKeys.dailyReminderEnabled: false,
            SettingKeys.dailyReminderHour: 9,
            SettingKeys.dailyReminderMinute: 0,
            SettingKeys.timerCompleteNotificationsEnabled: false,
            SettingKeys.respectSilentMode: true,
        ])
    }

    private func migrateIfNeeded() {
        let storedVersion = defaults.integer(forKey: Keys.schemaVersion)
        guard storedVersion < currentSchemaVersion else { return }

        // v1 migration is lightweight: normalize persisted arrays and establish schema version.
        if let sessions: [FocusSession] = load(forKey: Keys.sessions) {
            save(normalizedSessions(sessions), forKey: Keys.sessions)
        }
        if let tasks: [FocusTask] = load(forKey: Keys.tasks) {
            save(normalizedTasks(tasks), forKey: Keys.tasks)
        }
        if let achievements: [Achievement] = load(forKey: Keys.achievements) {
            save(normalizedAchievements(achievements), forKey: Keys.achievements)
        }

        defaults.set(currentSchemaVersion, forKey: Keys.schemaVersion)
    }

    // MARK: - Normalization

    private func normalizedSessions(_ sessions: [FocusSession]) -> [FocusSession] {
        var seen = Set<UUID>()
        var normalized: [FocusSession] = []
        for session in sessions {
            guard seen.insert(session.id).inserted else { continue }
            normalized.append(session)
        }
        normalized.sort { lhs, rhs in
            if lhs.startedAt == rhs.startedAt {
                return lhs.id.uuidString < rhs.id.uuidString
            }
            return lhs.startedAt < rhs.startedAt
        }
        return normalized
    }

    private func normalizedTasks(_ tasks: [FocusTask]) -> [FocusTask] {
        var seen = Set<UUID>()
        var normalized: [FocusTask] = []
        for task in tasks {
            guard seen.insert(task.id).inserted else { continue }
            normalized.append(task)
        }
        normalized.sort { lhs, rhs in
            if lhs.createdAt == rhs.createdAt {
                return lhs.id.uuidString < rhs.id.uuidString
            }
            return lhs.createdAt < rhs.createdAt
        }
        return normalized
    }

    private func normalizedAchievements(_ achievements: [Achievement]) -> [Achievement] {
        var seen = Set<String>()
        var normalized: [Achievement] = []
        for achievement in achievements {
            guard seen.insert(achievement.id).inserted else { continue }
            normalized.append(achievement)
        }
        let order = Dictionary(uniqueKeysWithValues: AchievementDefinitions.all.enumerated().map { ($1.id, $0) })
        normalized.sort { lhs, rhs in
            (order[lhs.id] ?? Int.max) < (order[rhs.id] ?? Int.max)
        }
        return normalized
    }

    private func mergedAchievements(withSaved saved: [Achievement]) -> [Achievement] {
        let savedById = Dictionary(uniqueKeysWithValues: saved.map { ($0.id, $0) })
        return AchievementDefinitions.all.map { def in
            savedById[def.id] ?? def
        }
    }
}
