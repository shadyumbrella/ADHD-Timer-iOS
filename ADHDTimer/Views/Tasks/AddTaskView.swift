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

    private var trimmedTitle: String {
        title.trimmingCharacters(in: .whitespaces)
    }

    private var trimmedNote: String {
        note.trimmingCharacters(in: .whitespaces)
    }

    private var canSubmit: Bool {
        !trimmedTitle.isEmpty
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    titleSection
                    noteSection
                    prioritySection
                    categorySection
                    subtasksSection
                    addButtonSection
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

    private var titleSection: some View {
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
    }

    private var noteSection: some View {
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
    }

    private var prioritySection: some View {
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
                        .background(priorityBackground(for: p))
                        .foregroundColor(priority == p ? .white : theme.textPrimary)
                    }
                }
            }
        }
    }

    private var categorySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Category")
                .font(.subheadline)
                .foregroundColor(theme.textSecondary)

            LazyVGrid(columns: categoryColumns, spacing: 8) {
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
                        .background(categoryBackground(for: cat))
                        .foregroundColor(category == cat ? .white : theme.textPrimary)
                    }
                }
            }
        }
    }

    private var subtasksSection: some View {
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
                subtaskRow(index: index)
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
    }

    private func subtaskRow(index: Int) -> some View {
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

    private var addButtonSection: some View {
        Button {
            guard canSubmit else { return }
            taskVM.addTask(
                title: trimmedTitle,
                note: trimmedNote,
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
                .background(addButtonBackground)
        }
        .disabled(!canSubmit)
    }

    private var categoryColumns: [GridItem] {
        [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())]
    }

    private func priorityBackground(for priority: TaskPriority) -> some ShapeStyle {
        priority == self.priority ? AnyShapeStyle(Color.fromName(priority.colorName)) : AnyShapeStyle(theme.cardBackground)
    }

    private func categoryBackground(for category: TaskCategory) -> some ShapeStyle {
        category == self.category ? AnyShapeStyle(Color.fromName(category.colorName)) : AnyShapeStyle(theme.cardBackground)
    }

    private var addButtonBackground: AnyShapeStyle {
        if canSubmit {
            return AnyShapeStyle(
                LinearGradient(
                    colors: theme.timerRingGradient,
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
        } else {
            return AnyShapeStyle(Color.gray)
        }
    }
}
