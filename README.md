# Todo List App

## What it does

The app opens on a task-list screen that displays all current tasks and shows how many have been completed. Each task has a checkbox to mark it as done and a delete button to remove it from the list. Completed tasks are crossed out.

The add-task button opens a second screen where a task name can be entered and saved. New tasks are added to the list when returning to the first screen. The task cards use a simple fade-and-slide animation when they appear. A button in the top bar switches between light and dark themes.

## AI use

AI was used for:

- Theme switching: Used to understand how `ThemeMode` changes the app between light and dark themes.
- Navigation between the task list and add-task screens: Used to check how named routes open the second screen and return to the list.
- Task-card animations: Used to understand how a fade-and-slide animation can be added with Flutter animation widgets.
- Adding, completing, and deleting task state: Used to check how `setState` updates the list after each task action.

This use is justified because it helped explain the Flutter widgets and code structure needed for these features.

## How to run

1. Install Flutter.
2. Run `flutter create .`
3. Run `flutter pub get`
4. Run `flutter run`
