import Foundation
import SwiftUI

@MainActor
final class TaskViewModel: ObservableObject {

    @Published var tasks: [FocusTask] = []
    @Published var showAddTask: Bool = false
    @Published var selectedFilter: TaskFilter = .active
    @Published var selectedCategory: TaskCategory?
    @Published var sortBy: TaskSort = .priority

    private let persistence = PersistenceService.shared
    private let haptics = HapticService.shared

    init() {
        tasks = persistence.loadTasks()
    }

    // MARK: - Filtered & Sorted

    var filteredTasks: [FocusTask] {
        var result = tasks

        switch selectedFilter {
        case .active:
            result = result.filter { !$0.isCompleted }
        case .completed:
            result = result.filter(\.isCompleted)
        case .all:
            break
        }

        if let category = selectedCategory {
            result = result.filter { $0.category == category }
        }

        switch sortBy {
        case .priority:
            result.sort { $0.priority.sortOrder < $1.priority.sortOrder }
        case .newest:
            result.sort { $0.createdAt > $1.createdAt }
        case .oldest:
            result.sort { $0.createdAt < $1.createdAt }
        case .alphabetical:
            result.sort { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        }

        return result
    }

    var activeTasks: [FocusTask] {
        tasks.filter { !$0.isCompleted }
    }

    var completedTaskCount: Int {
        tasks.filter(\.isCompleted).count
    }

    // MARK: - CRUD

    func addTask(title: String, note: String = "", priority: TaskPriority = .medium, category: TaskCategory = .general, subtaskTitles: [String] = []) {
        let subtasks = subtaskTitles
            .filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
            .map { Subtask(title: $0) }

        let task = FocusTask(
            title: title,
            note: note,
            subtasks: subtasks,
            priority: priority,
            category: category
        )

        tasks.append(task)
        save()
        haptics.buttonTap()
    }

    func deleteTask(_ task: FocusTask) {
        tasks.removeAll { $0.id == task.id }
        save()
    }

    func deleteTasks(at offsets: IndexSet) {
        let filtered = filteredTasks
        let idsToRemove = offsets.map { filtered[$0].id }
        tasks.removeAll { idsToRemove.contains($0.id) }
        save()
    }

    func toggleTask(_ task: FocusTask) {
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        tasks[index].isCompleted.toggle()
        tasks[index].completedAt = tasks[index].isCompleted ? Date() : nil

        if tasks[index].isCompleted {
            // Mark all subtasks complete too
            for i in tasks[index].subtasks.indices {
                tasks[index].subtasks[i].isCompleted = true
            }
            haptics.taskComplete()
        }

        save()
    }

    func toggleSubtask(taskId: UUID, subtaskId: UUID) {
        guard let taskIndex = tasks.firstIndex(where: { $0.id == taskId }),
              let subIndex = tasks[taskIndex].subtasks.firstIndex(where: { $0.id == subtaskId }) else { return }

        tasks[taskIndex].subtasks[subIndex].isCompleted.toggle()

        // Auto-complete parent if all subtasks done
        let allDone = tasks[taskIndex].subtasks.allSatisfy(\.isCompleted)
        if allDone && !tasks[taskIndex].subtasks.isEmpty {
            tasks[taskIndex].isCompleted = true
            tasks[taskIndex].completedAt = Date()
            haptics.taskComplete()
        } else {
            haptics.buttonTap()
        }

        save()
    }

    func addSubtask(to taskId: UUID, title: String) {
        guard let index = tasks.firstIndex(where: { $0.id == taskId }) else { return }
        tasks[index].subtasks.append(Subtask(title: title))
        // If parent was complete, un-complete it since there's a new subtask
        if tasks[index].isCompleted {
            tasks[index].isCompleted = false
            tasks[index].completedAt = nil
        }
        save()
    }

    func removeSubtask(from taskId: UUID, subtaskId: UUID) {
        guard let index = tasks.firstIndex(where: { $0.id == taskId }) else { return }
        tasks[index].subtasks.removeAll { $0.id == subtaskId }
        save()
    }

    func updateTask(_ taskId: UUID, title: String? = nil, note: String? = nil, priority: TaskPriority? = nil, category: TaskCategory? = nil) {
        guard let index = tasks.firstIndex(where: { $0.id == taskId }) else { return }
        if let title { tasks[index].title = title }
        if let note { tasks[index].note = note }
        if let priority { tasks[index].priority = priority }
        if let category { tasks[index].category = category }
        save()
    }

    // MARK: - Focus Time Tracking

    func addFocusTime(to taskId: UUID, seconds: Int) {
        guard let index = tasks.firstIndex(where: { $0.id == taskId }) else { return }
        tasks[index].totalFocusTime += seconds
        tasks[index].sessionsCompleted += 1
        save()
    }

    // MARK: - Quick Decompose

    func decomposeTask(_ taskId: UUID, into subtaskTitles: [String]) {
        guard let index = tasks.firstIndex(where: { $0.id == taskId }) else { return }
        let newSubtasks = subtaskTitles
            .filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
            .map { Subtask(title: $0) }
        tasks[index].subtasks.append(contentsOf: newSubtasks)
        save()
    }

    // MARK: - Persistence

    private func save() {
        persistence.saveTasks(tasks)
    }
}

enum TaskFilter: String, CaseIterable {
    case active = "Active"
    case completed = "Completed"
    case all = "All"
}

enum TaskSort: String, CaseIterable {
    case priority = "Priority"
    case newest = "Newest"
    case oldest = "Oldest"
    case alphabetical = "A-Z"
}
