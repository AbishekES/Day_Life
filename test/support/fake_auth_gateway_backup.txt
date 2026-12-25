import 'dart:async';

import 'package:daylife/state/auth_models.dart';

/// Builds an [AuthUser] without needing a live Firebase response.
AuthUser testUser({
  String id = 'test',
  String email = 'new@example.com',
  bool emailVerified = false,
  String? displayName,
  List<String> providerIds = const [],
}) =>
    AuthUser(
      uid: id,
      email: email,
      displayName: displayName,
      emailVerified: emailVerified,
      providerIds: providerIds,
    );

/// Builds a Firebase-flavored error for tests.
Exception authError(
  String code, {
  String message = 'auth error',
}) =>
    Exception('[$code] $message');

/// In-memory [AuthGateway] recording every call and returning configurable
/// results or errors.
class FakeAuthGateway implements AuthGateway {
  final StreamController<AuthUser?> _states =
      StreamController<AuthUser?>.broadcast();

  @override
  AuthUser? currentUser;

  @override
  Stream<AuthUser?> get authStateChanges => _states.stream;

  AuthUser? signUpResponse;
  Object? signUpError;

  AuthUser? signInResponse;
  Object? signInError;

  Object? verifyError;

  Object? resendError;

  final List<({String email})> sendEmailVerificationCalls = [];

  /// Social sign-in configuration. Keys match `SocialProvider.name`
  /// (`'google'`, `'apple'`).
  Set<String> enabledProviders = {
    'google',
    'apple',
  };
  Object? providerEnabledError;
  final List<String> providerEnabledCalls = [];

  Object? idTokenError;
  Completer<void>? idTokenGate;
  final List<({String provider, String idToken, String? accessToken})>
      idTokenCalls = [];

  bool oauthResult = true;
  Object? oauthError;
  Completer<void>? oauthGate;
  final List<({String provider, String? redirectTo})> oauthCalls = [];

  /// Optional gates: while set, the matching call waits on the completer so a
  /// test can inspect the in-flight/loading UI.
  Completer<void>? signUpGate;
  Completer<void>? signInGate;
  Completer<void>? verifyGate;
  Completer<void>? resendGate;

  final List<({String email, String password, String? displayName})>
      signUpCalls = [];
  final List<({String email, String password})> signInCalls = [];
  final List<({String email})> verifyCalls = [];
  final List<({String email})> resendCalls = [];
  int signOutCalls = 0;
  int resetPasswordCalls = 0;

  /// Pushes a fake auth-state event to listeners (e.g. a session or
  /// sign-out from another surface).
  void emit(AuthUser? state) => _states.add(state);

  /// Pushes an auth error to listeners.
  void emitError(Object error) => _states.addError(error);

  Future<void> dispose() => _states.close();

  @override
  Future<AuthUser?> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    signUpCalls.add((email: email, password: password, displayName: displayName));
    if (signUpGate != null) await signUpGate!.future;
    if (signUpError != null) throw signUpError!;
    return signUpResponse ?? testUser(email: email, emailVerified: false);
  }

  @override
  Future<AuthUser?> signIn({
    required String email,
    required String password,
  }) async {
    signInCalls.add((email: email, password: password));
    if (signInGate != null) await signInGate!.future;
    if (signInError != null) throw signInError!;
    return signInResponse ?? testUser(email: email, emailVerified: true);
  }

  @override
  Future<void> sendEmailVerification() async {
    // No-op by default; tests can set verifyError to simulate failure.
    if (verifyError != null) throw verifyError!;
  }

  @override
  Future<AuthUser?> reloadUser() async {
    if (verifyError != null) throw verifyError!;
    return currentUser;
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    resetPasswordCalls++;
  }

  @override
  Future<bool> isProviderEnabled(String provider) async {
    providerEnabledCalls.add(provider);
    if (providerEnabledError != null) throw providerEnabledError!;
    return enabledProviders.contains(provider);
  }

  @override
  Future<AuthUser?> signInWithGoogleCredential({
    required String idToken,
    String? accessToken,
  }) async {
    idTokenCalls.add(
      (provider: 'google.com', idToken: idToken, accessToken: accessToken),
    );
    if (idTokenGate != null) await idTokenGate!.future;
    if (idTokenError != null) throw idTokenError!;
    return testUser(
      email: 'google@example.com',
      displayName: 'Google User',
      providerIds: ['google.com'],
      emailVerified: true,
    );
  }

  @override
  Future<AuthUser?> signInWithAppleCredential({
    required String idToken,
    String? rawNonce,
  }) async {
    idTokenCalls.add(
      (provider: 'apple.com', idToken: idToken, accessToken: null),
    );
    if (idTokenGate != null) await idTokenGate!.future;
    if (idTokenError != null) throw idTokenError!;
    return testUser(
      email: 'apple@example.com',
      displayName: 'Apple User',
      providerIds: ['apple.com'],
      emailVerified: true,
    );
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
    currentUser = null;
  }
}
