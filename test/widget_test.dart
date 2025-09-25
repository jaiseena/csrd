import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:new_flutter/main.dart';

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      const MyApp(
        isLoggedIn: false, // dummy value for testing
        role: 'user', // dummy value for testing
        panchayath: '', // dummy value for testing
      ),
    );

    // Optional: Verify initial UI elements
    expect(find.text('Welcome Back!'), findsOneWidget);

    // If you have a counter in your UI:
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    // Tap the '+' icon and trigger a frame (if exists in UI)
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    // Verify that counter has incremented (if counter exists)
    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });
}
