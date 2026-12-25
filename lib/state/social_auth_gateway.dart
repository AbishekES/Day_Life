import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../config/oauth_config.dart';

/// Social identity providers supported by DayLife.
enum SocialProvider {
  google,
  apple;

  /// Human-readable provider name used in status/error messages.
  String get label => switch (this) {
        SocialProvider.google => 'Google',
        SocialProvider.apple => 'Apple',
      };
}

/// Credential returned by a native SDK, ready to be exchanged with Supabase
/// via `signInWithIdToken`.
class SocialCredential {
  const SocialCredential({
    required this.idToken,
    this.accessToken,
    this.nonce,
  });

  final String idToken;
  final String? accessToken;
  final String? nonce;
}

/// User-facing failure raised by the native social SDKs.
class SocialAuthException implements Exception {
  const SocialAuthException(this.message);

  final String message;

  @override
  String toString() => 'SocialAuthException: $message';
}

/// Seam over the native Google / Apple sign-in SDKs so [AuthProvider] can be
/// tested without platform plugins.
abstract class SocialAuthGateway {
  /// Whether the native SDK is available on this platform and should be used
  /// instead of the browser OAuth fallback.
  bool supportsNative(SocialProvider provider);

  /// Opens the native Google account picker. Returns `null` when the user
  /// cancels.
  Future<SocialCredential?> signInWithGoogle();

  /// Opens the native Apple sign-in sheet. Returns `null` when the user
  /// cancels.
  Future<SocialCredential?> signInWithApple();
}

/// Production implementation backed by `google_sign_in` and
/// `sign_in_with_apple`.
class NativeSocialAuthGateway implements SocialAuthGateway {
  GoogleSignIn? _googleSignIn;

  static bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static bool get _isApplePlatform =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);

  @override
  bool supportsNative(SocialProvider provider) {
    switch (provider) {
      case SocialProvider.google:
        return _isAndroid || _isApplePlatform;
      case SocialProvider.apple:
        // On Android the provider falls back to Supabase's browser OAuth flow.
        return _isApplePlatform;
    }
  }

  GoogleSignIn get _google {
    return _googleSignIn ??= GoogleSignIn(
      scopes: const ['email', 'profile'],
      serverClientId: OAuthConfig.googleServerClientId.isEmpty
          ? null
          : OAuthConfig.googleServerClientId,
      clientId: OAuthConfig.googleIosClientId.isEmpty
          ? null
          : OAuthConfig.googleIosClientId,
    );
  }

  @override
  Future<SocialCredential?> signInWithGoogle() async {
    if (_isAndroid && OAuthConfig.googleServerClientId.isEmpty) {
      throw const SocialAuthException(
        'Google Sign-In is not configured for this build.',
      );
    }
    if (_isApplePlatform && OAuthConfig.googleIosClientId.isEmpty) {
      throw const SocialAuthException(
        'Google Sign-In is not configured for this build.',
      );
    }
    try {
      final account = await _google.signIn();
      if (account == null) return null;
      final auth = await account.authentication;
      final idToken = auth.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw const SocialAuthException(
          'Google did not return an ID token. Check the Google Sign-In setup.',
        );
      }
      return SocialCredential(idToken: idToken, accessToken: auth.accessToken);
    } on SocialAuthException {
      rethrow;
    } on PlatformException catch (e) {
      if (e.code == GoogleSignIn.kSignInCanceledError) return null;
      if (e.code == GoogleSignIn.kNetworkError) {
        throw const SocialAuthException(
          'Network error. Check your connection and try again.',
        );
      }
      throw const SocialAuthException(
        'Google Sign-In failed. Check that the Google OAuth client is configured for this app.',
      );
    }
  }

  @override
  Future<SocialCredential?> signInWithApple() async {
    if (!_isApplePlatform) {
      throw const SocialAuthException(
        'Sign in with Apple is not available on this device.',
      );
    }
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: const [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );
      final identityToken = credential.identityToken;
      if (identityToken == null || identityToken.isEmpty) {
        throw const SocialAuthException(
          'Apple did not return an identity token. Please try again.',
        );
      }
      return SocialCredential(idToken: identityToken);
    } on SocialAuthException {
      rethrow;
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) return null;
      throw const SocialAuthException(
        'Sign in with Apple was not completed. Please try again.',
      );
    } on SignInWithAppleNotSupportedException {
      throw const SocialAuthException(
        'Sign in with Apple is not available on this device.',
      );
    } on SignInWithAppleException {
      throw const SocialAuthException(
        'Apple Sign-In failed. Please try again.',
      );
    }
  }
}
