import SwiftUI

// MARK: - Theme Definition

struct AppTheme {
    let name: String
    let accent: Color
    let background: Color
    let secondaryBackground: Color
    let cardBackground: Color
    let textPrimary: Color
    let textSecondary: Color
    let timerRingGradient: [Color]
    let breakRingGradient: [Color]
    let isDark: Bool
}

// MARK: - Theme Manager

final class ThemeManager: ObservableObject {
    static let shared = ThemeManager()

    @AppStorage("selected_theme") var selectedThemeId: String = "ocean" {
        didSet { objectWillChange.send() }
    }

    var current: AppTheme {
        Self.themes[selectedThemeId] ?? Self.themes["ocean"]!
    }

    static let themes: [String: AppTheme] = [
        "ocean": AppTheme(
            name: "Ocean",
            accent: Color(red: 0.25, green: 0.55, blue: 1.0),
            background: Color(red: 0.05, green: 0.07, blue: 0.15),
            secondaryBackground: Color(red: 0.08, green: 0.10, blue: 0.20),
            cardBackground: Color(red: 0.10, green: 0.13, blue: 0.25),
            textPrimary: .white,
            textSecondary: Color(white: 0.6),
            timerRingGradient: [
                Color(red: 0.2, green: 0.5, blue: 1.0),
                Color(red: 0.4, green: 0.7, blue: 1.0),
                Color(red: 0.2, green: 0.8, blue: 0.9),
            ],
            breakRingGradient: [
                Color(red: 0.2, green: 0.8, blue: 0.6),
                Color(red: 0.3, green: 0.9, blue: 0.7),
            ],
            isDark: true
        ),
        "sunset": AppTheme(
            name: "Sunset",
            accent: Color(red: 1.0, green: 0.45, blue: 0.35),
            background: Color(red: 0.12, green: 0.06, blue: 0.08),
            secondaryBackground: Color(red: 0.16, green: 0.08, blue: 0.10),
            cardBackground: Color(red: 0.20, green: 0.10, blue: 0.12),
            textPrimary: .white,
            textSecondary: Color(red: 0.7, green: 0.5, blue: 0.5),
            timerRingGradient: [
                Color(red: 1.0, green: 0.35, blue: 0.25),
                Color(red: 1.0, green: 0.6, blue: 0.3),
                Color(red: 1.0, green: 0.8, blue: 0.2),
            ],
            breakRingGradient: [
                Color(red: 0.9, green: 0.5, blue: 0.7),
                Color(red: 1.0, green: 0.7, blue: 0.5),
            ],
            isDark: true
        ),
        "forest": AppTheme(
            name: "Forest",
            accent: Color(red: 0.3, green: 0.8, blue: 0.5),
            background: Color(red: 0.04, green: 0.10, blue: 0.06),
            secondaryBackground: Color(red: 0.06, green: 0.14, blue: 0.08),
            cardBackground: Color(red: 0.08, green: 0.18, blue: 0.10),
            textPrimary: .white,
            textSecondary: Color(red: 0.5, green: 0.7, blue: 0.55),
            timerRingGradient: [
                Color(red: 0.2, green: 0.7, blue: 0.4),
                Color(red: 0.4, green: 0.9, blue: 0.5),
                Color(red: 0.6, green: 1.0, blue: 0.3),
            ],
            breakRingGradient: [
                Color(red: 0.3, green: 0.6, blue: 0.8),
                Color(red: 0.4, green: 0.8, blue: 0.7),
            ],
            isDark: true
        ),
        "midnight": AppTheme(
            name: "Midnight",
            accent: Color(red: 0.6, green: 0.4, blue: 1.0),
            background: Color(red: 0.06, green: 0.04, blue: 0.12),
            secondaryBackground: Color(red: 0.09, green: 0.06, blue: 0.16),
            cardBackground: Color(red: 0.12, green: 0.08, blue: 0.22),
            textPrimary: .white,
            textSecondary: Color(red: 0.55, green: 0.5, blue: 0.7),
            timerRingGradient: [
                Color(red: 0.5, green: 0.3, blue: 1.0),
                Color(red: 0.7, green: 0.4, blue: 1.0),
                Color(red: 0.9, green: 0.5, blue: 1.0),
            ],
            breakRingGradient: [
                Color(red: 0.4, green: 0.6, blue: 1.0),
                Color(red: 0.6, green: 0.4, blue: 0.9),
            ],
            isDark: true
        ),
        "minimal": AppTheme(
            name: "Minimal Light",
            accent: Color(red: 0.2, green: 0.2, blue: 0.2),
            background: Color(red: 0.97, green: 0.97, blue: 0.97),
            secondaryBackground: Color(red: 0.93, green: 0.93, blue: 0.93),
            cardBackground: .white,
            textPrimary: Color(red: 0.1, green: 0.1, blue: 0.1),
            textSecondary: Color(red: 0.5, green: 0.5, blue: 0.5),
            timerRingGradient: [
                Color(red: 0.2, green: 0.2, blue: 0.2),
                Color(red: 0.4, green: 0.4, blue: 0.4),
            ],
            breakRingGradient: [
                Color(red: 0.4, green: 0.7, blue: 0.5),
                Color(red: 0.5, green: 0.8, blue: 0.6),
            ],
            isDark: false
        ),
    ]

    static let themeOrder = ["ocean", "sunset", "forest", "midnight", "minimal"]
}

// MARK: - Color Helpers

extension Color {
    static func fromName(_ name: String) -> Color {
        switch name {
        case "red": return .red
        case "orange": return .orange
        case "yellow": return .yellow
        case "green": return .green
        case "blue": return .blue
        case "purple": return .purple
        case "pink": return .pink
        case "cyan": return .cyan
        case "brown": return .brown
        case "gray": return .gray
        case "indigo": return .indigo
        case "mint": return .mint
        case "teal": return .teal
        default: return .blue
        }
    }
}
