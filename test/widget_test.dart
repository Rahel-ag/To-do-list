import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo_app/main.dart';

void main() {
  testWidgets('TodoApp renders empty state', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: TodoApp()));

    expect(find.text('To Do List'), findsOneWidget);
    expect(find.text('No todos yet.'), findsOneWidget);
    expect(find.text('Add your first todo'), findsOneWidget);
  });
}
