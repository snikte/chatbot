import SwiftUI

struct ContentView: View {
    @StateObject private var store = TodoStore()
    @State private var newTaskTitle = ""
    @FocusState private var isTaskFieldFocused: Bool

    var body: some View {
        NavigationStack {
            List {
                addTaskSection
                taskSection
                noteSection
            }
            .navigationTitle("Always Visible")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    EditButton()
                        .disabled(store.snapshot.items.isEmpty)
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("Clear Done", action: store.clearCompletedTasks)
                        .disabled(!store.hasCompletedItems)
                }
            }
        }
    }

    private var addTaskSection: some View {
        Section("Add a task") {
            HStack {
                TextField("What needs to stay visible?", text: $newTaskTitle)
                    .focused($isTaskFieldFocused)
                    .submitLabel(.done)
                    .onSubmit(addTask)

                Button(action: addTask) {
                    Image(systemName: "plus.circle.fill")
                        .imageScale(.large)
                }
                .disabled(newTaskTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .accessibilityLabel("Add task")
            }
        }
    }

    private var taskSection: some View {
        Section("Tasks") {
            if store.snapshot.items.isEmpty {
                ContentUnavailableView(
                    "No Tasks",
                    systemImage: "checklist",
                    description: Text("Add the first task and pin the widget to keep it in front of you.")
                )
            } else {
                ForEach(store.snapshot.items) { item in
                    taskRow(for: item)
                }
                .onDelete(perform: store.deleteTasks)
                .onMove(perform: store.moveTasks)
            }
        }
    }

    private var noteSection: some View {
        Section("Pinned note") {
            TextEditor(
                text: Binding(
                    get: { store.snapshot.note },
                    set: store.updateNote
                )
            )
            .frame(minHeight: 120)
            .overlay(alignment: .topLeading) {
                if store.snapshot.note.isEmpty {
                    Text("Optional note for the widget...")
                        .foregroundStyle(.secondary)
                        .padding(.top, 8)
                        .padding(.leading, 5)
                        .allowsHitTesting(false)
                }
            }
            .accessibilityLabel("Pinned note")
        }
    }

    private func taskRow(for item: TodoItem) -> some View {
        Button {
            withAnimation {
                store.toggle(item)
            }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: item.isComplete ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(item.isComplete ? .green : .secondary)
                    .imageScale(.large)

                Text(item.title)
                    .foregroundStyle(item.isComplete ? .secondary : .primary)
                    .strikethrough(item.isComplete)

                Spacer()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(item.title)
        .accessibilityHint(item.isComplete ? "Marks task as incomplete" : "Marks task as complete")
    }

    private func addTask() {
        store.addTask(title: newTaskTitle)
        newTaskTitle = ""
        isTaskFieldFocused = true
    }
}

#Preview {
    ContentView()
}
