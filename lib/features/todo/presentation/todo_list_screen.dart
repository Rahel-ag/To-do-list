import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import 'todo_notifier.dart';

class TodoListScreen extends ConsumerWidget {
  const TodoListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(todoProvider);
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? cs.surface : Colors.white,
      appBar: AppBar(
        title: const Text('To Do List'),
        actions: [
          IconButton(
            tooltip: 'Toggle Theme',
            icon: Icon(
              state.themeMode == ThemeMode.light
                  ? Icons.dark_mode
                  : Icons.light_mode,
            ),
            onPressed: () => ref.read(todoProvider.notifier).toggleTheme(),
          ),
        ],
      ),
      body: state.todos.isEmpty
          ? const Center(child: Text('No tasks yet. Tap + to add one!'))
          : ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.m),
              itemCount: state.todos.length,
              itemBuilder: (context, index) {
                final todo = state.todos[index];

                return AnimatedContainer(
                  key: ValueKey(todo.id),
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                  margin: const EdgeInsets.only(bottom: AppSpacing.s),
                  decoration: BoxDecoration(
                    color: todo.isDone
                        ? cs.surfaceContainerHighest.withValues(alpha: 0.45)
                        : cs.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Material(
                    type: MaterialType.transparency,
                    child: ListTile(
                      leading: Checkbox(
                        value: todo.isDone,
                        onChanged: (_) =>
                            ref.read(todoProvider.notifier).toggleTodo(todo.id),
                      ),
                      title: Text(
                        todo.title,
                        style: tt.bodyLarge?.copyWith(
                          decoration: todo.isDone
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                          decorationThickness: 2,
                          color: todo.isDone ? cs.outline : cs.onSurface,
                        ),
                      ),
                      onTap: () => context.push('/edit', extra: todo),
                      trailing: IconButton(
                        icon: Icon(Icons.delete_outline, color: cs.error),
                        onPressed: () {
                          ref.read(todoProvider.notifier).deleteTodo(todo.id);
                          final messenger = ScaffoldMessenger.of(context);
                          messenger.clearMaterialBanners();
                          messenger.showMaterialBanner(
                            MaterialBanner(
                              content: Text('Deleted "${todo.title}"'),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    ref
                                        .read(todoProvider.notifier)
                                        .undoDelete();
                                    messenger.hideCurrentMaterialBanner();
                                  },
                                  child: const Text('Undo'),
                                ),
                              ],
                            ),
                          );
                          Future.delayed(const Duration(seconds: 3), () {
                            messenger.hideCurrentMaterialBanner();
                          });
                        },
                      ),
                    ),
                  ),
                ); // <--- THIS exact line closes AnimatedContainer
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/add'),
        child: const Icon(Icons.add),
      ),
    );
  }
}
