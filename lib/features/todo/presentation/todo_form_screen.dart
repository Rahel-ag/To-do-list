import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../domain/models.dart';
import 'todo_notifier.dart';

class TodoFormScreen extends ConsumerStatefulWidget {
  final String? todoId;

  const TodoFormScreen({super.key, this.todoId});

  @override
  ConsumerState<TodoFormScreen> createState() => _TodoFormScreenState();
}

class _TodoFormScreenState extends ConsumerState<TodoFormScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _noteController;
  DateTime? _dueDate;
  bool _initialized = false;

  bool get _isEditing => widget.todoId != null;

  Todo? _findTodo(List<Todo> todos) {
    if (widget.todoId == null) return null;
    for (final t in todos) {
      if (t.id == widget.todoId) return t;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _noteController = TextEditingController();
    _titleController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  void _save(Todo? existingTodo) {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;

    if (_isEditing && existingTodo != null) {
      ref
          .read(todoProvider.notifier)
          .editTodo(
            id: existingTodo.id,
            newTitle: title,
            note: _noteController.text,
            dueDate: _dueDate,
          );
    } else {
      ref
          .read(todoProvider.notifier)
          .addTodo(title: title, note: _noteController.text, dueDate: _dueDate);
    }
    context.pop();
  }

  void _delete(Todo existingTodo) {
    ref.read(todoProvider.notifier).deleteTodo(existingTodo.id);
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearMaterialBanners();
    messenger.showMaterialBanner(
      MaterialBanner(
        content: Text('Deleted "${existingTodo.title}"'),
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
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final todos = ref.watch(todoProvider.select((s) => s.todos));
    final existingTodo = _findTodo(todos);
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_isEditing && existingTodo == null) {
      return Scaffold(
        backgroundColor: isDark ? cs.surface : Colors.white,
        appBar: AppBar(title: const Text('Todo Detail')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Todo not found', style: tt.titleMedium),
              const SizedBox(height: AppSpacing.m),
              OutlinedButton(
                onPressed: () => context.go('/'),
                child: const Text('Back to list'),
              ),
            ],
          ),
        ),
      );
    }

    if (!_initialized && existingTodo != null) {
      _titleController.text = existingTodo.title;
      _noteController.text = existingTodo.note ?? '';
      _dueDate = existingTodo.dueDate;
      _initialized = true;
    }

    final isTitleEmpty = _titleController.text.trim().isEmpty;

    return Scaffold(
      backgroundColor: isDark ? cs.surface : Colors.white,
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Todo' : 'New Todo'),
        actions: [
          if (_isEditing && existingTodo != null)
            IconButton(
              tooltip: 'Delete Todo',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _delete(existingTodo),
            ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.l),
              Text(
                'To Do List',
                style: tt.titleLarge?.copyWith(
                  color: cs.primary,
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSpacing.m),

              TextField(
                controller: _titleController,
                autofocus: !_isEditing,
                decoration: const InputDecoration(
                  labelText: 'Title *',
                  hintText: 'What needs to be done?',
                  border: OutlineInputBorder(),
                ),
                onSubmitted: (_) => _save(existingTodo),
              ),
              const SizedBox(height: AppSpacing.m),

              TextField(
                controller: _noteController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                  hintText: 'Add extra details...',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: AppSpacing.m),

              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: _pickDueDate,
                    icon: const Icon(Icons.calendar_today, size: 18),
                    label: Text(
                      _dueDate == null
                          ? 'Set due date'
                          : 'Due: ${_dueDate!.year}-${_dueDate!.month.toString().padLeft(2, '0')}-${_dueDate!.day.toString().padLeft(2, '0')}',
                    ),
                  ),
                  if (_dueDate != null) ...[
                    const SizedBox(width: AppSpacing.s),
                    IconButton(
                      tooltip: 'Clear due date',
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(() => _dueDate = null),
                    ),
                  ],
                ],
              ),

              const Spacer(),

              // Cancel & Save Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => context.pop(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.m),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: isTitleEmpty
                          ? null
                          : () => _save(existingTodo),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text('Save'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
