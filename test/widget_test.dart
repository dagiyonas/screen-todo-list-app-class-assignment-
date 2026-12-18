import 'package:flutter_test/flutter_test.dart';
import 'package:screen_todo_list_app/main.dart';

void main() {
  testWidgets('users can add a task', (tester) async {
    await tester.pumpWidget(const TodoApp());

    await tester.tap(find.text('Add task'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Walk the dog');
    await tester.tap(find.text('Save task'));
    await tester.pumpAndSettle();

    expect(find.text('Walk the dog'), findsOneWidget);
  });
}
