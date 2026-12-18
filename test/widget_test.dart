// DayLife Widget Tests
// Basic tests for the DayLife app

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:day_life/main.dart';

void main() {
  testWidgets('DayLife app loads with dark theme', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: DayLifeApp()));

    // Verify the app builds without errors
    expect(find.byType(MaterialApp), findsOneWidget);
    await _pumpPastSplash(tester);
  });

  testWidgets('Splash screen shows DayLife branding', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: DayLifeApp()));

    // Check for DayLife text
    expect(find.text('DayLife'), findsOneWidget);
    expect(find.text('Plan Your Day. Live Your Life.'), findsOneWidget);
    await _pumpPastSplash(tester);
  });

  testWidgets('App uses dark theme by default', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: DayLifeApp()));

    // Check that dark theme is applied (scaffold background should be dark)
    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.themeMode, ThemeMode.dark);
    await _pumpPastSplash(tester);
  });
}

Future<void> _pumpPastSplash(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 4));
  await tester.pumpAndSettle();
}
