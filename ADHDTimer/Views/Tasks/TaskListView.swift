import SwiftUI

struct TaskListView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @ObservedObject var taskVM: TaskViewModel
    @ObservedObject var themeManager: ThemeManager
    @State private var pendingDeleteTask: FocusTask?

    private var theme: AppTheme { themeManager.current }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            headerSection

            // Filters
            filterBar

            // Task list
            if taskVM.filteredTasks.isEmpty {
                emptyState
            } else {
                taskList
            }
        }
        .background(theme.background.ignoresSafeArea())
        .sheet(isPresented: $taskVM.showAddTask) {
            AddTaskView(taskVM: taskVM, theme: theme)
        }
        .alert(
            "Delete Task?",
            isPresented: Binding(
                get: { pendingDeleteTask != nil },
                set: { if !$0 { pendingDeleteTask = nil } }
            ),
            presenting: pendingDeleteTask
        ) { task in
            Button("Cancel", role: .cancel) {
                pendingDeleteTask = nil
            }
            Button("Delete", role: .destructive) {
                if reduceMotion {
                    taskVM.deleteTask(task)
                } else {
                    withAnimation {
                        taskVM.deleteTask(task)
                    }
                }
                pendingDeleteTask = nil
            }
        } message: { task in
            Text("Delete \"\(task.title)\" and its subtasks? This cannot be undone.")
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Tasks")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(theme.textPrimary)

                Text("\(taskVM.activeTasks.count) active, \(taskVM.completedTaskCount) completed")
                    .font(.subheadline)
                    .foregroundColor(theme.textSecondary)
            }

            Spacer()

            Button {
                taskVM.showAddTask = true
            } label: {
                Image(systemName: "plus.circle.fill")
                    .font(.title2)
                    .foregroundColor(theme.accent)
            }
        }
        .padding()
    }

    // MARK: - Filters

    private var filterBar: some View {
        VStack(spacing: 12) {
            // Status filter
            HStack(spacing: 8) {
                ForEach(TaskFilter.allCases, id: \.self) { filter in
                    Button {
                        withAnimation(reduceMotion ? nil : .spring(response: 0.3)) {
                            taskVM.selectedFilter = filter
                        }
                    } label: {
                        Text(filter.rawValue)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 6)
                            .background(
                                Capsule()
                                    .fill(taskVM.selectedFilter == filter
                                          ? theme.accent
                                          : theme.cardBackground)
                            )
                            .foregroundColor(taskVM.selectedFilter == filter
                                             ? .white
                                             : theme.textSecondary)
                    }
                }

                Spacer()

                Menu {
                    ForEach(TaskSort.allCases, id: \.self) { sort in
                        Button {
                            taskVM.sortBy = sort
                        } label: {
                            HStack {
                                Text(sort.rawValue)
                                if taskVM.sortBy == sort {
                                    Image(systemName: "checkmark")
                                }
                            }
                        }
                    }
                } label: {
                    Image(systemName: "arrow.up.arrow.down")
                        .font(.subheadline)
                        .foregroundColor(theme.textSecondary)
                        .padding(8)
                        .background(Circle().fill(theme.cardBackground))
                }
            }
            .padding(.horizontal)

            // Category filter
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    Button {
                        withAnimation(reduceMotion ? nil : .default) { taskVM.selectedCategory = nil }
                    } label: {
                        Text("All")
                            .font(.caption)
                            .fontWeight(.medium)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                Capsule()
                                    .fill(taskVM.selectedCategory == nil
                                          ? theme.accent.opacity(0.3)
                                          : theme.cardBackground)
                            )
                            .foregroundColor(taskVM.selectedCategory == nil
                                             ? theme.accent
                                             : theme.textSecondary)
                    }

                    ForEach(TaskCategory.allCases, id: \.self) { cat in
                        Button {
                            withAnimation(reduceMotion ? nil : .default) {
                                taskVM.selectedCategory = taskVM.selectedCategory == cat ? nil : cat
                            }
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: cat.icon)
                                    .font(.caption2)
                                Text(cat.rawValue)
                                    .font(.caption)
                                    .fontWeight(.medium)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(
                                Capsule()
                                    .fill(taskVM.selectedCategory == cat
                                          ? Color.fromName(cat.colorName).opacity(0.3)
                                          : theme.cardBackground)
                            )
                            .foregroundColor(taskVM.selectedCategory == cat
                                             ? Color.fromName(cat.colorName)
                                             : theme.textSecondary)
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()

            Image(systemName: "checklist")
                .font(.system(size: 48))
                .foregroundColor(theme.textSecondary.opacity(0.5))

            Text(taskVM.selectedFilter == .active
                 ? "No active tasks"
                 : taskVM.selectedFilter == .completed
                 ? "No completed tasks yet"
                 : "No tasks yet")
                .font(.headline)
                .foregroundColor(theme.textSecondary)

            if taskVM.selectedFilter == .active {
                Text("Tap + to add a task and break it into small steps")
                    .font(.subheadline)
                    .foregroundColor(theme.textSecondary.opacity(0.7))
                    .multilineTextAlignment(.center)
            }

            Spacer()
        }
        .padding()
    }

    // MARK: - Task List

    private var taskList: some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                ForEach(taskVM.filteredTasks) { task in
                    TaskRowView(task: task, taskVM: taskVM, theme: theme)
                        .contextMenu {
                            Button {
                                taskVM.toggleTask(task)
                            } label: {
                                Label(
                                    task.isCompleted ? "Mark Active" : "Mark Complete",
                                    systemImage: task.isCompleted ? "arrow.uturn.backward" : "checkmark"
                                )
                            }

                            Divider()

                            Menu("Priority") {
                                ForEach(TaskPriority.allCases, id: \.self) { p in
                                    Button {
                                        taskVM.updateTask(task.id, priority: p)
                                    } label: {
                                        Label(p.label, systemImage: p.icon)
                                    }
                                }
                            }

                            Menu("Category") {
                                ForEach(TaskCategory.allCases, id: \.self) { cat in
                                    Button {
                                        taskVM.updateTask(task.id, category: cat)
                                    } label: {
                                        Label(cat.rawValue, systemImage: cat.icon)
                                    }
                                }
                            }

                            Divider()

                            Button(role: .destructive) {
                                pendingDeleteTask = task
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                        .transition(reduceMotion ? .identity : .asymmetric(
                            insertion: .move(edge: .top).combined(with: .opacity),
                            removal: .move(edge: .trailing).combined(with: .opacity)
                        ))
                }
            }
            .padding(.horizontal)
            .padding(.top, 12)
            .padding(.bottom, 100)
        }
    }
}

#Preview("Tasks Screen") {
    TaskListViewPreviewHost()
}

private struct TaskListViewPreviewHost: View {
    @StateObject private var taskVM = TaskViewModel()
    @StateObject private var themeManager = ThemeManager()

    var body: some View {
        TaskListView(taskVM: taskVM, themeManager: themeManager)
    }
}
