import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loveling/main.dart';

void main() {
  testWidgets('Loveling App initial render test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const LovelingApp());

    // Verify that the loading indicator renders initially.
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
