import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:day_life/app/router/app_router.dart';
import 'package:day_life/app/theme/app_theme.dart';
import 'package:day_life/core/auth/auth_session_controller.dart';
import 'package:day_life/presentation/screens/auth/login_screen.dart';
import 'package:day_life/presentation/screens/home/home_screen.dart';
import 'package:day_life/presentation/screens/onboarding/onboarding_screen.dart';
import 'package:day_life/presentation/screens/auth/register_screen.dart';
import 'package:day_life/presentation/screens/settings/settings_screen.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final route in [
    '/home',
    '/timeline',
    '/calendar',
    '/stats',
    '/planner',
    '/settings',
  ]) {
    testWidgets('unauthenticated $route deep link redirects to login', (
      tester,
    ) async {
      final session = AuthSessionController.forTesting();
      final router = createAppRouter(
        initialLocation: route,
        authSession: session,
      );
      addTearDown(router.dispose);
      addTearDown(session.dispose);

      await tester.pumpWidget(_app(router));
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(SettingsScreen), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('splash, onboarding, login, and register flow connects', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final session = AuthSessionController.forTesting();
    final router = createAppRouter(initialLocation: '/', authSession: session);
    addTearDown(router.dispose);
    addTearDown(session.dispose);

    await tester.pumpWidget(_app(router));
    await tester.pump(const Duration(seconds: 4));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(OnboardingScreen), findsOneWidget);
    await tester.ensureVisible(find.text('Skip'));
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);

    await tester.ensureVisible(find.text('Create an account'));
    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();
    expect(find.byType(RegisterScreen), findsOneWidget);

    await tester.ensureVisible(find.text('Sign in'));
    await tester.tap(find.text('Sign in').last);
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Guest Mode explicitly opens the protected shell', (
    tester,
  ) async {
    final session = AuthSessionController.forTesting();
    final router = createAppRouter(
      initialLocation: '/login',
      authSession: session,
    );
    addTearDown(router.dispose);
    addTearDown(session.dispose);

    await tester.pumpWidget(_app(router));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.ensureVisible(find.text('Continue as Guest'));
    await tester.tap(find.text('Continue as Guest'));
    await tester.pumpAndSettle();

    expect(session.isGuestSession, isTrue);
    expect(
      (await SharedPreferences.getInstance()).getBool('daylife_guest_session'),
      isTrue,
    );
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('guest can leave the shell from settings', (tester) async {
    final session = AuthSessionController.forTesting(guest: true);
    final router = createAppRouter(
      initialLocation: '/settings',
      authSession: session,
    );
    addTearDown(router.dispose);
    addTearDown(session.dispose);

    await tester.pumpWidget(_app(router));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Exit Guest Mode'));
    await tester.pumpAndSettle();

    expect(session.isGuestSession, isFalse);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Widget _app(GoRouter router) => MaterialApp.router(
  routerConfig: router,
  theme: AppTheme.darkTheme,
  darkTheme: AppTheme.darkTheme,
);
