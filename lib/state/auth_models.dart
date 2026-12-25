import 'dart:async';

/// Provider-neutral authenticated user.
///
/// DayLife does not assume Supabase user IDs equal Firebase UIDs. Every
/// identity is keyed by [uid], which is the Firebase Auth `User.uid`.
class AuthUser {
  const AuthUser({
    required this.uid,
    this.email,
    this.displayName,
    this.emailVerified = false,
    this.providerIds = const [],
  });

  /// Firebase Auth UID — unique across providers and stable for the account.
  final String uid;

  final String? email;
  final String? displayName;

  /// True when the email address has been verified (Firebase `emailVerified`).
  /// Google/Apple sign-ins are treated as verified.
  final bool emailVerified;

  /// Provider IDs from `providerData` (e.g. `google.com`, `apple.com`).
  final List<String> providerIds;

  bool get isAnonymous => providerIds.isEmpty && email == null;

  @override
  String toString() => 'AuthUser(uid: $uid, email: $email, verified: $emailVerified)';
}

/// Thin seam over Firebase Auth so [AuthProvider] can be exercised in tests
/// without a live Firebase project.
abstract class AuthGateway {
  /// The currently signed-in user, or `null` when nobody is signed in.
  AuthUser? get currentUser;

  /// Emits the current user whenever auth state changes.
  Stream<AuthUser?> get authStateChanges;

  /// Creates an email/password account and sends a verification email.
  /// Returns the user (unverified) or throws [FirebaseAuthException]-shaped errors.
  Future<AuthUser?> signUp({
    required String email,
    required String password,
    String? displayName,
  });

  /// Signs in with email/password. Returns the user or throws.
  Future<AuthUser?> signIn({
    required String email,
    required String password,
  });

  /// Sends an email verification link to the current user's email address.
  Future<void> sendEmailVerification();

  /// Refreshes the current user's profile from Firebase Auth.
  /// Returns the reloaded user or `null` if none is signed in.
  Future<AuthUser?> reloadUser();

  /// Sends a password-reset email to [email].
  Future<void> sendPasswordResetEmail(String email);

  /// Whether [provider] (e.g. `google.com`, `apple.com`) is enabled.
  Future<bool> isProviderEnabled(String provider);

  /// Exchanges a Google ID token (+ optional access token) for a Firebase user.
  Future<AuthUser?> signInWithGoogleCredential({
    required String idToken,
    String? accessToken,
  });

  /// Exchanges an Apple identity token + raw nonce for a Firebase user.
  Future<AuthUser?> signInWithAppleCredential({
    required String idToken,
    String? rawNonce,
  });

  /// Signs out of Firebase Auth and clears persisted session.
  Future<void> signOut();
}
