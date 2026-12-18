# Simple To-Do List App

A 2-screen Flutter to-do list app built for SE331 (Mobile Application Development). The goal of this project was to practice setting up app themes, routing between screens, animations, and state management.

## What It Does
- **Add & Edit Tasks:** Navigate to the second screen to create a new task or tap an existing one to edit it.
- **Mark Done:** Check off tasks with a smooth color transition and strikethrough text.
- **Delete with Undo:** Delete any task and restore it in its original spot using the timed Undo banner at the top.
- **Light & Dark Mode:** Toggle between a custom teal light theme and a softer slate dark mode from the top bar.

## Tech & Structure
- **State Management:** `flutter_riverpod` (`Notifier` & `NotifierProvider`) so both screens share the same task list and theme state without passing callbacks around.
- **Routing & Animation:** `go_router` for navigating between `/` (list), `/add`, and `/edit` with a slide transition, plus `AnimatedContainer` when checking off tasks.
- **Folder Layout:** Separated into `domain/` (pure Dart `Todo` model), `app/` (theme and router), and `features/todo/presentation/` (notifier and screens).


AI Usage & Justification

• How I used AI: I used an AI assistant to help set up the folder structure (app/, domain/, features/), generate repetitive copyWith and UI widget boilerplate, and troubleshoot a couple of Flutter Web quirks (like ListTile material warnings and making the Undo banner auto-dismiss after 3 seconds).
• Why it was helpful: It saved me a lot of setup time so I could focus on understanding how Riverpod immutable state works, passing data with go_router, and testing the full flow (add → mark done → delete with Undo → edit).

## How to Run
```bash
flutter pub get
flutter run -d chrome

