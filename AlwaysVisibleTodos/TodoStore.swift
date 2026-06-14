import Foundation
import SwiftUI
import WidgetKit

@MainActor
final class TodoStore: ObservableObject {
    @Published private(set) var snapshot: TodoSnapshot

    init(snapshot: TodoSnapshot = TodoSharedStorage.loadSnapshot()) {
        self.snapshot = snapshot
    }

    var hasCompletedItems: Bool {
        snapshot.items.contains { $0.isComplete }
    }

    func addTask(title: String) {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedTitle.isEmpty else {
            return
        }

        snapshot.items.insert(TodoItem(title: trimmedTitle), at: 0)
        persistAndReloadWidgets()
    }

    func toggle(_ item: TodoItem) {
        guard let index = snapshot.items.firstIndex(where: { $0.id == item.id }) else {
            return
        }

        snapshot.items[index].isComplete.toggle()
        persistAndReloadWidgets()
    }

    func deleteTasks(at offsets: IndexSet) {
        snapshot.items.remove(atOffsets: offsets)
        persistAndReloadWidgets()
    }

    func moveTasks(from source: IndexSet, to destination: Int) {
        snapshot.items.move(fromOffsets: source, toOffset: destination)
        persistAndReloadWidgets()
    }

    func clearCompletedTasks() {
        snapshot.items.removeAll { $0.isComplete }
        persistAndReloadWidgets()
    }

    func updateNote(_ note: String) {
        snapshot.note = note
        persistAndReloadWidgets()
    }

    private func persistAndReloadWidgets() {
        TodoSharedStorage.saveSnapshot(snapshot)
        WidgetCenter.shared.reloadTimelines(ofKind: AlwaysVisibleTodosWidgetConstants.kind)
    }
}

enum AlwaysVisibleTodosWidgetConstants {
    static let kind = "AlwaysVisibleTodosWidget"
}
