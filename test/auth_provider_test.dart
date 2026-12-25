import 'package:daylife/config/supabase_config.dart';
import 'package:daylife/state/auth_provider.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests the offline-build (unconfigured) behavior of [AuthProvider].
///
/// In the test runner `SupabaseConfig.isConfigured` is `false` (no
/// `--dart-define` credentials), so every cloud operation must surface a
/// clear error instead of throwing, and the provider must stay usable.
void main() {
  test('tests run in an unconfigured build', () {
    expect(SupabaseConfig.isConfigured, isFalse);
  });

  late AuthProvider auth;

  setUp(() {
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
    expect(error, 'Supabase is not configured for this build.');
    expect(auth.lastError, error);
    expect(auth.isAuthenticated, isFalse);
    expect(auth.isBusy, isFalse); // never busy: cloud path is skipped
  });

  test('signUp and resetPassword report the same error', () async {
    expect(
        await auth.signUp(email: 'a@b.com', password: 'secret1'),
        'Supabase is not configured for this build.');
    expect(await auth.resetPassword('a@b.com'),
        'Supabase is not configured for this build.');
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

  test('cloudEnabled mirrors SupabaseConfig.isConfigured', () {
    expect(auth.cloudEnabled, SupabaseConfig.isConfigured);
  });
}
