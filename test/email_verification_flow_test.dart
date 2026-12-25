import 'dart:async';

import 'package:daylife/app.dart';
import 'package:daylife/database/app_database.dart';
import 'package:daylife/screens/auth/email_verification_screen.dart';
import 'package:daylife/screens/auth/login_screen.dart';
import 'package:daylife/screens/auth/register_screen.dart';
import 'package:daylife/screens/main/main_shell.dart';
import 'package:daylife/state/auth_provider.dart';
import 'package:daylife/state/data_scope.dart';
import 'package:daylife/state/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_auth_gateway.dart';

Widget _app(AuthProvider auth, DataScope scope) => MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: ThemeProvider()),
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider.value(value: scope),
      ],
      child: const DayLifeApp(),
    );

Finder _formField(String label) => find.byWidgetPredicate(
      // TextFormField does not expose `decoration` publicly; the inner
      // TextField (which has an EditableText descendant) does.
      (w) => w is TextField && w.decoration?.labelText == label,
      skipOffstage: false,
    );

/// Pumps a frame plus a route-transition's worth of time without using
/// `pumpAndSettle` (the cooldown timer keeps scheduling frames).
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}

/// Scrolls [finder] into view (the auth screens scroll on small viewports)
/// before tapping it.
Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
}

/// Lets the current SnackBar time out and finish its exit animation so it does
/// not cover controls at the bottom of the scroll view.
Future<void> _dismissSnackBars(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 5));
  await tester.pump(const Duration(milliseconds: 500));
}

/// Keeps the authenticated route on its "Preparing your data…" gate so this
/// flow test never mounts the five-tab shell (which needs seeded repositories
/// and a platform database).
class _GatedDataScope extends DataScope {
  _GatedDataScope(super.auth);

  @override
  bool isOpenFor(String userId) => false;

  @override
  Future<AppDatabase> ensureOpen() => Completer<AppDatabase>().future;
}

void main() {
  late FakeAuthGateway gateway;
  late AuthProvider auth;
  late DataScope scope;
  late DateTime now;

  setUp(() {
    SharedPreferences.setMockInitialValues({
      AuthProvider.onboardingPrefsKey: true,
    });
    gateway = FakeAuthGateway();
    now = DateTime(2026, 1, 1, 12);
    auth = AuthProvider(gateway: gateway, now: () => now);
    scope = _GatedDataScope(auth);
  });

  // Tears the tree down inside the test body (before the framework checks for
  // pending timers) so the cooldown ticker is always cancelled by dispose().
  void flowTest(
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

  Future<void> openRegister(WidgetTester tester) async {
    await auth.init();
    await tester.pumpWidget(_app(auth, scope));
    await tester.pump();
    expect(find.byType(LoginScreen), findsOneWidget);

    await _tapVisible(tester, find.text('New to DayLife? Create account'));
    await _settle(tester);
    expect(find.byType(RegisterScreen), findsOneWidget);
  }

  Future<void> fillRegisterForm(WidgetTester tester) async {
    await tester.enterText(_formField('Full name'), 'New User');
    await tester.enterText(_formField('Email'), 'new@example.com');
    await tester.enterText(_formField('Password'), 'secret1');
    await tester.enterText(_formField('Confirm password'), 'secret1');
  }

  Future<void> openPendingVerification(WidgetTester tester) async {
    await auth.init();
    final error =
        await auth.signUp(email: 'new@example.com', password: 'secret1');
    expect(error, isNull);
    expect(auth.requiresEmailVerification, isTrue);

    await tester.pumpWidget(_app(auth, scope));
    await tester.pump();
    expect(find.byType(EmailVerificationScreen), findsOneWidget);
  }

  flowTest(
      'registration with email confirmation on opens the verification screen',
      (tester) async {
    await openRegister(tester);
    await fillRegisterForm(tester);

    await _tapVisible(tester, find.text('Create Account'));
    await _settle(tester);

    // Pending verification, not a silent bounce back to Login.
    expect(find.byType(EmailVerificationScreen), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.byType(RegisterScreen), findsNothing);

    expect(gateway.signUpCalls, hasLength(1));
    expect(gateway.signUpCalls.single.email, 'new@example.com');
    expect(gateway.signUpCalls.single.password, 'secret1');
    expect(gateway.signUpCalls.single.displayName, 'New User');

    expect(auth.isAuthenticated, isFalse);
    expect(auth.pendingEmail, 'new@example.com');

    final pending = tester.widget<Text>(find.byKey(const Key('pending_email')));
    expect(pending.data, 'new@example.com');
    expect(find.byKey(const Key('verify_email_button')), findsOneWidget);
    expect(find.text("I've verified"), findsOneWidget);
    expect(find.text('Resend verification email'), findsOneWidget);
    expect(find.text('Resend in 60s'), findsNothing);

    final resend = tester.widget<TextButton>(
      find.byKey(const Key('resend_email_button')),
    );
    expect(resend.onPressed, isNull);

    // Let the registration cooldown finish so no timer outlives the test.
    now = now.add(
      const Duration(seconds: AuthProvider.resendCooldownSeconds + 1),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.text('Resend verification email'), findsOneWidget);
  });

  flowTest('registration failure stays on the register screen',
      (tester) async {
    gateway.signUpError = Exception('[email-already-in-use] User already registered');
    await openRegister(tester);
    await fillRegisterForm(tester);

    await _tapVisible(tester, find.text('Create Account'));
    await _settle(tester);

    expect(find.byType(RegisterScreen), findsOneWidget);
    expect(find.byType(EmailVerificationScreen), findsNothing);
    expect(
      find.text('That email is already registered. Try signing in.'),
      findsOneWidget,
    );
    expect(auth.requiresEmailVerification, isFalse);
    expect(auth.isAuthenticated, isFalse);
  });

  flowTest(
      'verification screen handles unverified, successful verify, and resend',
      (tester) async {
    await openPendingVerification(tester);

    // Not verified yet: tapping "I've verified" reports the email is not verified.
    await _tapVisible(tester, find.byKey(const Key('verify_email_button')));
    await _settle(tester);
    expect(
      find.textContaining('not verified yet'),
      findsOneWidget,
    );
    expect(auth.isAuthenticated, isFalse);
    expect(auth.requiresEmailVerification, isTrue);

    // Simulate the user clicking the verification link: Firebase now reports
    // the user as verified via the auth-state stream.
    gateway.emit(testUser(email: 'new@example.com', emailVerified: true));
    await _settle(tester);

    expect(auth.isAuthenticated, isTrue);
    expect(auth.email, 'new@example.com');
    expect(auth.requiresEmailVerification, isFalse);
    expect(auth.pendingEmail, isNull);
    expect(find.byType(EmailVerificationScreen), findsNothing);
    // The verified session reaches the authenticated route (DataGate), not
    // Login/Register/Verification.
    expect(find.byType(LoginScreen), findsNothing);
    expect(find.byType(RegisterScreen), findsNothing);
    expect(find.byType(DataGate), findsOneWidget);
    expect(find.text('Preparing your data…'), findsOneWidget);
  });

  flowTest('resend verification email respects cooldown and surfaces failures',
      (tester) async {
    await openPendingVerification(tester);

    // Cooldown starts at registration; the button is disabled and counted down.
    expect(find.text('Resend in 60s'), findsOneWidget);
    expect(
      tester
          .widget<TextButton>(find.byKey(const Key('resend_email_button')))
          .onPressed,
      isNull,
    );

    now = now.add(const Duration(seconds: 61));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.text('Resend verification email'), findsOneWidget);
    expect(
      tester
          .widget<TextButton>(find.byKey(const Key('resend_email_button')))
          .onPressed,
      isNotNull,
    );

    // Resend success: loading label, confirmation, new cooldown.
    gateway.resendGate = Completer<void>();
    await _tapVisible(tester, find.byKey(const Key('resend_email_button')));
    await tester.pump();
    expect(find.text('Sending again…'), findsOneWidget);
    gateway.resendGate!.complete();
    await _settle(tester);

    expect(gateway.resendCalls, hasLength(1));
    expect(gateway.resendCalls.single.email, 'new@example.com');
    expect(
      find.text('A new verification email was sent to new@example.com.'),
      findsOneWidget,
    );
    expect(find.text('Resend in 60s'), findsOneWidget);
    expect(
      tester
          .widget<TextButton>(find.byKey(const Key('resend_email_button')))
          .onPressed,
      isNull,
    );
    await _dismissSnackBars(tester);

    // Server-side rate limit: error shown and local cooldown restarted.
    now = now.add(const Duration(seconds: 61));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    gateway.resendGate = null;
    gateway.resendError = Exception(
        '[too-many-requests] Too many attempts. Wait a moment, then try again.');
    await _tapVisible(tester, find.byKey(const Key('resend_email_button')));
    await _settle(tester);
    expect(
      find.text(
        'Too many emails requested. Please wait a bit before trying again.',
      ),
      findsOneWidget,
    );
    expect(find.text('Resend in 60s'), findsOneWidget);
    expect(
      tester
          .widget<TextButton>(find.byKey(const Key('resend_email_button')))
          .onPressed,
      isNull,
    );

    // Network failure: error shown, no cooldown, retry is possible.
    now = now.add(const Duration(seconds: 61));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    gateway.resendError = Exception('[network-request-failed] Failed host lookup');
    await _tapVisible(tester, find.byKey(const Key('resend_email_button')));
    await _settle(tester);
    expect(
      find.text('Network error. Check your connection and try again.'),
      findsOneWidget,
    );
    expect(find.text('Resend verification email'), findsOneWidget);
    expect(
      tester
          .widget<TextButton>(find.byKey(const Key('resend_email_button')))
          .onPressed,
      isNotNull,
    );
    expect(gateway.resendCalls, hasLength(3));
  });

  flowTest(
      'unverified sign-in opens verification screen and can return to login',
      (tester) async {
    gateway.signInError = Exception(
        '[invalid-credential] Incorrect email or password.');
    await auth.init();
    await tester.pumpWidget(_app(auth, scope));
    await tester.pump();
    expect(find.byType(LoginScreen), findsOneWidget);

    await tester.enterText(_formField('Email'), 'pending@example.com');
    await tester.enterText(_formField('Password'), 'secret1');
    await _tapVisible(tester, find.text('Sign In'));
    await _settle(tester);

    expect(find.byType(EmailVerificationScreen), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
    expect(
      tester.widget<Text>(find.byKey(const Key('pending_email'))).data,
      'pending@example.com',
    );
    expect(auth.requiresEmailVerification, isTrue);
    expect(auth.isAuthenticated, isFalse);

    await _tapVisible(tester, find.byKey(const Key('back_to_sign_in_button')));
    await _settle(tester);

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(EmailVerificationScreen), findsNothing);
    expect(auth.requiresEmailVerification, isFalse);
    expect(auth.pendingEmail, isNull);

    // Pump (not Future.delayed) inside testWidgets: FakeAsync only advances
    // through tester.pump, so an awaited delayed future would never complete.
    await tester.pump();
    await tester.pump();
    final prefs = await SharedPreferences.getInstance();
    expect(
      prefs.getString(AuthProvider.pendingVerificationPrefsKey),
      isNull,
    );
  });

  flowTest('pending verification restored on launch opens verification',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      AuthProvider.onboardingPrefsKey: true,
      AuthProvider.pendingVerificationPrefsKey: 'saved@example.com',
    });
    await auth.init();
    await tester.pumpWidget(_app(auth, scope));
    await tester.pump();

    expect(find.byType(EmailVerificationScreen), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('pending_email'))).data,
      'saved@example.com',
    );

    // A fresh session is not in cooldown, so the email can be resent at once.
    expect(find.text('Resend verification email'), findsOneWidget);
  });

  flowTest('verification screen is guarded when nothing is pending',
      (tester) async {
    await auth.init();
    await tester.pumpWidget(_app(auth, scope));
    await tester.pump();
    expect(find.byType(LoginScreen), findsOneWidget);

    GoRouter.of(tester.element(find.byType(LoginScreen))).go('/verify-email');
    await _settle(tester);

    expect(find.byType(EmailVerificationScreen), findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
