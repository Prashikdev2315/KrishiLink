import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kisan_saathi/main.dart';  // Update this with your actual package name

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the app launches without errors
    expect(find.byType(MaterialApp), findsOneWidget);

    // Verify the title 'Your Field' is displayed
    expect(find.text('Your Field'), findsOneWidget);

    // Verify the phase text is displayed
    expect(find.text('Phase 1: Soil Preparation'), findsOneWidget);
  });
}