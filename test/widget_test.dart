import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:room_expense/app/app.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const RoomExpenseApp());
    await tester.pump(const Duration(milliseconds: 2000));
    expect(find.byType(RoomExpenseApp), findsOneWidget);
  });
}
