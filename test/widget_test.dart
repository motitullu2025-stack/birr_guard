import 'package:flutter_test/flutter_test.dart';

import 'package:birr_guard/main.dart';

void main() {
  testWidgets('shows the 200 Birr scan screen and navigation',
      (WidgetTester tester) async {
    await tester.pumpWidget(const BirrGuardApp());

    expect(find.text('BirrGuard'), findsOneWidget);
    expect(find.text('200 Birr note'), findsOneWidget);
    expect(find.text('Scan note'), findsOneWidget);

    await tester.tap(find.text('Guide'));
    await tester.pumpAndSettle();

    expect(find.text('Safety guide'), findsOneWidget);
    expect(find.text('Use bright, even light'), findsOneWidget);
  });
}
