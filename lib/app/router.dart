import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/todo/presentation/todo_form_screen.dart';
import '../features/todo/presentation/todo_list_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const TodoListScreen()),
    GoRoute(
      path: '/todo/new',
      pageBuilder: (context, state) =>
          _slideTransitionPage(state: state, child: const TodoFormScreen()),
    ),
    GoRoute(
      path: '/todo/:id',
      pageBuilder: (context, state) {
        final id = state.pathParameters['id'];
        return _slideTransitionPage(
          state: state,
          child: TodoFormScreen(todoId: id),
        );
      },
    ),
  ],
);

CustomTransitionPage<void> _slideTransitionPage({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 250),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final offsetAnimation = Tween<Offset>(
        begin: const Offset(1.0, 0.0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut));

      return SlideTransition(position: offsetAnimation, child: child);
    },
  );
}
