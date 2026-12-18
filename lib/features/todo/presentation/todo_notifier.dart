import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models.dart';

class TodoState {
  final List<Todo> todos;
  final ThemeMode themeMode;
  final Todo? lastDeleted;
  final int? lastDeletedIndex;

  const TodoState({
    this.todos = const [],
    this.themeMode = ThemeMode.light,
    this.lastDeleted,
    this.lastDeletedIndex,
  });

  TodoState copyWith({
    List<Todo>? todos,
    ThemeMode? themeMode,
    Todo? lastDeleted,
    int? lastDeletedIndex,
    bool clearDeleted = false,
  }) {
    return TodoState(
      todos: todos ?? this.todos,
      themeMode: themeMode ?? this.themeMode,
      lastDeleted: clearDeleted ? null : (lastDeleted ?? this.lastDeleted),
      lastDeletedIndex: clearDeleted
          ? null
          : (lastDeletedIndex ?? this.lastDeletedIndex),
    );
  }
}

class TodoNotifier extends Notifier<TodoState> {
  @override
  TodoState build() => const TodoState();

  void toggleTheme() {
    final nextMode = state.themeMode == ThemeMode.light
        ? ThemeMode.dark
        : ThemeMode.light;
    state = state.copyWith(themeMode: nextMode);
  }

  void addTodo({required String title, String? note, DateTime? dueDate}) {
    final trimmedNote = note?.trim();
    final newTodo = Todo(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title.trim(),
      note: (trimmedNote == null || trimmedNote.isEmpty) ? null : trimmedNote,
      dueDate: dueDate,
    );
    state = state.copyWith(todos: [...state.todos, newTodo]);
  }

  void toggleTodo(String id) {
    final updatedList = state.todos
        .map((t) => t.id == id ? t.copyWith(isDone: !t.isDone) : t)
        .toList();
    state = state.copyWith(todos: updatedList);
  }

  void editTodo({
    required String id,
    required String newTitle,
    String? note,
    DateTime? dueDate,
  }) {
    final trimmedNote = note?.trim();
    final updatedList = state.todos
        .map(
          (t) => t.id == id
              ? t.copyWith(
                  title: newTitle.trim(),
                  note: (trimmedNote == null || trimmedNote.isEmpty)
                      ? null
                      : trimmedNote,
                  dueDate: dueDate,
                  clearDueDate: dueDate == null,
                )
              : t,
        )
        .toList();
    state = state.copyWith(todos: updatedList);
  }

  void deleteTodo(String id) {
    final index = state.todos.indexWhere((t) => t.id == id);
    if (index == -1) return;
    final deletedTodo = state.todos[index];
    final updatedList = [...state.todos]..removeAt(index);

    state = state.copyWith(
      todos: updatedList,
      lastDeleted: deletedTodo,
      lastDeletedIndex: index,
    );
  }

  void undoDelete() {
    if (state.lastDeleted == null || state.lastDeletedIndex == null) return;
    final updatedList = [...state.todos]
      ..insert(state.lastDeletedIndex!, state.lastDeleted!);

    state = state.copyWith(todos: updatedList, clearDeleted: true);
  }
}

final todoProvider = NotifierProvider<TodoNotifier, TodoState>(
  TodoNotifier.new,
);
