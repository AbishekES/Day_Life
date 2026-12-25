import 'dart:async';

import 'package:daylife/state/auth_provider.dart';
import 'package:daylife/state/social_auth_gateway.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_auth_gateway.dart';
import 'support/fake_social_auth_gateway.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeAuthGateway gateway;
  late FakeSocialAuthGateway social;
  late AuthProvider auth;

  Future<void> flush() => Future<void>.delayed(Duration.zero);

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      AuthProvider.onboardingPrefsKey: true,
    });
    gateway = FakeAuthGateway();
    social = FakeSocialAuthGateway();
    auth = AuthProvider(gateway: gateway, socialGateway: social);
    await auth.init();
  });

  tearDown(() async {
    auth.dispose();
    await gateway.dispose();
  });

  group('native Google sign-in', () {
    test('exchanges the Google ID token + access token and signs in',
        () async {
      final error = await auth.signInWithGoogle();

      expect(error, isNull);
      expect(social.googleCalls, 1);
      expect(gateway.providerEnabledCalls, ['google.com']);
      expect(gateway.idTokenCalls, hasLength(1));
      final call = gateway.idTokenCalls.single;
      expect(call.provider, 'google.com');
      expect(call.idToken, 'google-id-token');
      expect(call.accessToken, 'google-access-token');

      expect(auth.isAuthenticated, isTrue);
      expect(auth.email, 'google@example.com');
      expect(auth.displayName, 'Google User');
      expect(auth.requiresEmailVerification, isFalse);
      expect(auth.pendingEmail, isNull);
      expect(auth.lastError, isNull);
      expect(auth.isBusy, isFalse);
      expect(auth.oauthSignInPending, isFalse);
    });

    test('passes the credential nonce through to Firebase', () async {
      social.googleCredential = const SocialCredential(
        idToken: 'google-id-token',
        accessToken: 'google-access-token',
        nonce: 'raw-nonce',
      );

      expect(await auth.signInWithGoogle(), isNull);
      expect(gateway.idTokenCalls.single.idToken, 'google-id-token');
    });

    test('reports busy while the native picker and exchange are in flight',
        () async {
      social.googleGate = Completer<void>();
      gateway.idTokenGate = Completer<void>();

      final future = auth.signInWithGoogle();
      await flush();
      expect(auth.isBusy, isTrue);
      expect(auth.isAuthenticated, isFalse);

      social.googleGate!.complete();
      await flush();
      expect(gateway.idTokenCalls, hasLength(1));
      expect(auth.isBusy, isTrue);

      gateway.idTokenGate!.complete();
      expect(await future, isNull);
      expect(auth.isAuthenticated, isTrue);
      expect(auth.isBusy, isFalse);
    });

    test('cancellation stays signed out without an error', () async {
      social.googleCredential = null;

      final error = await auth.signInWithGoogle();

      expect(error, isNull);
      expect(social.googleCalls, 1);
      expect(gateway.idTokenCalls, isEmpty);
      expect(auth.isAuthenticated, isFalse);
      expect(auth.lastError, isNull);
      expect(auth.isBusy, isFalse);
    });

    test('does not open the picker when the provider is disabled', () async {
      gateway.enabledProviders = {'apple.com'};

      final error = await auth.signInWithGoogle();

      expect(error, 'Google sign-in is not enabled for this project.');
      expect(auth.lastError, error);
      expect(social.googleCalls, 0);
      expect(gateway.idTokenCalls, isEmpty);
      expect(auth.isAuthenticated, isFalse);
      expect(auth.isBusy, isFalse);
    });

    test('surfaces native configuration errors', () async {
      social.googleError = const SocialAuthException(
        'Google Sign-In is not configured for this build.',
      );

      final error = await auth.signInWithGoogle();

      expect(error, 'Google Sign-In is not configured for this build.');
      expect(auth.lastError, error);
      expect(auth.isAuthenticated, isFalse);
      expect(auth.isBusy, isFalse);
    });

    test('maps network errors from the token exchange', () async {
      gateway.idTokenError = Exception(
          '[network-request-failed] Failed host lookup');

      final error = await auth.signInWithGoogle();

      expect(error, 'Network error. Check your connection and try again.');
      expect(auth.isAuthenticated, isFalse);
      expect(auth.isBusy, isFalse);
    });

    test('maps rate limiting from the exchange', () async {
      gateway.idTokenError = Exception(
          '[too-many-requests] Too many attempts. Wait a moment, then try again.');

      expect(
        await auth.signInWithGoogle(),
        'Too many attempts. Wait a moment, then try again.',
      );
      expect(auth.isAuthenticated, isFalse);
    });

    test('does not sign in when Firebase returns no user', () async {
      gateway.idTokenError = StateError('no user returned');

      final error = await auth.signInWithGoogle();

      expect(error, contains('did not complete'));
      expect(auth.isAuthenticated, isFalse);
      expect(auth.isBusy, isFalse);
    });

    test('unexpected errors are mapped to a friendly message', () async {
      social.googleError = StateError('platform exploded');

      final error = await auth.signInWithGoogle();

      expect(error, 'Google sign-in failed. Please try again.');
      expect(auth.isAuthenticated, isFalse);
      expect(auth.isBusy, isFalse);
    });

    test('clears an existing pending email verification', () async {
      await auth.signUp(email: 'pending@example.com', password: 'secret1');
      expect(auth.requiresEmailVerification, isTrue);

      expect(await auth.signInWithGoogle(), isNull);

      expect(auth.isAuthenticated, isTrue);
      expect(auth.requiresEmailVerification, isFalse);
      expect(auth.pendingEmail, isNull);
      expect(auth.resendCooldownRemaining, 0);
    });
  });

  group('native Apple sign-in', () {
    test('exchanges the Apple identity token and signs in', () async {
      final error = await auth.signInWithApple();

      expect(error, isNull);
      expect(social.appleCalls, 1);
      expect(gateway.providerEnabledCalls, ['apple.com']);
      final call = gateway.idTokenCalls.single;
      expect(call.provider, 'apple.com');
      expect(call.idToken, 'apple-id-token');
      expect(call.accessToken, isNull);

      expect(auth.isAuthenticated, isTrue);
      expect(auth.email, 'apple@example.com');
      expect(auth.displayName, 'Apple User');
      expect(auth.lastError, isNull);
      expect(auth.isBusy, isFalse);
    });

    test('cancellation stays signed out without an error', () async {
      social.appleCredential = null;

      final error = await auth.signInWithApple();

      expect(error, isNull);
      expect(social.appleCalls, 1);
      expect(gateway.idTokenCalls, isEmpty);
      expect(auth.isAuthenticated, isFalse);
      expect(auth.lastError, isNull);
    });

    test('does not open the Apple sheet when the provider is disabled',
        () async {
      gateway.enabledProviders = {'google.com'};

      final error = await auth.signInWithApple();

      expect(error, 'Apple sign-in is not enabled for this project.');
      expect(auth.lastError, error);
      expect(social.appleCalls, 0);
      expect(gateway.idTokenCalls, isEmpty);
      expect(auth.isAuthenticated, isFalse);
      expect(auth.isBusy, isFalse);
    });

    test('surfaces native Apple configuration errors', () async {
      social.appleError = const SocialAuthException(
        'Apple Sign-In failed. Please try again.',
      );

      expect(
        await auth.signInWithApple(),
        'Apple Sign-In failed. Please try again.',
      );
      expect(auth.isAuthenticated, isFalse);
      expect(auth.isBusy, isFalse);
    });
  });

  group('session gating for social users', () {
    test('accepts a social user (email verified by provider)', () async {
      gateway.emit(testUser(
        email: 'google@example.com',
        emailVerified: true,
        providerIds: ['google.com'],
      ));
      await flush();

      expect(auth.isAuthenticated, isTrue);
      expect(auth.requiresEmailVerification, isFalse);
      expect(auth.pendingEmail, isNull);
    });

    test('still rejects an unverified email/password session', () async {
      gateway.emit(testUser(email: 'email@example.com', emailVerified: false));
      await flush();

      expect(auth.isAuthenticated, isFalse);
      expect(auth.requiresEmailVerification, isTrue);
      expect(auth.pendingEmail, 'email@example.com');
    });

    test('signOut clears session state', () async {
      await auth.signInWithGoogle();
      expect(auth.isAuthenticated, isTrue);

      await auth.signOut();

      expect(auth.isAuthenticated, isFalse);
      expect(gateway.signOutCalls, 1);
    });
  });

  group('unconfigured build', () {
    late AuthProvider unconfigured;

    setUp(() {
      unconfigured = AuthProvider();
    });

    tearDown(() => unconfigured.dispose());

    test('social sign-in reports the unconfigured-build error', () async {
      expect(
        await unconfigured.signInWithGoogle(),
        'Firebase is not configured for this build.',
      );
      expect(
        await unconfigured.signInWithApple(),
        'Firebase is not configured for this build.',
      );
      expect(unconfigured.isAuthenticated, isFalse);
      expect(unconfigured.isBusy, isFalse);
      expect(unconfigured.oauthSignInPending, isFalse);
    });
  });
}
