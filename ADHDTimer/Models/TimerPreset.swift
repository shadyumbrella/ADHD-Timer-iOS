import Foundation

struct TimerPreset: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var focusMinutes: Int
    var breakMinutes: Int
    var sessionsBeforeLongBreak: Int
    var longBreakMinutes: Int
    var icon: String
    var colorName: String

    init(
        id: UUID = UUID(),
        name: String,
        focusMinutes: Int,
        breakMinutes: Int,
        sessionsBeforeLongBreak: Int = 4,
        longBreakMinutes: Int = 15,
        icon: String = "timer",
        colorName: String = "blue"
    ) {
        self.id = id
        self.name = name
        self.focusMinutes = focusMinutes
        self.breakMinutes = breakMinutes
        self.sessionsBeforeLongBreak = sessionsBeforeLongBreak
        self.longBreakMinutes = longBreakMinutes
        self.icon = icon
        self.colorName = colorName
    }

    var focusSeconds: Int { focusMinutes * 60 }
    var breakSeconds: Int { breakMinutes * 60 }
    var longBreakSeconds: Int { longBreakMinutes * 60 }

    static let pomodoro = TimerPreset(
        name: "Pomodoro",
        focusMinutes: 25,
        breakMinutes: 5,
        sessionsBeforeLongBreak: 4,
        longBreakMinutes: 15,
        icon: "tomato.fill",
        colorName: "red"
    )

    static let shortSprint = TimerPreset(
        name: "Short Sprint",
        focusMinutes: 10,
        breakMinutes: 2,
        sessionsBeforeLongBreak: 6,
        longBreakMinutes: 10,
        icon: "hare.fill",
        colorName: "orange"
    )

    static let deepFocus = TimerPreset(
        name: "Deep Focus",
        focusMinutes: 45,
        breakMinutes: 10,
        sessionsBeforeLongBreak: 3,
        longBreakMinutes: 20,
        icon: "brain.head.profile",
        colorName: "purple"
    )

    static let quickTask = TimerPreset(
        name: "Quick Task",
        focusMinutes: 5,
        breakMinutes: 1,
        sessionsBeforeLongBreak: 8,
        longBreakMinutes: 5,
        icon: "bolt.fill",
        colorName: "yellow"
    )

    static let flowState = TimerPreset(
        name: "Flow State",
        focusMinutes: 60,
        breakMinutes: 15,
        sessionsBeforeLongBreak: 2,
        longBreakMinutes: 30,
        icon: "water.waves",
        colorName: "cyan"
    )

    static let allPresets: [TimerPreset] = [
        .pomodoro, .shortSprint, .deepFocus, .quickTask, .flowState
    ]
}
