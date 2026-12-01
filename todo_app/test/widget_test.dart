import 'package:flutter_test/flutter_test.dart';
import 'package:intent_circle_todo/main.dart';

void main() {
  testWidgets('app opens with its title and empty state', (tester) async {
    await tester.pumpWidget(const IntentCircleTodoApp());
    await tester.pumpAndSettle();

    expect(find.text('Daylist'), findsOneWidget);
    expect(find.text('Nothing on your list yet'), findsOneWidget);
  });
}
