# Always Visible Todos

A personal to-do and notes app for iPhone that keeps the current list visible
through Home Screen and Lock Screen widgets. Add, edit, or check off tasks in
the app and the widget refreshes from the same shared App Group storage.

## What is included

- SwiftUI iOS app for adding, completing, deleting, reordering, and clearing
  tasks.
- Notes field for short reminders that should sit alongside the task list.
- WidgetKit extension with Home Screen widget families and Lock Screen widget
  families.
- Shared persistence layer using an App Group `UserDefaults` suite.
- App-driven widget refreshes via `WidgetCenter.reloadTimelines` after every
  list or note change.

## Setup

Open `AlwaysVisibleTodos.xcodeproj` in Xcode 15 or later.

Before running on a device, replace the placeholder identifiers with values for
your Apple Developer team:

1. In both entitlements files, replace
   `group.com.example.alwaysvisibletodos` with your registered App Group.
2. In `Shared/TodoSnapshot.swift`, update `appGroupID` to the same App Group.
3. In the app and widget targets, update the bundle identifiers if needed.

Run the app, add the widget to your Home Screen or Lock Screen, then manage the
list from the app. The widget reads the latest shared snapshot and refreshes
whenever the app changes it.