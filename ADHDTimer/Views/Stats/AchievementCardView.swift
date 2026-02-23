import SwiftUI

struct AchievementCardView: View {
    let achievement: Achievement
    let theme: AppTheme

    var body: some View {
        HStack(spacing: 14) {
            // Icon
            ZStack {
                Circle()
                    .fill(
                        achievement.isUnlocked
                        ? Color.fromName(achievement.tier.colorName).opacity(0.2)
                        : theme.secondaryBackground
                    )
                    .frame(width: 48, height: 48)

                Image(systemName: achievement.icon)
                    .font(.title3)
                    .foregroundColor(
                        achievement.isUnlocked
                        ? Color.fromName(achievement.tier.colorName)
                        : theme.textSecondary.opacity(0.4)
                    )
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(achievement.title)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(
                            achievement.isUnlocked
                            ? theme.textPrimary
                            : theme.textSecondary
                        )

                    if achievement.isUnlocked {
                        Text(achievement.tier.label)
                            .font(.caption2)
                            .fontWeight(.bold)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(
                                Capsule()
                                    .fill(Color.fromName(achievement.tier.colorName).opacity(0.2))
                            )
                            .foregroundColor(Color.fromName(achievement.tier.colorName))
                    }
                }

                Text(achievement.description)
                    .font(.caption)
                    .foregroundColor(theme.textSecondary)

                if !achievement.isUnlocked {
                    // Progress bar
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(theme.secondaryBackground)
                                .frame(height: 4)

                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.fromName(achievement.tier.colorName))
                                .frame(width: geo.size.width * achievement.progress, height: 4)
                        }
                    }
                    .frame(height: 4)

                    Text("\(achievement.currentValue)/\(achievement.requiredValue)")
                        .font(.caption2)
                        .foregroundColor(theme.textSecondary)
                }
            }

            Spacer()
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(theme.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(
                            achievement.isUnlocked
                            ? Color.fromName(achievement.tier.colorName).opacity(0.3)
                            : Color.clear,
                            lineWidth: 1
                        )
                )
        )
    }
}

// MARK: - Achievement Unlock Popup

struct AchievementUnlockView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let achievement: Achievement
    let theme: AppTheme
    let onDismiss: () -> Void

    @State private var scale: CGFloat = 1.0
    @State private var opacity: Double = 1.0

    var body: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
                .onTapGesture(perform: onDismiss)

            VStack(spacing: 20) {
                // Sparkle effect
                Image(systemName: achievement.icon)
                    .font(.system(size: 56))
                    .foregroundColor(Color.fromName(achievement.tier.colorName))
                    .shadow(color: Color.fromName(achievement.tier.colorName).opacity(0.5), radius: 20)

                VStack(spacing: 8) {
                    Text("Achievement Unlocked!")
                        .font(.caption)
                        .fontWeight(.bold)
                        .textCase(.uppercase)
                        .foregroundColor(Color.fromName(achievement.tier.colorName))
                        .tracking(2)

                    Text(achievement.title)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(theme.textPrimary)

                    Text(achievement.description)
                        .font(.subheadline)
                        .foregroundColor(theme.textSecondary)
                        .multilineTextAlignment(.center)
                }

                Text(achievement.tier.label)
                    .font(.caption)
                    .fontWeight(.bold)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(Color.fromName(achievement.tier.colorName).opacity(0.2))
                    )
                    .foregroundColor(Color.fromName(achievement.tier.colorName))

                Button("Awesome!", action: onDismiss)
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 40)
                    .padding(.vertical, 12)
                    .background(
                        Capsule()
                            .fill(Color.fromName(achievement.tier.colorName))
                    )
                    .padding(.top, 8)
            }
            .padding(32)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(theme.background)
            )
            .scaleEffect(scale)
            .opacity(opacity)
            .padding(40)
        }
        .onAppear {
            if reduceMotion {
                scale = 1.0
                opacity = 1.0
            } else {
                scale = 0.5
                opacity = 0
                withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                    scale = 1.0
                    opacity = 1.0
                }
            }
        }
    }
}
