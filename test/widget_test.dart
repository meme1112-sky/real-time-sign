// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:mvp_sign_app/main.dart';

void main() {
      testWidgets('HomeScreen smoke test', (WidgetTester tester) async {
      // Build our app and trigger a frame.
      await tester.pumpWidget(const MVPSignApp());

    // Verify that the HomeScreen is displayed
    expect(find.text('MVP Sign App'), findsOneWidget);
    expect(find.text('Display Mode'), findsOneWidget);
    expect(find.text('GIF'), findsOneWidget);
    expect(find.text('Avatar'), findsOneWidget);
    expect(find.text('Ready to listen'), findsOneWidget);
  });
}
