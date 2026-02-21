import SwiftUI

struct AddTaskView: View {
    @ObservedObject var taskVM: TaskViewModel
    let theme: AppTheme
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var note = ""
    @State private var priority: TaskPriority = .medium
    @State private var category: TaskCategory = .general
    @State private var subtaskTexts: [String] = [""]

    @FocusState private var titleFocused: Bool

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Title
                    VStack(alignment: .leading, spacing: 8) {
                        Text("What do you need to do?")
                            .font(.headline)
                            .foregroundColor(theme.textPrimary)

                        TextField("Task title", text: $title)
                            .font(.title3)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(theme.cardBackground)
                            )
                            .foregroundColor(theme.textPrimary)
                            .focused($titleFocused)
                    }

                    // Note
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Notes (optional)")
                            .font(.subheadline)
                            .foregroundColor(theme.textSecondary)

                        TextField("Any details or context...", text: $note, axis: .vertical)
                            .lineLimit(3...6)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(theme.cardBackground)
                            )
                            .foregroundColor(theme.textPrimary)
                    }

                    // Priority
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Priority")
                            .font(.subheadline)
                            .foregroundColor(theme.textSecondary)

                        HStack(spacing: 8) {
                            ForEach(TaskPriority.allCases, id: \.self) { p in
                                Button {
                                    priority = p
                                } label: {
                                    HStack(spacing: 4) {
                                        Image(systemName: p.icon)
                                            .font(.caption)
                                        Text(p.label)
                                            .font(.caption)
                                            .fontWeight(.medium)
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(
                                        Capsule()
                                            .fill(priority == p
                                                  ? Color.fromName(p.colorName)
                                                  : theme.cardBackground)
                                    )
                                    .foregroundColor(priority == p ? .white : theme.textPrimary)
                                }
                            }
                        }
                    }

                    // Category
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Category")
                            .font(.subheadline)
                            .foregroundColor(theme.textSecondary)

                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible()),
                            GridItem(.flexible()),
                        ], spacing: 8) {
                            ForEach(TaskCategory.allCases, id: \.self) { cat in
                                Button {
                                    category = cat
                                } label: {
                                    HStack(spacing: 4) {
                                        Image(systemName: cat.icon)
                                            .font(.caption)
                                        Text(cat.rawValue)
                                            .font(.caption)
                                            .fontWeight(.medium)
                                            .lineLimit(1)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 8)
                                    .background(
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(category == cat
                                                  ? Color.fromName(cat.colorName)
                                                  : theme.cardBackground)
                                    )
                                    .foregroundColor(category == cat ? .white : theme.textPrimary)
                                }
                            }
                        }
                    }

                    // Subtasks
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Break it down")
                                .font(.subheadline)
                                .foregroundColor(theme.textSecondary)
                            Spacer()
                            Text("(ADHD tip: smaller steps = easier starts)")
                                .font(.caption2)
                                .foregroundColor(theme.accent)
                        }

                        ForEach(subtaskTexts.indices, id: \.self) { index in
                            HStack {
                                Image(systemName: "circle")
                                    .font(.caption)
                                    .foregroundColor(theme.textSecondary)

                                TextField("Step \(index + 1)...", text: $subtaskTexts[index])
                                    .font(.subheadline)
                                    .foregroundColor(theme.textPrimary)

                                if subtaskTexts.count > 1 {
                                    Button {
                                        subtaskTexts.remove(at: index)
                                    } label: {
                                        Image(systemName: "xmark.circle.fill")
                                            .font(.caption)
                                            .foregroundColor(theme.textSecondary)
                                    }
                                }
                            }
                            .padding(10)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(theme.cardBackground)
                            )
                        }

                        Button {
                            subtaskTexts.append("")
                        } label: {
                            HStack {
                                Image(systemName: "plus.circle.fill")
                                Text("Add step")
                            }
                            .font(.subheadline)
                            .foregroundColor(theme.accent)
                        }
                    }

                    // Add Button
                    Button {
                        guard !title.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                        taskVM.addTask(
                            title: title.trimmingCharacters(in: .whitespaces),
                            note: note.trimmingCharacters(in: .whitespaces),
                            priority: priority,
                            category: category,
                            subtaskTitles: subtaskTexts
                        )
                        dismiss()
                    } label: {
                        Text("Add Task")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                Capsule()
                                    .fill(
                                        title.trimmingCharacters(in: .whitespaces).isEmpty
                                        ? Color.gray
                                        : LinearGradient(
                                            colors: theme.timerRingGradient,
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                            )
                    }
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                .padding()
            }
            .background(theme.background.ignoresSafeArea())
            .navigationTitle("New Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .onAppear { titleFocused = true }
        }
    }
}
