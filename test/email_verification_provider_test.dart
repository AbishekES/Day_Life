import 'dart:async';

import 'package:daylife/state/auth_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_auth_gateway.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeAuthGateway gateway;
  late AuthProvider auth;
  late DateTime now;

  Future<void> flush() => Future<void>.delayed(Duration.zero);

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      AuthProvider.onboardingPrefsKey: true,
    });
    gateway = FakeAuthGateway();
    now = DateTime(2026, 1, 1, 12);
    auth = AuthProvider(gateway: gateway, now: () => now);
    await auth.init();
  });

  tearDown(() async {
    auth.dispose();
    await gateway.dispose();
  });

  Future<void> signUpPending({String email = 'new@example.com'}) async {
    final error = await auth.signUp(email: email, password: 'secret1');
    expect(error, isNull);
    expect(auth.requiresEmailVerification, isTrue);
  }

  group('registration', () {
    test(
        'signUp with confirmation on keeps the email pending and does not sign in',
        () async {
      final error = await auth.signUp(
        email: 'new@example.com',
        password: 'secret1',
        fullName: 'New User',
      );

      expect(error, isNull);
      expect(gateway.signUpCalls, hasLength(1));
      expect(gateway.signUpCalls.single.email, 'new@example.com');
      expect(gateway.signUpCalls.single.password, 'secret1');
      expect(gateway.signUpCalls.single.displayName, 'New User');

      expect(auth.isAuthenticated, isFalse);
      expect(auth.user, isNull);
      expect(auth.requiresEmailVerification, isTrue);
      expect(auth.pendingEmail, 'new@example.com');
      expect(auth.lastError, isNull);
      expect(auth.isBusy, isFalse);
      expect(
        auth.resendCooldownRemaining,
        AuthProvider.resendCooldownSeconds,
      );

      await flush();
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getString(AuthProvider.pendingVerificationPrefsKey),
        'new@example.com',
      );
    });

    test('signUp sends verification email and marks pending unverified',
        () async {
      gateway.signUpResponse = testUser(
        email: 'auto@example.com',
        emailVerified: false,
        displayName: 'Auto',
      );

      final error =
          await auth.signUp(email: 'auto@example.com', password: 'secret1');

      expect(error, isNull);
      expect(auth.isAuthenticated, isFalse);
      expect(auth.email, 'auto@example.com');
      expect(auth.displayName, 'Auto');
      expect(auth.requiresEmailVerification, isTrue);
      expect(auth.pendingEmail, 'auto@example.com');
      expect(auth.resendCooldownRemaining, AuthProvider.resendCooldownSeconds);
    });

    test('signUp exposes a loading state while in flight', () async {
      gateway.signUpGate = Completer<void>();

      final future =
          auth.signUp(email: 'new@example.com', password: 'secret1');
      await flush();
      expect(auth.isBusy, isTrue);

      gateway.signUpGate!.complete();
      expect(await future, isNull);
      expect(auth.isBusy, isFalse);
    });

    test('signUp maps duplicate-email errors to a helpful message', () async {
      gateway.signUpError = authError(
        'email-already-in-use',
        message: 'User already registered',
      );

      final error =
          await auth.signUp(email: 'new@example.com', password: 'secret1');

      expect(error, 'That email is already registered. Try signing in.');
      expect(auth.requiresEmailVerification, isFalse);
      expect(auth.isAuthenticated, isFalse);
      expect(auth.isBusy, isFalse);
    });

    test('signUp survives network failures', () async {
      gateway.signUpError = authError(
        'network-request-failed',
        message: 'Failed host lookup',
      );

      final error =
          await auth.signUp(email: 'new@example.com', password: 'secret1');

      expect(error, 'Network error. Check your connection and try again.');
      expect(auth.lastError, error);
      expect(auth.requiresEmailVerification, isFalse);
      expect(auth.isBusy, isFalse);
    });

    test('pending verification survives an app restart', () async {
      await signUpPending(email: 'restart@example.com');
      await flush();

      final restartedGateway = FakeAuthGateway();
      final restarted = AuthProvider(gateway: restartedGateway);
      await restarted.init();

      expect(restarted.requiresEmailVerification, isTrue);
      expect(restarted.pendingEmail, 'restart@example.com');
      expect(restarted.isAuthenticated, isFalse);

      restarted.clearPendingVerification();
      await flush();
      expect(restarted.requiresEmailVerification, isFalse);
      expect(restarted.pendingEmail, isNull);

      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getString(AuthProvider.pendingVerificationPrefsKey),
        isNull,
      );

      restarted.dispose();
      await restartedGateway.dispose();
    });
  });

  group('verifyEmail', () {
    test('reloads user and checks emailVerified', () async {
      await signUpPending(email: 'new@example.com');
      await flush();

      // Simulate the user clicking the verification link: Firebase now
      // reports the user as verified.
      gateway.currentUser = testUser(
        email: 'new@example.com',
        emailVerified: true,
      );
      gateway.emit(testUser(email: 'new@example.com', emailVerified: true));

      final error = await auth.verifyEmail();

      expect(error, isNull);
      expect(gateway.verifyCalls, hasLength(1));
      expect(gateway.verifyCalls.single.email, 'new@example.com');

      expect(auth.isAuthenticated, isTrue);
      expect(auth.email, 'new@example.com');
      expect(auth.requiresEmailVerification, isFalse);
      expect(auth.pendingEmail, isNull);
      expect(auth.lastError, isNull);
      expect(auth.isBusy, isFalse);
      expect(auth.resendCooldownRemaining, 0);

      await flush();
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getString(AuthProvider.pendingVerificationPrefsKey),
        isNull,
      );
    });

    test('requires a pending email verification', () async {
      final error = await auth.verifyEmail();

      expect(error, 'There is no email waiting for verification.');
      expect(gateway.verifyCalls, isEmpty);
      expect(auth.isAuthenticated, isFalse);
      expect(auth.isBusy, isFalse);
    });

    test('reports unverified email and keeps the pending email', () async {
      await signUpPending();
      gateway.currentUser = testUser(
        email: 'new@example.com',
        emailVerified: false,
      );

      final error = await auth.verifyEmail();

      expect(error, contains('not verified yet'));
      expect(auth.lastError, error);
      expect(auth.isAuthenticated, isFalse);
      expect(auth.requiresEmailVerification, isTrue);
      expect(auth.pendingEmail, 'new@example.com');
      expect(auth.isBusy, isFalse);
    });

    test('survives network failures during verification', () async {
      await signUpPending();
      gateway.verifyError = authError(
        'network-request-failed',
        message: 'SocketException: offline',
      );

      final error = await auth.verifyEmail();

      expect(error, 'Network error. Check your connection and try again.');
      expect(auth.isAuthenticated, isFalse);
      expect(auth.requiresEmailVerification, isTrue);
      expect(auth.isBusy, isFalse);
    });
  });

  group('resendVerificationEmail', () {
    test('enforces the cooldown, then resends', () async {
      await signUpPending(email: 'new@example.com');
      expect(
        auth.resendCooldownRemaining,
        AuthProvider.resendCooldownSeconds,
      );

      final blocked = await auth.resendVerificationEmail();
      expect(blocked, contains('wait 60s'));
      expect(gateway.resendCalls, isEmpty);

      now = now.add(const Duration(seconds: 61));
      expect(auth.resendCooldownRemaining, 0);

      final ok = await auth.resendVerificationEmail();
      expect(ok, isNull);
      expect(gateway.resendCalls, hasLength(1));
      expect(gateway.resendCalls.single.email, 'new@example.com');
      expect(
        auth.resendCooldownRemaining,
        AuthProvider.resendCooldownSeconds,
      );

      final blockedAgain = await auth.resendVerificationEmail();
      expect(blockedAgain, contains('wait 60s'));
      expect(gateway.resendCalls, hasLength(1));
    });

    test('requires a pending email verification', () async {
      final error = await auth.resendVerificationEmail();

      expect(error, 'There is no email waiting for verification.');
      expect(gateway.resendCalls, isEmpty);
    });

    test('surfaces network failures and allows an immediate retry', () async {
      await signUpPending();
      now = now.add(const Duration(seconds: 61));

      gateway.resendError = authError(
        'network-request-failed',
        message: 'Failed host lookup',
      );
      final error = await auth.resendVerificationEmail();

      expect(error, 'Network error. Check your connection and try again.');
      expect(auth.lastError, error);
      expect(auth.isBusy, isFalse);
      expect(auth.resendCooldownRemaining, 0);

      gateway.resendError = null;
      expect(await auth.resendVerificationEmail(), isNull);
      expect(gateway.resendCalls, hasLength(2));
    });
  });

  group('sign-in and session gating', () {
    test('signIn for an unverified account records the pending email',
        () async {
      gateway.signInError = authError(
        'invalid-credential',
        message: 'Invalid credentials',
      );

      final error = await auth.signIn(
        email: 'pending@example.com',
        password: 'secret1',
      );

      expect(error, 'Incorrect email or password.');
      expect(auth.requiresEmailVerification, isFalse);
      expect(auth.pendingEmail, isNull);
      expect(auth.isAuthenticated, isFalse);
      expect(gateway.signInCalls.single.email, 'pending@example.com');
    });

    test('signIn authenticates a verified user directly', () async {
      gateway.signInResponse = testUser(
        email: 'x@example.com',
        emailVerified: true,
      );

      final error =
          await auth.signIn(email: 'x@example.com', password: 'secret1');

      expect(error, isNull);
      expect(auth.isAuthenticated, isTrue);
      expect(auth.userId, 'x@example.com');
      expect(auth.pendingEmail, isNull);
      expect(auth.email, 'x@example.com');
    });

    test('signIn survives network failures', () async {
      gateway.signInError = authError(
        'network-request-failed',
        message: 'Failed host lookup',
      );

      final error =
          await auth.signIn(email: 'a@b.com', password: 'secret1');

      expect(error, 'Network error. Check your connection and try again.');
      expect(auth.lastError, error);
      expect(auth.isAuthenticated, isFalse);
      expect(auth.isBusy, isFalse);
    });

    test('auth-state listener sets user from stream', () async {
      gateway.emit(testUser(email: 'x@example.com', emailVerified: true));
      await flush();

      expect(auth.isAuthenticated, isTrue);
      expect(auth.email, 'x@example.com');
      expect(auth.requiresEmailVerification, isFalse);
      expect(auth.pendingEmail, isNull);

      gateway.emit(null);
      await flush();

      expect(auth.isAuthenticated, isFalse);
      expect(auth.email, isNull);
    });

    test('signOut clears any pending verification state', () async {
      await signUpPending();
      await flush();

      await auth.signOut();

      expect(auth.isAuthenticated, isFalse);
      expect(auth.requiresEmailVerification, isFalse);
      expect(auth.pendingEmail, isNull);
      expect(auth.resendCooldownRemaining, 0);
      expect(gateway.signOutCalls, 1);
    });
  });
}
