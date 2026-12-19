import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_platform_interface/firebase_auth_platform_interface.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../firebase_options.dart';

class AuthSessionController extends ChangeNotifier {
  AuthSessionController();

  AuthSessionController.forTesting({
    bool authenticated = false,
    bool guest = false,
  }) : _testMode = true,
       _testAuthenticated = authenticated,
       _guestSession = guest,
       _initialized = true;

  static const guestModeEnabled = bool.fromEnvironment(
    'DAYLIFE_ENABLE_GUEST_MODE',
    defaultValue: true,
  );
  static const _guestSessionKey = 'daylife_guest_session';
  static const _appleServiceId = String.fromEnvironment(
    'DAYLIFE_APPLE_SERVICE_ID',
  );
  static const _appleRedirectUri = String.fromEnvironment(
    'DAYLIFE_APPLE_REDIRECT_URI',
  );

  FirebaseAuth? _auth;
  StreamSubscription<User?>? _authSubscription;
  ConfirmationResult? _webPhoneConfirmation;
  bool _testMode = false;
  bool _testAuthenticated = false;
  bool _guestSession = false;
  bool _initialized = false;
  String? _configurationError;
  String? _lastAuthError;

  bool get isInitialized => _initialized;
  bool get isFirebaseConfigured => _auth != null;
  bool get isGuestSession => _guestSession;
  bool get isAuthenticated =>
      _testMode ? _testAuthenticated : _auth?.currentUser != null;
  bool get hasAccess => isAuthenticated || _guestSession;
  String? get configurationError => _configurationError;
  String? get lastAuthError => _lastAuthError;
  User? get currentUser => _testMode ? null : _auth?.currentUser;
  bool get appleSignInAvailable =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.android;

  /// Returns the current owner ID for data partitioning.
  /// - '__guest__' for guest sessions
  /// - Firebase UID for authenticated users
  String get currentOwnerId {
    if (_guestSession) return '__guest__';
    if (_testMode) return _testAuthenticated ? '__test_user__' : '__guest__';
    return _auth?.currentUser?.uid ?? '__guest__';
  }

  Future<void> initialize() async {
    if (_initialized) return;

    final preferences = await SharedPreferences.getInstance();
    _guestSession =
        guestModeEnabled && preferences.getBool(_guestSessionKey) == true;

    try {
      if (Firebase.apps.isEmpty) {
        FirebaseOptions options;
        try {
          options = DefaultFirebaseOptions.currentPlatform;
        } on UnsupportedError {
          final webOptions = _firebaseWebOptionsFromEnvironment;
          if (!kIsWeb || webOptions == null) rethrow;
          options = webOptions;
        }
        await Firebase.initializeApp(options: options);
      }
      _auth ??= FirebaseAuth.instance;
      _authSubscription = _auth!.authStateChanges().listen(
        (_) => notifyListeners(),
        onError: (Object error, StackTrace stackTrace) {
          _lastAuthError = _describeError(error);
          notifyListeners();
        },
      );
    } on FirebaseException catch (error) {
      _configurationError =
          'Firebase Authentication is not configured for this platform '
          '(${error.code}).';
      debugPrint('Firebase initialization failed: ${error.message}');
    } on UnsupportedError catch (error) {
      _configurationError = error.message;
      debugPrint('Firebase initialization unavailable: ${error.message}');
    } on MissingPluginException catch (error) {
      _configurationError =
          'Firebase plugins are unavailable. Rebuild the app after setup.';
      debugPrint('Firebase plugin unavailable: ${error.message}');
    } on PlatformException catch (error) {
      _configurationError = error.message ?? 'Firebase could not initialize.';
      debugPrint('Firebase platform initialization failed: ${error.code}');
    }

    _initialized = true;
    notifyListeners();
  }

  Future<void> signInWithEmail(String email, String password) async {
    final auth = _requireAuth();
    await auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<EmailRegistrationResult> registerWithEmail(
    String email,
    String password, {
    String? displayName,
  }) async {
    final auth = _requireAuth();
    final credential = await auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw StateError('Firebase did not return the newly created user.');
    }
    if (displayName != null && displayName.trim().isNotEmpty) {
      await user.updateDisplayName(displayName.trim());
    }
    var verificationSent = false;
    String? verificationError;
    try {
      await user.sendEmailVerification();
      verificationSent = true;
    } on FirebaseAuthException catch (error) {
      verificationError = error.message ?? error.code;
    }
    return EmailRegistrationResult(
      credential: credential,
      verificationSent: verificationSent,
      verificationError: verificationError,
    );
  }

  Future<void> sendPasswordReset(String email) async {
    await _requireAuth().sendPasswordResetEmail(email: email.trim());
  }

  Future<void> sendEmailVerification() async {
    final user = _requireAuth().currentUser;
    if (user == null) {
      throw StateError('Sign in before requesting email verification.');
    }
    await user.sendEmailVerification();
  }

  Future<void> signInWithGoogle() async {
    final auth = _requireAuth();
    if (kIsWeb) {
      await auth.signInWithPopup(GoogleAuthProvider());
      return;
    }

    final account = await GoogleSignIn(scopes: const ['email']).signIn();
    if (account == null) return;
    final tokens = await account.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: tokens.accessToken,
      idToken: tokens.idToken,
    );
    await auth.signInWithCredential(credential);
  }

  Future<void> signInWithApple() async {
    final auth = _requireAuth();
    if (!appleSignInAvailable) {
      throw UnsupportedError('Apple Sign-In is unavailable on this device.');
    }
    if (kIsWeb) {
      final provider = AppleAuthProvider()
        ..addScope('email')
        ..addScope('name');
      await auth.signInWithPopup(provider);
      return;
    }

    WebAuthenticationOptions? webOptions;
    if (defaultTargetPlatform == TargetPlatform.android) {
      if (_appleServiceId.isEmpty || _appleRedirectUri.isEmpty) {
        throw StateError(
          'Apple Sign-In on Android needs DAYLIFE_APPLE_SERVICE_ID and '
          'DAYLIFE_APPLE_REDIRECT_URI build settings.',
        );
      }
      webOptions = WebAuthenticationOptions(
        clientId: _appleServiceId,
        redirectUri: Uri.parse(_appleRedirectUri),
      );
    }

    final rawNonce = _generateNonce();
    final appleCredential = await SignInWithApple.getAppleIDCredential(
      scopes: const [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
      nonce: sha256.convert(utf8.encode(rawNonce)).toString(),
      webAuthenticationOptions: webOptions,
    );
    final identityToken = appleCredential.identityToken;
    if (identityToken == null) {
      throw StateError('Apple did not return an identity token.');
    }
    final credential = OAuthProvider('apple.com')
        .credential(idToken: identityToken, rawNonce: rawNonce);
    await auth.signInWithCredential(credential);
  }

  Future<void> sendPhoneCode(String phoneNumber) async {
    final auth = _requireAuth();
    _webPhoneConfirmation = null;

    if (kIsWeb) {
      final verifier = RecaptchaVerifier(auth: FirebaseAuthPlatform.instance);
      _webPhoneConfirmation = await auth.signInWithPhoneNumber(
        phoneNumber.trim(),
        verifier,
      );
      return;
    }

    final completion = Completer<void>();
    var codeSent = false;
    await auth.verifyPhoneNumber(
      phoneNumber: phoneNumber.trim(),
      timeout: const Duration(seconds: 60),
      verificationCompleted: (credential) async {
        try {
          await auth.signInWithCredential(credential);
          if (!completion.isCompleted) completion.complete();
        } on FirebaseAuthException catch (error) {
          if (!completion.isCompleted) completion.completeError(error);
        }
      },
      verificationFailed: (error) {
        if (!completion.isCompleted) completion.completeError(error);
      },
      codeSent: (verificationId, resendToken) {
        _nativeVerificationId = verificationId;
        codeSent = true;
        if (!completion.isCompleted) completion.complete();
      },
      codeAutoRetrievalTimeout: (verificationId) {
        _nativeVerificationId = verificationId;
        if (!completion.isCompleted) completion.complete();
      },
    );
    await completion.future;
    if (!codeSent && _nativeVerificationId == null && !isAuthenticated) {
      throw StateError('The SMS verification code could not be sent.');
    }
  }

  String? _nativeVerificationId;

  Future<void> verifyPhoneCode(String smsCode) async {
    final webConfirmation = _webPhoneConfirmation;
    if (webConfirmation != null) {
      await webConfirmation.confirm(smsCode.trim());
      _webPhoneConfirmation = null;
      return;
    }
    final verificationId = _nativeVerificationId;
    if (verificationId == null) {
      throw StateError('Request an SMS verification code first.');
    }
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode.trim(),
    );
    await _requireAuth().signInWithCredential(credential);
    _nativeVerificationId = null;
  }

  Future<void> enterGuestMode() async {
    if (!guestModeEnabled) {
      throw StateError('Guest Mode is disabled by app configuration.');
    }
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_guestSessionKey, true);
    _guestSession = true;
    notifyListeners();
  }

  Future<void> exitGuestMode() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_guestSessionKey, false);
    _guestSession = false;
    notifyListeners();
  }

  Future<void> signOut() async {
    if (_testMode) {
      _testAuthenticated = false;
    } else {
      await _auth?.signOut();
    }
    await exitGuestMode();
  }

  FirebaseAuth _requireAuth() {
    final auth = _auth;
    if (auth == null) {
      throw StateError(
        _configurationError ??
            'Firebase Authentication is not configured for this platform.',
      );
    }
    return auth;
  }

  String _generateNonce([int length = 32]) {
    const characters =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(
      length,
      (_) => characters[random.nextInt(characters.length)],
    ).join();
  }

  String _describeError(Object error) => switch (error) {
    FirebaseAuthException(:final message, :final code) =>
      message ?? 'Authentication failed ($code).',
    StateError(:final message) => message,
    UnsupportedError(:final message) =>
      message ?? 'This sign-in method is unavailable.',
    _ => 'Authentication failed. Please try again.',
  };

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}

class EmailRegistrationResult {
  const EmailRegistrationResult({
    required this.credential,
    required this.verificationSent,
    this.verificationError,
  });

  final UserCredential credential;
  final bool verificationSent;
  final String? verificationError;
}

FirebaseOptions? get _firebaseWebOptionsFromEnvironment {
  const apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  const appId = String.fromEnvironment('FIREBASE_APP_ID');
  const messagingSenderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
  );
  const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  const authDomain = String.fromEnvironment('FIREBASE_AUTH_DOMAIN');
  if (apiKey.isEmpty ||
      appId.isEmpty ||
      messagingSenderId.isEmpty ||
      projectId.isEmpty ||
      authDomain.isEmpty) {
    return null;
  }
  return const FirebaseOptions(
    apiKey: apiKey,
    appId: appId,
    messagingSenderId: messagingSenderId,
    projectId: projectId,
    authDomain: authDomain,
    storageBucket: String.fromEnvironment('FIREBASE_STORAGE_BUCKET'),
  );
}
