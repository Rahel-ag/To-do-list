# Simple To-Do List App

A 2-screen Flutter to-do list app built for SE331 (Mobile Application Development). The goal of this project was to practice Material 3 theming, declarative routing, animations, and state management.

## What It Does
- **Todo List (`/`):** Displays all tasks with a checkbox, title, and due date (if set). Includes an empty state with an **Add your first todo** button and a Light/Dark theme toggle in the top bar.
- **Todo Detail (`/todo/new` & `/todo/:id`):** Add a new task or tap an existing one to edit its required **title**, optional **note**, and optional **due date** (`showDatePicker`). Save stays disabled while the title is empty, existing tasks have a Delete button, and invalid IDs show **"Todo not found"**.
- **Mark Done & Delete with Undo:** Checking a task animates the card and strikes through the title. Deleting a task shows a 3-second **Undo** banner that restores it to its original spot.

## Tech & Structure
- **State Management:** `flutter_riverpod` (`Notifier` & `NotifierProvider`) so both screens share the same task list, Undo state, and `ThemeMode`.
- **Routing & Animation:** `go_router` with `/`, `/todo/new`, and `/todo/:id` routes using a slide transition (`CustomTransitionPage`), plus `AnimatedContainer` when toggling task completion.
- **Folder Layout:** Organized into `domain/` (pure Dart `Todo` model), `app/` (theme and router), and `features/todo/presentation/` (notifier and screens).


AI Usage & Justification

• How I used AI: I used an AI  to help structure the project folders (app/, domain/, features/), generate repetitive copyWith and form/list widget boilerplate, and debug Flutter Web layout warnings and the timed Undo banner.

• Why it was helpful: Delegating repetitive UI  saved setup time so I could focus on understanding Riverpod immutable state updates, configuring go_router path parameters (/todo/:id), customizing the teal Light/Dark theme, and testing the full flow (add → mark done → delete with Undo → edit).





## How to Run
```bash
flutter pub get
flutter run -d chrome

