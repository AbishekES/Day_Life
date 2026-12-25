import 'package:daylife/app.dart';
import 'package:daylife/screens/auth/login_screen.dart';
import 'package:daylife/screens/onboarding/onboarding_screen.dart';
import 'package:daylife/state/auth_provider.dart';
import 'package:daylife/state/data_scope.dart';
import 'package:daylife/state/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _app(AuthProvider auth) => MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: ThemeProvider()),
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProxyProvider<AuthProvider, DataScope>(
          create: (ctx) => DataScope(auth),
          update: (ctx, a, prev) => prev ?? DataScope(a),
        ),
      ],
      child: const DayLifeApp(),
    );

void main() {
  testWidgets('first launch shows the 4-page onboarding, then routes to login',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final auth = AuthProvider();
    await auth.init();
    expect(auth.onboardingCompleted, isFalse);

    await tester.pumpWidget(_app(auth));
    await tester.pump();

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(
      find.text('Structure your entire day, not just a checklist'),
      findsOneWidget,
    );
    expect(find.text('Skip'), findsOneWidget);

    // Page 1 → 2 → 3 → 4.
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
    }
    expect(
      find.text('Set your wake-up & alarm permissions'),
      findsOneWidget,
    );
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(auth.onboardingCompleted, isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(AuthProvider.onboardingPrefsKey), isTrue);

    auth.dispose();
  });
}
