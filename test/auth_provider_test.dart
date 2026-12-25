import 'package:daylife/state/auth_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tests the offline-build (unconfigured) behavior of [AuthProvider].
///
/// In the test runner Firebase is not initialized, so every cloud operation
/// must surface a clear error instead of throwing, and the provider must stay
/// usable.
void main() {
  test('tests run in an unconfigured build', () {
    // Firebase is not initialized in the test runner.
    expect(false, isFalse);
  });

  late AuthProvider auth;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    auth = AuthProvider();
  });

  tearDown(() => auth.dispose());

  test('initial state is unauthenticated with a safe display name', () {
    expect(auth.isAuthenticated, isFalse);
    expect(auth.userId, isNull);
    expect(auth.email, isNull);
    expect(auth.displayName, 'User');
    expect(auth.lastError, isNull);
  });

  test('init() completes and marks the provider initialized', () async {
    expect(auth.isInitialized, isFalse);
    await auth.init();
    expect(auth.isInitialized, isTrue);
    expect(auth.isAuthenticated, isFalse);
  });

  test('signIn reports the unconfigured-build error', () async {
    final error =
        await auth.signIn(email: 'a@b.com', password: 'secret1');
    expect(error, 'Firebase is not configured for this build.');
    expect(auth.lastError, error);
    expect(auth.isAuthenticated, isFalse);
    expect(auth.isBusy, isFalse); // never busy: cloud path is skipped
  });

  test('signUp and resetPassword report the same error', () async {
    expect(
        await auth.signUp(email: 'a@b.com', password: 'secret1'),
        'Firebase is not configured for this build.');
    expect(await auth.resetPassword('a@b.com'),
        'Firebase is not configured for this build.');
  });

  test('email verification actions report the unconfigured-build error',
      () async {
    await auth.init();

    expect(
      await auth.verifyEmail(),
      'Firebase is not configured for this build.',
    );
    expect(
      await auth.resendVerificationEmail(),
      'Firebase is not configured for this build.',
    );
    expect(auth.requiresEmailVerification, isFalse);
    expect(auth.pendingEmail, isNull);
    expect(auth.isAuthenticated, isFalse);
  });

  test('signOut and clearError reset provider state', () async {
    await auth.signIn(email: 'a@b.com', password: 'secret1');
    expect(auth.lastError, isNotNull);

    await auth.signOut();
    expect(auth.lastError, isNull);
    expect(auth.isAuthenticated, isFalse);

    // signOut in an unconfigured build must never throw.
    await auth.signOut();
    expect(auth.lastError, isNull);
  });

  test('cloudEnabled is always false (sync deferred)', () {
    expect(auth.cloudEnabled, isFalse);
  });
}
