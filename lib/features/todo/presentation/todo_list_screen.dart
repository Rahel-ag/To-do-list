import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import 'todo_notifier.dart';

class TodoListScreen extends ConsumerWidget {
  const TodoListScreen({super.key});

  String _formatDate(DateTime date) {
    final y = date.year.toString();
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return 'Due: $y-$m-$d';
  }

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
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'No todos yet.',
                    style: tt.bodyLarge?.copyWith(color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: AppSpacing.m),
                  FilledButton.icon(
                    onPressed: () => context.push('/todo/new'),
                    icon: const Icon(Icons.add),
                    label: const Text('Add your first todo'),
                  ),
                ],
              ),
            )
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
                      subtitle: todo.dueDate != null
                          ? Text(
                              _formatDate(todo.dueDate!),
                              style: tt.bodySmall?.copyWith(color: cs.primary),
                            )
                          : null,
                      onTap: () => context.push('/todo/${todo.id}'),
                      trailing: IconButton(
                        icon: Icon(Icons.delete_outline, color: cs.error),
                        onPressed: () =>
                            _deleteWithUndo(context, ref, todo.id, todo.title),
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/todo/new'),
        child: const Icon(Icons.add),
      ),
    );
  }
}

void _deleteWithUndo(
  BuildContext context,
  WidgetRef ref,
  String id,
  String title,
) {
  ref.read(todoProvider.notifier).deleteTodo(id);
  final messenger = ScaffoldMessenger.of(context);
  messenger.clearMaterialBanners();
  messenger.showMaterialBanner(
    MaterialBanner(
      content: Text('Deleted "$title"'),
      actions: [
        TextButton(
          onPressed: () {
            ref.read(todoProvider.notifier).undoDelete();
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
}
