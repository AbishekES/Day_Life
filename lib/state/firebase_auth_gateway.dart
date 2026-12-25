import 'dart:convert';

import 'package:crypto/crypto.dart' as crypto;
import 'package:firebase_auth/firebase_auth.dart';

import 'auth_models.dart';

/// Production [AuthGateway] backed by [FirebaseAuth.instance].
///
/// On web, `Persistence.LOCAL` keeps the user signed in across reloads without
/// requiring a network call to restore the session.
class FirebaseAuthGateway implements AuthGateway {
  FirebaseAuthGateway();

  FirebaseAuth? _auth;
  FirebaseAuth get _firebaseAuth => _auth ??= FirebaseAuth.instance;

  @override
  AuthUser? get currentUser {
    final user = _firebaseAuth.currentUser;
    return user == null ? null : _toAuthUser(user);
  }

  @override
  Stream<AuthUser?> get authStateChanges =>
      _firebaseAuth.authStateChanges().map((user) => user == null ? null : _toAuthUser(user));

  @override
  Future<AuthUser?> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user;
    if (user == null) return null;
    if (displayName != null && displayName.isNotEmpty) {
      await user.updateDisplayName(displayName);
    }
    await user.sendEmailVerification();
    return _toAuthUser(user);
  }

  @override
  Future<AuthUser?> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user;
    return user == null ? null : _toAuthUser(user);
  }

  @override
  Future<void> sendEmailVerification() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'not-signed-in',
        message: 'No user is signed in.',
      );
    }
    await user.sendEmailVerification();
  }

  @override
  Future<AuthUser?> reloadUser() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) return null;
    await user.reload();
    return _toAuthUser(_firebaseAuth.currentUser!);
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    await _firebaseAuth.sendPasswordResetEmail(email: email);
  }

  @override
  Future<bool> isProviderEnabled(String provider) async {
    // Firebase Admin SDK is not available client-side, so we assume the
    // provider is enabled and let the actual sign-in attempt surface errors.
    // Firebase Console → Authentication → Sign-in method is the source of truth.
    return true;
  }

  @override
  Future<AuthUser?> signInWithGoogleCredential({
    required String idToken,
    String? accessToken,
  }) async {
    final credential = GoogleAuthProvider.credential(
      idToken: idToken,
      accessToken: accessToken,
    );
    final userCredential = await _firebaseAuth.signInWithCredential(credential);
    final user = userCredential.user;
    return user == null ? null : _toAuthUser(user);
  }

  @override
  Future<AuthUser?> signInWithAppleCredential({
    required String idToken,
    String? rawNonce,
  }) async {
    final credential = AppleAuthProvider.credentialWithIDToken(
      idToken,
      rawNonce ?? '',
      AppleFullPersonName(),
    );
    final userCredential = await _firebaseAuth.signInWithCredential(credential);
    final user = userCredential.user;
    return user == null ? null : _toAuthUser(user);
  }

  @override
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }

  /// Maps a Firebase [User] to a provider-neutral [AuthUser].
  AuthUser _toAuthUser(User user) {
    return AuthUser(
      uid: user.uid,
      email: user.email,
      displayName: user.displayName,
      emailVerified: user.emailVerified,
      providerIds: user.providerData.map((p) => p.providerId).toList(),
    );
  }

  /// Maps a Firebase [FirebaseAuthException] code (or a test-style
  /// `Exception('[code] message')`) to a human-readable message.
  static String humanizeError(dynamic error) {
    String? code;
    String? message;

    if (error is FirebaseAuthException) {
      code = error.code;
      message = error.message;
    } else if (error is Exception) {
      final text = error.toString();
      // Test-style: "[code] message"
      final bracket = RegExp(r'\[([^\]]+)\]\s*(.*)');
      final match = bracket.firstMatch(text);
      if (match != null) {
        code = match.group(1);
        message = match.group(2);
      } else {
        message = text;
      }
    }

    if (code != null) {
      switch (code) {
        case 'weak-password':
          return 'Password is too weak. Choose a stronger password.';
        case 'email-already-in-use':
          return 'That email is already registered. Try signing in.';
        case 'user-not-found':
        case 'wrong-password':
          return 'Incorrect email or password.';
        case 'invalid-email':
          return 'Please enter a valid email address.';
        case 'user-disabled':
          return 'This account has been disabled. Contact support.';
        case 'operation-not-allowed':
          return 'Email/password sign-in is not enabled for this project.';
        case 'too-many-requests':
          return 'Too many attempts. Wait a moment, then try again.';
        case 'network-request-failed':
          return 'Network error. Check your connection and try again.';
        case 'credential-already-in-use':
          return 'This credential is already associated with another account.';
        case 'account-exists-with-different-credential':
          return 'An account already exists with a different sign-in method.';
        case 'invalid-credential':
          return 'Invalid credentials. Please try again.';
        case 'popup-blocked':
          return 'Pop-up sign-in was blocked. Allow pop-ups for this site and try again.';
        case 'popup-closed-by-user':
          return 'Sign-in pop-up was closed. Please try again.';
        case 'cancelled-popup-request':
          return 'Sign-in was cancelled. Please try again.';
        case 'requires-recent-login':
          return 'Please sign in again to complete this action.';
        default:
          return message ?? 'Sign-in failed. Please try again.';
      }
    }
    return message ?? 'Sign-in failed. Please try again.';
  }

  /// SHA-256 hex digest of [rawNonce], used for Apple Sign-In.
  static String sha256Nonce(String input) {
    final bytes = utf8.encode(input);
    return crypto.sha256.convert(bytes).toString();
  }
}
