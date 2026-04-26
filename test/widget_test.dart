import 'package:flutter_test/flutter_test.dart';
import 'package:smart_tour_flutter/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    // We skip the actual initialization in tests as it requires Firebase mocking
    await tester.pumpWidget(const SmartTourApp());

    // Verify that the splash screen text appears
    expect(find.text('SMART TOUR'), findsOneWidget);
  });
}
