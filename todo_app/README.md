# Daylist — To-Do List App

A modern Flutter task manager created for **InternCircle Project 03: App Development**. Add tasks, mark them complete, swipe to delete, filter the list, and track remaining work. Tasks are saved locally on the device.

## Features

- Add tasks from a text field; blank entries are ignored.
- Mark tasks complete with a checkbox.
- Swipe a task left to delete it, with an Undo action.
- See remaining, completed, and total task counts.
- Filter tasks by All, To do, and Completed.
- Friendly empty states and a completion progress indicator.
- Local persistence using `shared_preferences`.
- Material 3 interface with a responsive layout.

## Requirements

- Flutter SDK (stable channel)
- Dart SDK compatible with the version in `pubspec.yaml`
- Android Studio, VS Code, or another Flutter-supported editor

## Run locally

1. Install Flutter and confirm the setup:
   ```bash
   flutter doctor
   ```
2. Extract this repository ZIP and open a terminal in the project folder.
3. Download dependencies:
   ```bash
   flutter pub get
   ```
4. Start an emulator or connect a device, then run:
   ```bash
   flutter run
   ```
5. To run the automated widget test:
   ```bash
   flutter test
   ```

## Run in DartPad

The learner guide recommends DartPad for Flutter exercises. This full project uses `shared_preferences` for local persistence, so run it locally with Flutter for the complete feature set. To publish a DartPad version, create a separate single-file adaptation without local persistence.

## How it works

- `Todo` is the task model, containing a unique ID, title, and completion flag.
- `TodoPage` stores the task list in state and rebuilds the interface after changes.
- `ListView.builder` renders tasks efficiently.
- Each removable item has a stable `ValueKey` and is wrapped in `Dismissible`.
- Remaining tasks are calculated from tasks whose completion flag is false.
- `SharedPreferences` stores the task list as JSON between app launches.

## Manual test checklist

1. Add five non-empty tasks.
2. Try submitting a blank task and a task containing only spaces; neither should be added.
3. Complete two tasks and confirm the completed/remaining counts update.
4. Swipe one task left to delete it, then test Undo.
5. Check All, To do, and Completed filters.
6. Clear completed tasks and verify the list updates.
7. Restart the app and confirm tasks remain saved.
8. Remove all tasks and confirm the empty-state message appears.

## Credits

Built with Flutter and Dart. The task requirements follow the InternCircle Project 03 learner guide.
