import Foundation

struct TodoItem: Codable, Equatable, Identifiable {
    let id: UUID
    var title: String
    var isComplete: Bool
    let createdAt: Date

    init(id: UUID = UUID(), title: String, isComplete: Bool = false, createdAt: Date = Date()) {
        self.id = id
        self.title = title
        self.isComplete = isComplete
        self.createdAt = createdAt
    }
}

struct TodoSnapshot: Codable, Equatable {
    var items: [TodoItem]
    var note: String

    static let empty = TodoSnapshot(items: [], note: "")

    var openItems: [TodoItem] {
        items.filter { !$0.isComplete }
    }

    var completedItems: [TodoItem] {
        items.filter(\.isComplete)
    }
}

enum TodoSharedStorage {
    static let appGroupID = "group.com.example.alwaysvisibletodos"

    private static let snapshotKey = "todoSnapshot"

    private static var defaults: UserDefaults {
        UserDefaults(suiteName: appGroupID) ?? .standard
    }

    static func loadSnapshot() -> TodoSnapshot {
        guard
            let data = defaults.data(forKey: snapshotKey),
            let snapshot = try? JSONDecoder().decode(TodoSnapshot.self, from: data)
        else {
            return .empty
        }

        return snapshot
    }

    static func saveSnapshot(_ snapshot: TodoSnapshot) {
        guard let data = try? JSONEncoder().encode(snapshot) else {
            return
        }

        defaults.set(data, forKey: snapshotKey)
    }
}
