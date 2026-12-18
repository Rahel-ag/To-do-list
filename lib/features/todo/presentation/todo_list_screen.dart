import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme.dart';
import 'todo_notifier.dart';

class TodoListScreen extends ConsumerWidget {
    const TodoListScreen({super.key});
    
@override
Widget build(BuildContext context, WidgetRef ref){
    final state = ref.watch(todoProvider);
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    return Scaffold(
        appBar: AppBar(
        title: const Text('My Tasks'),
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
                        ? cs.surfaceContainerHighest.withValues(alpha: 0.5)
                        : cs.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: Checkbox(
                      value: todo.isDone,
                      onChanged: (_) =>
                          ref.read(todoProvider.notifier).toggleTodo(todo.id),
                    ),
                    title: Text(
                      todo.title,
                      style: tt.bodyLarge?.copyWith(
                        decoration:
                            todo.isDone ? TextDecoration.lineThrough : null,
                        color: todo.isDone ? cs.outline : cs.onSurface,
                      ),
                    ),
                    onTap: () => context.push('/edit', extra: todo),
                    trailing: IconButton(
                      icon: Icon(Icons.delete_outline, color: cs.error),
                      onPressed: () {
                        ref.read(todoProvider.notifier).deleteTodo(todo.id);
                        ScaffoldMessenger.of(context)
                          ..clearSnackBars()
                          ..showSnackBar(
                            SnackBar(
                              content: Text('Deleted "${todo.title}"'),
                              action: SnackBarAction(
                                label: 'Undo',
                                onPressed: () => ref
                                    .read(todoProvider.notifier)
                                    .undoDelete(),
                              ),
                            ),
                          );
                      },
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/add'),
        child: const Icon(Icons.add),
      ),
    );
  }
}
