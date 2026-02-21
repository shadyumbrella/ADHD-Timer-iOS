import SwiftUI

struct PresetPickerView: View {
    @ObservedObject var timerVM: TimerViewModel
    @ObservedObject var themeManager: ThemeManager

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Timer Mode")
                .font(.headline)
                .foregroundColor(themeManager.current.textPrimary)
                .padding(.horizontal)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(TimerPreset.allPresets) { preset in
                        PresetCard(
                            preset: preset,
                            isSelected: !timerVM.useCustomTime && timerVM.selectedPreset.id == preset.id,
                            theme: themeManager.current
                        )
                        .onTapGesture {
                            timerVM.selectPreset(preset)
                        }
                    }

                    // Custom timer card
                    CustomTimerCard(
                        minutes: timerVM.customMinutes,
                        isSelected: timerVM.useCustomTime,
                        theme: themeManager.current,
                        onTap: {
                            timerVM.setCustomTime(minutes: timerVM.customMinutes)
                        },
                        onMinutesChanged: { newMinutes in
                            timerVM.customMinutes = newMinutes
                            timerVM.setCustomTime(minutes: newMinutes)
                        }
                    )
                }
                .padding(.horizontal)
            }
        }
    }
}

// MARK: - Preset Card

struct PresetCard: View {
    let preset: TimerPreset
    let isSelected: Bool
    let theme: AppTheme

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: preset.icon)
                .font(.title2)
                .foregroundColor(isSelected ? .white : Color.fromName(preset.colorName))

            Text(preset.name)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(isSelected ? .white : theme.textPrimary)
                .lineLimit(1)

            Text("\(preset.focusMinutes)m / \(preset.breakMinutes)m")
                .font(.caption2)
                .foregroundColor(isSelected ? .white.opacity(0.8) : theme.textSecondary)
        }
        .frame(width: 100, height: 90)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(isSelected ? Color.fromName(preset.colorName) : theme.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(
                    isSelected ? Color.clear : Color.fromName(preset.colorName).opacity(0.3),
                    lineWidth: 1
                )
        )
        .scaleEffect(isSelected ? 1.05 : 1.0)
        .animation(.spring(response: 0.3), value: isSelected)
    }
}

// MARK: - Custom Timer Card

struct CustomTimerCard: View {
    let minutes: Int
    let isSelected: Bool
    let theme: AppTheme
    let onTap: () -> Void
    let onMinutesChanged: (Int) -> Void

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: "slider.horizontal.3")
                .font(.title2)
                .foregroundColor(isSelected ? .white : theme.accent)

            Text("Custom")
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(isSelected ? .white : theme.textPrimary)

            HStack(spacing: 4) {
                Button {
                    if minutes > 1 { onMinutesChanged(minutes - 5) }
                } label: {
                    Image(systemName: "minus")
                        .font(.caption2)
                        .foregroundColor(isSelected ? .white.opacity(0.8) : theme.textSecondary)
                }

                Text("\(minutes)m")
                    .font(.caption2)
                    .foregroundColor(isSelected ? .white.opacity(0.8) : theme.textSecondary)
                    .frame(minWidth: 28)

                Button {
                    if minutes < 180 { onMinutesChanged(minutes + 5) }
                } label: {
                    Image(systemName: "plus")
                        .font(.caption2)
                        .foregroundColor(isSelected ? .white.opacity(0.8) : theme.textSecondary)
                }
            }
        }
        .frame(width: 100, height: 90)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(isSelected ? theme.accent : theme.cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(
                    isSelected ? Color.clear : theme.accent.opacity(0.3),
                    lineWidth: 1
                )
        )
        .onTapGesture(perform: onTap)
    }
}
