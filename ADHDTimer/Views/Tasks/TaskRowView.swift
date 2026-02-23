import SwiftUI

struct TaskRowView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let task: FocusTask
    @ObservedObject var taskVM: TaskViewModel
    let theme: AppTheme
    @State private var isExpanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Main task row
            HStack(spacing: 12) {
                Button {
                    withAnimation(reduceMotion ? nil : .spring(response: 0.3)) {
                        taskVM.toggleTask(task)
                    }
                } label: {
                    Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                        .font(.title3)
                        .foregroundColor(task.isCompleted ? .green : theme.textSecondary)
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        Image(systemName: task.priority.icon)
                            .font(.caption)
                            .foregroundColor(Color.fromName(task.priority.colorName))

                        Text(task.title)
                            .font(.body)
                            .fontWeight(.medium)
                            .foregroundColor(theme.textPrimary)
                            .strikethrough(task.isCompleted)
                            .opacity(task.isCompleted ? 0.6 : 1)
                            .lineLimit(2)
                    }

                    HStack(spacing: 12) {
                        Label(task.category.rawValue, systemImage: task.category.icon)
                            .font(.caption)
                            .foregroundColor(Color.fromName(task.category.colorName))

                        if !task.subtasks.isEmpty {
                            Text("\(task.completedSubtasks)/\(task.subtasks.count)")
                                .font(.caption)
                                .foregroundColor(theme.textSecondary)
                        }

                        if task.totalFocusTime > 0 {
                            Label(task.formattedFocusTime, systemImage: "clock")
                                .font(.caption)
                                .foregroundColor(theme.textSecondary)
                        }
                    }
                }

                Spacer()

                if !task.subtasks.isEmpty {
                    VStack(spacing: 4) {
                        MiniProgressRing(
                            progress: task.subtaskProgress,
                            color: Color.fromName(task.category.colorName)
                        )

                        Button {
                            withAnimation(reduceMotion ? nil : .spring(response: 0.3)) {
                                isExpanded.toggle()
                            }
                        } label: {
                            Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                                .font(.caption)
                                .foregroundColor(theme.textSecondary)
                        }
                    }
                }
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 16)

            // Subtasks (expanded)
            if isExpanded && !task.subtasks.isEmpty {
                VStack(spacing: 0) {
                    Divider()
                        .background(theme.textSecondary.opacity(0.2))

                    ForEach(task.subtasks) { subtask in
                        HStack(spacing: 10) {
                            Button {
                                withAnimation(reduceMotion ? nil : .spring(response: 0.3)) {
                                    taskVM.toggleSubtask(taskId: task.id, subtaskId: subtask.id)
                                }
                            } label: {
                                Image(systemName: subtask.isCompleted ? "checkmark.square.fill" : "square")
                                    .font(.subheadline)
                                    .foregroundColor(subtask.isCompleted ? .green : theme.textSecondary)
                            }

                            Text(subtask.title)
                                .font(.subheadline)
                                .foregroundColor(theme.textPrimary)
                                .strikethrough(subtask.isCompleted)
                                .opacity(subtask.isCompleted ? 0.5 : 1)

                            Spacer()
                        }
                        .padding(.vertical, 8)
                        .padding(.horizontal, 16)
                        .padding(.leading, 28)
                    }
                }
                .background(theme.secondaryBackground.opacity(0.5))
            }

            // Note preview
            if !task.note.isEmpty && !isExpanded {
                Text(task.note)
                    .font(.caption)
                    .foregroundColor(theme.textSecondary)
                    .lineLimit(1)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 8)
                    .padding(.leading, 36)
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(theme.cardBackground)
        )
    }
}
