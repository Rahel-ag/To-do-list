import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../domain/models.dart';
import 'todo_notifier.dart';

class TodoFormScreen extends ConsumerStatefulWidget {
  final Todo? existingTodo;

  const TodoFormScreen({super.key, this.existingTodo});

  @override
  ConsumerState<TodoFormScreen> createState() => _TodoFormScreenState();
}

class _TodoFormScreenState extends ConsumerState<TodoFormScreen> {
  late final TextEditingController _controller;
  static const int _maxLength = 60;

  bool get _isEditing => widget.existingTodo != null;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.existingTodo?.title ?? '');
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    if (_isEditing) {
      ref.read(todoProvider.notifier).editTodo(widget.existingTodo!.id, text);
    } else {
      ref.read(todoProvider.notifier).addTodo(text);
    }
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? cs.surface : Colors.white,
      appBar: AppBar(title: Text(_isEditing ? 'Edit Task' : 'New Task')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left-aligned italic "To Do List" heading with no border box
              Text(
                'To Do List',
                style: tt.titleLarge?.copyWith(
                  color: cs.primary,
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSpacing.m),

              // Clean card input matching Screen 1's task card style
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.m,
                  vertical: AppSpacing.s,
                ),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_box_outline_blank_rounded,
                      color: cs.onSurfaceVariant,
                      size: 22,
                    ),
                    const SizedBox(width: AppSpacing.m),
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        autofocus: true,
                        maxLength: _maxLength,
                        style: tt.bodyLarge,
                        decoration: const InputDecoration(
                          hintText: 'What needs to be done?',
                          counterText: '',
                          border: InputBorder.none,
                        ),
                        onSubmitted: (_) => _save(),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s),

              // Helper text & live character count
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Keep it short and clear.',
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                  Text(
                    '${_controller.text.length}/$_maxLength',
                    style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
              ),

              const Spacer(),

              // Balanced bottom buttons spanning across the bottom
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
                      onPressed: _save,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: Icon(
                        _isEditing ? Icons.check : Icons.add,
                        size: 18,
                      ),
                      label: Text(_isEditing ? 'Update Task' : 'Add Task'),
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
