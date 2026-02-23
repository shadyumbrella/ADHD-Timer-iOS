import SwiftUI

struct StatsView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @ObservedObject var statsVM: StatsViewModel
    @ObservedObject var themeManager: ThemeManager

    @State private var selectedTab: StatsTab = .overview

    private var theme: AppTheme { themeManager.current }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                headerSection
                tabSelector

                switch selectedTab {
                case .overview:
                    overviewSection
                    if statsVM.completedSessions.isEmpty {
                        statsEmptyState
                    } else {
                        weeklyChartSection
                        moodSection
                    }
                case .achievements:
                    achievementsSection
                }
            }
            .padding(.bottom, 100)
        }
        .background(theme.background.ignoresSafeArea())
        .onAppear { statsVM.reload() }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Statistics")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(theme.textPrimary)

            Text("Track your focus journey")
                .font(.subheadline)
                .foregroundColor(theme.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal)
        .padding(.top, 20)
    }

    // MARK: - Tab Selector

    private var tabSelector: some View {
        HStack(spacing: 0) {
            ForEach(StatsTab.allCases, id: \.self) { tab in
                Button {
                    withAnimation(reduceMotion ? nil : .spring(response: 0.3)) {
                        selectedTab = tab
                    }
                } label: {
                    Text(tab.rawValue)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            selectedTab == tab
                            ? theme.accent
                            : Color.clear
                        )
                        .foregroundColor(selectedTab == tab ? .white : theme.textSecondary)
                        .cornerRadius(10)
                }
            }
        }
        .padding(4)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(theme.cardBackground)
        )
        .padding(.horizontal)
    }

    // MARK: - Overview

    private var overviewSection: some View {
        VStack(spacing: 12) {
            // Time range picker
            HStack(spacing: 8) {
                ForEach(TimeRange.allCases, id: \.self) { range in
                    Button {
                        statsVM.selectedTimeRange = range
                    } label: {
                        Text(range.rawValue)
                            .font(.caption)
                            .fontWeight(.medium)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                Capsule()
                                    .fill(statsVM.selectedTimeRange == range
                                          ? theme.accent.opacity(0.3)
                                          : theme.cardBackground)
                            )
                            .foregroundColor(statsVM.selectedTimeRange == range
                                             ? theme.accent
                                             : theme.textSecondary)
                    }
                }
                Spacer()
            }
            .padding(.horizontal)

            // Stat cards grid
            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: 12),
                GridItem(.flexible(), spacing: 12),
            ], spacing: 12) {
                StatCard(
                    title: "Total Sessions",
                    value: "\(statsVM.totalSessions)",
                    icon: "flame.fill",
                    color: .orange,
                    theme: theme
                )

                StatCard(
                    title: "Focus Time",
                    value: statsVM.totalFocusFormatted,
                    icon: "clock.fill",
                    color: theme.accent,
                    theme: theme
                )

                StatCard(
                    title: "Current Streak",
                    value: "\(statsVM.currentStreak) days",
                    icon: "bolt.fill",
                    color: .yellow,
                    theme: theme
                )

                StatCard(
                    title: "Best Streak",
                    value: "\(statsVM.longestStreak) days",
                    icon: "trophy.fill",
                    color: Color.fromName("gold"),
                    theme: theme
                )

                StatCard(
                    title: "Avg Session",
                    value: "\(statsVM.averageSessionMinutes)m",
                    icon: "chart.bar.fill",
                    color: .purple,
                    theme: theme
                )

                StatCard(
                    title: "This Period",
                    value: "\(statsVM.filteredSessionCount)",
                    icon: "calendar",
                    color: .green,
                    theme: theme
                )
            }
            .padding(.horizontal)
        }
    }

    // MARK: - Weekly Chart

    private var statsEmptyState: some View {
        VStack(spacing: 14) {
            Image(systemName: "chart.line.uptrend.xyaxis")
                .font(.system(size: 40))
                .foregroundColor(theme.textSecondary.opacity(0.5))

            Text("No focus data yet")
                .font(.headline)
                .foregroundColor(theme.textPrimary)

            Text("Complete your first focus session to unlock charts, mood trends, and achievements.")
                .font(.subheadline)
                .foregroundColor(theme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(theme.cardBackground)
        )
        .padding(.horizontal)
    }

    // MARK: - Weekly Chart

    private var weeklyChartSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Last 7 Days")
                .font(.headline)
                .foregroundColor(theme.textPrimary)
                .padding(.horizontal)

            HStack(alignment: .bottom, spacing: 8) {
                ForEach(statsVM.weeklyData, id: \.day) { item in
                    VStack(spacing: 6) {
                        Text("\(item.minutes)m")
                            .font(.caption2)
                            .foregroundColor(theme.textSecondary)

                        RoundedRectangle(cornerRadius: 6)
                            .fill(
                                LinearGradient(
                                    colors: theme.timerRingGradient,
                                    startPoint: .bottom,
                                    endPoint: .top
                                )
                            )
                            .frame(
                                height: max(4, CGFloat(item.minutes) / CGFloat(statsVM.maxWeeklyMinutes) * 120)
                            )

                        Text(item.day)
                            .font(.caption2)
                            .foregroundColor(theme.textSecondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 160)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(theme.cardBackground)
            )
            .padding(.horizontal)
        }
    }

    // MARK: - Mood Distribution

    private var moodSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Mood Tracking")
                .font(.headline)
                .foregroundColor(theme.textPrimary)
                .padding(.horizontal)

            if statsVM.moodDistribution.isEmpty {
                Text("Complete sessions and log your mood to see data here")
                    .font(.subheadline)
                    .foregroundColor(theme.textSecondary)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(theme.cardBackground)
                    )
                    .padding(.horizontal)
            } else {
                HStack(spacing: 16) {
                    ForEach(statsVM.moodDistribution, id: \.mood) { item in
                        VStack(spacing: 6) {
                            Text(item.mood.emoji)
                                .font(.title2)
                            Text("\(item.count)")
                                .font(.headline)
                                .foregroundColor(theme.textPrimary)
                            Text(item.mood.label)
                                .font(.caption2)
                                .foregroundColor(theme.textSecondary)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(theme.cardBackground)
                )
                .padding(.horizontal)
            }
        }
    }

    // MARK: - Achievements

    private var achievementsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Achievements")
                    .font(.headline)
                    .foregroundColor(theme.textPrimary)

                Spacer()

                Text("\(statsVM.unlockedCount)/\(statsVM.totalAchievements)")
                    .font(.subheadline)
                    .foregroundColor(theme.textSecondary)
            }
            .padding(.horizontal)

            // Unlocked first
            let unlocked = statsVM.achievements.filter(\.isUnlocked)
            let locked = statsVM.achievements.filter { !$0.isUnlocked }

            if !unlocked.isEmpty {
                ForEach(unlocked) { achievement in
                    AchievementCardView(achievement: achievement, theme: theme)
                        .padding(.horizontal)
                }
            }

            if !locked.isEmpty {
                Text("Locked")
                    .font(.subheadline)
                    .foregroundColor(theme.textSecondary)
                    .padding(.horizontal)
                    .padding(.top, 8)

                ForEach(locked) { achievement in
                    AchievementCardView(achievement: achievement, theme: theme)
                        .padding(.horizontal)
                        .opacity(0.7)
                }
            }
        }
    }
}

// MARK: - Stat Card

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    let theme: AppTheme

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .font(.caption)
                    .foregroundColor(color)
                Spacer()
            }

            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(theme.textPrimary)

            Text(title)
                .font(.caption)
                .foregroundColor(theme.textSecondary)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(theme.cardBackground)
        )
    }
}

enum StatsTab: String, CaseIterable {
    case overview = "Overview"
    case achievements = "Achievements"
}

#Preview("Stats Screen") {
    StatsViewPreviewHost()
}

private struct StatsViewPreviewHost: View {
    @StateObject private var statsVM = StatsViewModel()
    @StateObject private var themeManager = ThemeManager()

    var body: some View {
        StatsView(statsVM: statsVM, themeManager: themeManager)
    }
}
