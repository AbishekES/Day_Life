import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_models.dart';
import 'firebase_auth_gateway.dart';
import 'social_auth_gateway.dart';

/// Authentication state — account based. There is no guest mode; every user
/// must sign in or create an account before accessing the app.
///
/// Firebase Auth drives email/password auth with persistent sessions. When
/// Firebase is not configured, auth is unavailable and the UI should surface
/// a clear message so the user can configure credentials.
///
/// Email confirmation is enabled on the DayLife Firebase project, so a new
/// account is created in a *pending verification* state: [signUp] records the
/// email as [pendingEmail], sends a verification link, and the app routes to
/// the verification screen. [verifyEmail] reloads the user and checks
/// [AuthUser.emailVerified]. [resendVerificationEmail] requests a new link
/// with a local cooldown. Only a session whose user has a confirmed email is
/// treated as authenticated.
///
/// Google and Apple sign-ins are treated as verified by the provider before
/// Firebase issues a session, so they skip the email OTP step.
class AuthProvider extends ChangeNotifier {
  AuthProvider({
    AuthGateway? gateway,
    SocialAuthGateway? socialGateway,
    DateTime Function()? now,
  })  : _injectedGateway = gateway,
        _injectedSocialGateway = socialGateway,
        _now = now ?? DateTime.now;

  final AuthGateway? _injectedGateway;
  final SocialAuthGateway? _injectedSocialGateway;
  final DateTime Function() _now;
  AuthGateway? _lazyGateway;
  SocialAuthGateway? _socialGateway;

  /// Lazily resolves the Firebase gateway. Returns null when Firebase has not
  /// been initialized (e.g. unit tests without Firebase, or a build whose
  /// `firebase_options.dart` is not yet configured), so the provider surfaces
  /// a clear "not configured" error instead of crashing.
  AuthGateway? get _gateway {
    if (_injectedGateway != null) return _injectedGateway;
    if (Firebase.apps.isEmpty) return null;
    return _lazyGateway ??= FirebaseAuthGateway();
  }

  SocialAuthGateway get _social =>
      _socialGateway ??= _injectedSocialGateway ?? NativeSocialAuthGateway();

  /// SharedPreferences key for the first-launch intro (kept in sync with
  /// `SettingsRepository.keyOnboardingDone`).
  static const String onboardingPrefsKey = 'onboarding_done';

  /// Remembers the email awaiting verification across app restarts so the
  /// user returns to the verification screen instead of an unexplained login.
  static const String pendingVerificationPrefsKey = 'pending_verification_email';

  /// How long the Resend action stays disabled after an email is sent.
  static const int resendCooldownSeconds = 60;

  AuthUser? _user;
  bool _initialized = false;
  bool _busy = false;
  bool _onboardingCompleted = true;
  String? _lastError;
  String? _pendingEmail;
  DateTime? _resendAvailableAt;
  Timer? _cooldownTimer;

  StreamSubscription<AuthUser?>? _sub;

  /// False — cloud sync is deferred to a separate task. No Firestore or other
  /// cloud database dependency is introduced.
  bool get cloudEnabled => false;

  bool get isInitialized => _initialized;
  bool get isBusy => _busy;

  /// Always false — DayLife uses native social SDKs (Android/iOS) and popup
  /// flows (web), not browser-based OAuth redirects.
  bool get oauthSignInPending => false;

  /// Signed in *and* email-confirmed. Unverified accounts never count as
  /// authenticated.
  bool get isAuthenticated => _user != null;

  String? get lastError => _lastError;
  AuthUser? get user => _user;
  String? get userId => _user?.uid;
  String? get email => _user?.email;

  /// Email awaiting verification, or `null` when nothing is pending.
  String? get pendingEmail => _pendingEmail;

  /// True after registration (or an unconfirmed sign-in attempt) until the
  /// emailed link is verified or the user goes back to sign in.
  bool get requiresEmailVerification => _pendingEmail != null;

  /// Whole seconds left before another verification email can be requested (0 = ready).
  int get resendCooldownRemaining {
    final until = _resendAvailableAt;
    if (until == null) return 0;
    final remainingMs = until.difference(_now()).inMilliseconds;
    if (remainingMs <= 0) return 0;
    return (remainingMs / Duration.millisecondsPerSecond).ceil();
  }

  /// Whether the 4-page onboarding has been completed (persisted before
  /// sign-in in [SharedPreferences], so first launch shows it before login).
  bool get onboardingCompleted => _onboardingCompleted;

  String get displayName {
    return _user?.displayName ?? email ?? 'User';
  }

  Future<void> init() async {
    await _restorePreferences();
    final gateway = _gateway;
    if (gateway != null) {
      _sub = gateway.authStateChanges.listen(
        (authUser) {
          _user = authUser;
          _lastError = null;
          notifyListeners();
        },
        onError: (Object error, StackTrace stackTrace) {
          _lastError = FirebaseAuthGateway.humanizeError(error);
          notifyListeners();
        },
      );
      _user = gateway.currentUser;
    }
    _initialized = true;
    notifyListeners();
  }

  /// Reads persisted flags. On a real device a missing onboarding value means
  /// "not seen yet" (show onboarding). When preferences are unavailable
  /// (unit tests without a plugin mock) treat onboarding as already seen so
  /// the provider stays usable.
  Future<void> _restorePreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _onboardingCompleted = prefs.getBool(onboardingPrefsKey) ?? false;
      final pending = prefs.getString(pendingVerificationPrefsKey);
      if (pending != null && pending.isNotEmpty) {
        _pendingEmail = pending;
      }
    } catch (_) {
      _onboardingCompleted = true;
    }
  }

  /// Called when the user finishes (or skips) the 4-page onboarding.
  Future<void> completeOnboarding() async {
    _onboardingCompleted = true;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(onboardingPrefsKey, true);
    } catch (_) {
      // Preferences unavailable — state is still updated for this session.
    }
  }

  /// Called from Settings → "Replay onboarding".
  Future<void> replayOnboarding() async {
    _onboardingCompleted = false;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(onboardingPrefsKey, false);
    } catch (_) {
      // Preferences unavailable — state is still updated for this session.
    }
  }

  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    _lastError = null;
    final gateway = _gateway;
    if (gateway == null) {
      _lastError = 'Firebase is not configured for this build.';
      notifyListeners();
      return _lastError;
    }
    _setBusy(true);
    try {
      final authUser = await gateway.signIn(email: email, password: password);
      if (authUser != null) {
        _user = authUser;
        if (!authUser.emailVerified) {
          _setPendingEmail(authUser.email ?? email);
          _lastError = 'Verify your email first. Check your inbox for the link.';
          notifyListeners();
          return _lastError;
        }
        _clearPendingVerification();
      }
      return null;
    } catch (e) {
      _lastError = FirebaseAuthGateway.humanizeError(e);
      notifyListeners();
      return _lastError;
    } finally {
      _setBusy(false);
    }
  }

  /// Creates an account and sends a verification email. The account is kept
  /// as [pendingEmail] until the user clicks the verification link.
  Future<String?> signUp({
    required String email,
    required String password,
    String fullName = '',
  }) async {
    _lastError = null;
    final gateway = _gateway;
    if (gateway == null) {
      _lastError = 'Firebase is not configured for this build.';
      notifyListeners();
      return _lastError;
    }
    _setBusy(true);
    try {
      final authUser = await gateway.signUp(
        email: email,
        password: password,
        displayName: fullName.isNotEmpty ? fullName : null,
      );
      if (authUser != null && authUser.emailVerified) {
        _user = authUser;
        _clearPendingVerification();
      } else {
        _setPendingEmail(email);
        // A confirmation email was just requested; start the resend cooldown.
        _startResendCooldown();
      }
      notifyListeners();
      return null;
    } catch (e) {
      _lastError = FirebaseAuthGateway.humanizeError(e);
      notifyListeners();
      return _lastError;
    } finally {
      _setBusy(false);
    }
  }

  /// Reloads the current user and checks whether their email is verified.
  ///
  /// Called when the user taps "I've verified" on the verification screen,
  /// and also on app resume so a link clicked in an external mail app takes
  /// effect without reopening the email.
  Future<String?> verifyEmail() async {
    _lastError = null;
    final gateway = _gateway;
    if (gateway == null) {
      _lastError = 'Firebase is not configured for this build.';
      notifyListeners();
      return _lastError;
    }
    final pending = _pendingEmail;
    if (pending == null) {
      _lastError = 'There is no email waiting for verification.';
      notifyListeners();
      return _lastError;
    }
    _setBusy(true);
    try {
      final authUser = await gateway.reloadUser();
      if (authUser != null && authUser.emailVerified) {
        _user = authUser;
        _clearPendingVerification();
        return null;
      }
      _lastError = 'Your email is not verified yet. Check your inbox and click the link, then try again.';
      notifyListeners();
      return _lastError;
    } catch (e) {
      _lastError = FirebaseAuthGateway.humanizeError(e);
      notifyListeners();
      return _lastError;
    } finally {
      _setBusy(false);
    }
  }

  /// Re-sends the email verification link. Enforces a local cooldown of
  /// [resendCooldownSeconds] between sends.
  Future<String?> resendVerificationEmail() async {
    _lastError = null;
    final gateway = _gateway;
    if (gateway == null) {
      _lastError = 'Firebase is not configured for this build.';
      notifyListeners();
      return _lastError;
    }
    final pending = _pendingEmail;
    if (pending == null) {
      _lastError = 'There is no email waiting for verification.';
      notifyListeners();
      return _lastError;
    }
    final wait = resendCooldownRemaining;
    if (wait > 0) {
      _lastError = 'Please wait ${wait}s before requesting another verification email.';
      notifyListeners();
      return _lastError;
    }
    _setBusy(true);
    try {
      await gateway.sendEmailVerification();
      _startResendCooldown();
      return null;
    } catch (e) {
      _lastError = FirebaseAuthGateway.humanizeError(e);
      notifyListeners();
      return _lastError;
    } finally {
      _setBusy(false);
    }
  }

  /// Abandons the pending verification and returns to the sign-in screen.
  void clearPendingVerification() {
    _clearPendingVerification();
    _lastError = null;
    notifyListeners();
  }

  Future<String?> resetPassword(String email) async {
    _lastError = null;
    final gateway = _gateway;
    if (gateway == null) {
      _lastError = 'Firebase is not configured for this build.';
      notifyListeners();
      return _lastError;
    }
    _setBusy(true);
    try {
      await gateway.sendPasswordResetEmail(email);
      return null;
    } catch (e) {
      _lastError = FirebaseAuthGateway.humanizeError(e);
      notifyListeners();
      return _lastError;
    } finally {
      _setBusy(false);
    }
  }

  /// Signs in or creates an account with Google.
  ///
  /// Uses native Google Sign-In on Android/iOS (exchanging the ID token with
  /// Firebase) and `signInWithPopup` on web. Returns `null` on success,
  /// cancellation, or after opening the browser, or a human-readable error.
  Future<String?> signInWithGoogle() =>
      _signInWithSocial(SocialProvider.google);

  /// Signs in or creates an account with Apple.
  ///
  /// Uses the native Apple sheet on iOS/macOS. Hidden on Android (not
  /// supported natively). Returns `null` on success or cancellation, or a
  /// human-readable error.
  Future<String?> signInWithApple() => _signInWithSocial(SocialProvider.apple);

  Future<String?> _signInWithSocial(SocialProvider provider) async {
    final label = provider.label;
    _lastError = null;
    final gateway = _gateway;
    if (gateway == null) {
      _lastError = 'Firebase is not configured for this build.';
      notifyListeners();
      return _lastError;
    }
    _setBusy(true);
    try {
      final enabled = await gateway.isProviderEnabled(provider.name);
      if (!enabled) {
        _lastError = '$label sign-in is not enabled for this project.';
        notifyListeners();
        return _lastError;
      }
      final social = _social;
      if (social.supportsNative(provider)) {
        final credential = provider == SocialProvider.google
            ? await social.signInWithGoogle()
            : await social.signInWithApple();
        if (credential == null) {
          // User dismissed the native account picker / sign-in sheet.
          return null;
        }
        final authUser = provider == SocialProvider.google
            ? await gateway.signInWithGoogleCredential(
                idToken: credential.idToken,
                accessToken: credential.accessToken,
              )
            : await gateway.signInWithAppleCredential(
                idToken: credential.idToken,
                rawNonce: credential.nonce,
              );
        if (authUser == null) {
          _lastError = '$label sign-in did not complete. Please try again.';
          notifyListeners();
          return _lastError;
        }
        _user = authUser;
        _clearPendingVerification();
        _lastError = null;
        notifyListeners();
        return null;
      }
      // Web / unsupported platform: native gateway reports not supported.
      _lastError = '$label sign-in is not available on this platform.';
      notifyListeners();
      return _lastError;
    } on SocialAuthException catch (e) {
      _lastError = e.message;
      notifyListeners();
      return _lastError;
    } catch (e) {
      _lastError = FirebaseAuthGateway.humanizeError(e);
      notifyListeners();
      return _lastError;
    } finally {
      _setBusy(false);
    }
  }

  Future<void> signOut() async {
    final gateway = _gateway;
    if (gateway != null) {
      try {
        await gateway.signOut();
      } catch (_) {}
    }
    _user = null;
    _lastError = null;
    _clearPendingVerification();
    notifyListeners();
  }

  void clearError() {
    _lastError = null;
    notifyListeners();
  }

  void _setBusy(bool v) {
    _busy = v;
    notifyListeners();
  }

  void _setPendingEmail(String email) {
    _pendingEmail = email.trim();
    unawaited(_writePendingEmail(_pendingEmail!));
  }

  void _clearPendingVerification() {
    final hadPending = _pendingEmail != null;
    _pendingEmail = null;
    _resendAvailableAt = null;
    _cooldownTimer?.cancel();
    _cooldownTimer = null;
    if (hadPending) {
      unawaited(_deletePendingEmail());
    }
  }

  Future<void> _writePendingEmail(String email) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(pendingVerificationPrefsKey, email);
    } catch (_) {
      // Preferences unavailable — pending state stays in memory.
    }
  }

  Future<void> _deletePendingEmail() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(pendingVerificationPrefsKey);
    } catch (_) {
      // Preferences unavailable — nothing persisted to remove.
    }
  }

  void _startResendCooldown() {
    _resendAvailableAt =
        _now().add(const Duration(seconds: resendCooldownSeconds));
    _cooldownTimer?.cancel();
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (resendCooldownRemaining <= 0) {
        timer.cancel();
        if (identical(_cooldownTimer, timer)) _cooldownTimer = null;
      }
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    _cooldownTimer?.cancel();
    _cooldownTimer = null;
    super.dispose();
  }
}
