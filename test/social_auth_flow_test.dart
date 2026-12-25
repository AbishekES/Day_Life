import 'dart:async';

import 'package:daylife/app.dart';
import 'package:daylife/database/app_database.dart';
import 'package:daylife/screens/auth/login_screen.dart';
import 'package:daylife/screens/auth/register_screen.dart';
import 'package:daylife/screens/main/main_shell.dart';
import 'package:daylife/state/auth_provider.dart';
import 'package:daylife/state/data_scope.dart';
import 'package:daylife/state/social_auth_gateway.dart';
import 'package:daylife/state/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_auth_gateway.dart';
import 'support/fake_social_auth_gateway.dart';

Widget _app(AuthProvider auth, DataScope scope) => MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: ThemeProvider()),
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider.value(value: scope),
      ],
      child: const DayLifeApp(),
    );

/// Keeps the authenticated route on its "Preparing your data…" gate so these
/// tests never mount the five-tab shell or a platform database.
class _GatedDataScope extends DataScope {
  _GatedDataScope(super.auth);

  @override
  bool isOpenFor(String userId) => false;

  @override
  Future<AppDatabase> ensureOpen() => Completer<AppDatabase>().future;
}

void main() {
  late FakeAuthGateway gateway;
  late FakeSocialAuthGateway social;
  late AuthProvider auth;
  late DataScope scope;

  setUp(() {
    SharedPreferences.setMockInitialValues({
      AuthProvider.onboardingPrefsKey: true,
    });
    gateway = FakeAuthGateway();
    social = FakeSocialAuthGateway();
    auth = AuthProvider(gateway: gateway, socialGateway: social);
    scope = _GatedDataScope(auth);
  });

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
  }

  Future<void> dismissSnackBars(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 500));
  }

  void socialTest(
    String description,
    Future<void> Function(WidgetTester tester) body,
  ) {
    testWidgets(description, (tester) async {
      try {
        await body(tester);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        auth.dispose();
        scope.dispose();
        await gateway.dispose();
      }
    });
  }

  Future<void> openLogin(WidgetTester tester) async {
    await auth.init();
    await tester.pumpWidget(_app(auth, scope));
    await tester.pump();
    expect(find.byType(LoginScreen), findsOneWidget);
  }

  socialTest('login and register screens offer Google and Apple sign-in',
      (tester) async {
    await openLogin(tester);
    expect(find.byKey(const Key('google_sign_in_button')), findsOneWidget);
    expect(find.byKey(const Key('apple_sign_in_button')), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Continue with Apple'), findsOneWidget);

    await tapVisible(tester, find.text('New to DayLife? Create account'));
    await settle(tester);
    expect(find.byType(RegisterScreen), findsOneWidget);
    expect(find.byKey(const Key('google_sign_in_button')), findsOneWidget);
    expect(find.byKey(const Key('apple_sign_in_button')), findsOneWidget);
  });

  socialTest('Google sign-in signs in and routes to the authenticated gate',
      (tester) async {
    await openLogin(tester);

    await tapVisible(tester, find.byKey(const Key('google_sign_in_button')));
    await settle(tester);

    expect(social.googleCalls, 1);
    expect(gateway.idTokenCalls, hasLength(1));
    expect(gateway.idTokenCalls.single.provider, 'google.com');
    expect(gateway.idTokenCalls.single.idToken, 'google-id-token');
    expect(gateway.idTokenCalls.single.accessToken, 'google-access-token');

    expect(auth.isAuthenticated, isTrue);
    expect(auth.email, 'google@example.com');
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.byType(DataGate), findsOneWidget);
    expect(find.text('Preparing your data…'), findsOneWidget);
  });

  socialTest('Apple sign-in exchanges the identity token and signs in',
      (tester) async {
    await openLogin(tester);

    await tapVisible(tester, find.byKey(const Key('apple_sign_in_button')));
    await settle(tester);

    expect(social.appleCalls, 1);
    expect(gateway.idTokenCalls, hasLength(1));
    expect(gateway.idTokenCalls.single.provider, 'apple.com');
    expect(gateway.idTokenCalls.single.idToken, 'apple-id-token');

    expect(auth.isAuthenticated, isTrue);
    expect(auth.email, 'apple@example.com');
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.byType(DataGate), findsOneWidget);
  });

  socialTest('disabled provider shows a clear error without opening the picker',
      (tester) async {
    gateway.enabledProviders = {};
    await openLogin(tester);

    await tapVisible(tester, find.byKey(const Key('google_sign_in_button')));
    await settle(tester);

    expect(
      find.text('Google sign-in is not enabled for this project.'),
      findsOneWidget,
    );
    expect(social.googleCalls, 0);
    expect(gateway.idTokenCalls, isEmpty);
    expect(auth.isAuthenticated, isFalse);
    expect(find.byType(LoginScreen), findsOneWidget);
    await dismissSnackBars(tester);
  });

  socialTest('cancelling the native picker stays on login without an error',
      (tester) async {
    social.googleCredential = null;
    await openLogin(tester);

    await tapVisible(tester, find.byKey(const Key('google_sign_in_button')));
    await settle(tester);

    expect(social.googleCalls, 1);
    expect(gateway.idTokenCalls, isEmpty);
    expect(auth.isAuthenticated, isFalse);
    expect(auth.lastError, isNull);
    expect(find.byType(SnackBar), findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  socialTest('native configuration errors are shown in a snackbar',
      (tester) async {
    social.appleError = const SocialAuthException(
      'Apple Sign-In failed. Please try again.',
    );
    await openLogin(tester);

    await tapVisible(tester, find.byKey(const Key('apple_sign_in_button')));
    await settle(tester);

    expect(find.text('Apple Sign-In failed. Please try again.'), findsOneWidget);
    expect(gateway.idTokenCalls, isEmpty);
    expect(auth.isAuthenticated, isFalse);
    expect(find.byType(LoginScreen), findsOneWidget);
    await dismissSnackBars(tester);
  });

  socialTest('buttons are disabled while a sign-in is in flight',
      (tester) async {
    social.googleGate = Completer<void>();
    await openLogin(tester);

    await tapVisible(tester, find.byKey(const Key('google_sign_in_button')));
    await tester.pump();

    expect(
      tester
          .widget<OutlinedButton>(
            find.byKey(const Key('google_sign_in_button')),
          )
          .onPressed,
      isNull,
    );
    expect(
      tester
          .widget<OutlinedButton>(
            find.byKey(const Key('apple_sign_in_button')),
          )
          .onPressed,
      isNull,
    );
    expect(auth.isBusy, isTrue);

    social.googleGate!.complete();
    await settle(tester);
    expect(auth.isAuthenticated, isTrue);
    expect(find.byType(DataGate), findsOneWidget);
  });

  socialTest('buttons show "not available" when provider is not supported on platform',
      (tester) async {
    // When native providers are empty, the auth provider reports the platform
    // does not support social sign-in.
    social.nativeProviders = {};
    await openLogin(tester);

    await tapVisible(tester, find.byKey(const Key('apple_sign_in_button')));
    await settle(tester);

    expect(
      find.text('Apple sign-in is not available on this platform.'),
      findsOneWidget,
    );
    expect(auth.isAuthenticated, isFalse);
    expect(find.byType(LoginScreen), findsOneWidget);
    await dismissSnackBars(tester);
  });
}
