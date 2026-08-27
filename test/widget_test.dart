import 'package:flutter_test/flutter_test.dart';

import 'package:yesno_app/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const YesNoApp());

    // Verify that our app renders the TradeScreen with the balance
    expect(find.text('Demo account'), findsOneWidget);
  });
}
