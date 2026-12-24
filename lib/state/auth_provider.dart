import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/supabase_config.dart';

/// Authentication + guest-mode state.
///
/// When Supabase is configured at build time ([SupabaseConfig.isConfigured]),
/// this drives real email/password auth with persistent sessions. When it is
/// not configured, the provider still works but exposes [cloudEnabled] =
/// `false` and surfaces a clear message so the UI can offer guest mode.
class AuthProvider extends ChangeNotifier {
  AuthProvider();

  /// Lazily resolved so that constructing the provider in an offline build
  /// (Supabase not initialized) never throws. Only valid when
  /// [SupabaseConfig.isConfigured] is `true`.
  SupabaseClient get _client => Supabase.instance.client;

  User? _user;
  bool _initialized = false;
  bool _busy = false;
  String? _lastError;
  bool _guestMode = false;

  StreamSubscription<AuthState>? _sub;

  bool get isInitialized => _initialized;
  bool get isBusy => _busy;
  bool get isAuthenticated => _user != null;
  bool get isGuest => _guestMode && _user == null;
  bool get cloudEnabled => SupabaseConfig.isConfigured;
  String? get lastError => _lastError;
  User? get user => _user;
  String? get userId => _user?.id;
  String? get email => _user?.email;

  String get displayName {
    final meta = _user?.userMetadata?['full_name'];
    if (meta is String && meta.isNotEmpty) return meta;
    return email ?? 'Guest';
  }

  Future<void> init() async {
    if (SupabaseConfig.isConfigured) {
      _sub = _client.auth.onAuthStateChange.listen((data) {
        _user = data.session?.user;
        if (data.session?.user != null) _guestMode = false;
        _lastError = null;
        notifyListeners();
      });
      final session = _client.auth.currentSession;
      _user = session?.user;
    } else {
      _user = null;
    }
    _initialized = true;
    notifyListeners();
  }

  Future<String?> signIn({required String email, required String password}) async {
    _lastError = null;
    if (!SupabaseConfig.isConfigured) {
      _lastError = 'Supabase is not configured for this build.';
      notifyListeners();
      return _lastError;
    }
    _setBusy(true);
    try {
      await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      // [onAuthStateChange] updates [_user] and notifies.
      return null;
    } on AuthException catch (e) {
      _lastError = _humanError(e);
      notifyListeners();
      return _lastError;
    } finally {
      _setBusy(false);
    }
  }

  Future<String?> signUp({
    required String email,
    required String password,
    String fullName = '',
  }) async {
    _lastError = null;
    if (!SupabaseConfig.isConfigured) {
      _lastError = 'Supabase is not configured for this build.';
      notifyListeners();
      return _lastError;
    }
    _setBusy(true);
    try {
      await _client.auth.signUp(
        email: email,
        password: password,
        data: fullName.isNotEmpty ? {'full_name': fullName} : const {},
      );
      return null;
    } on AuthException catch (e) {
      _lastError = _humanError(e);
      notifyListeners();
      return _lastError;
    } finally {
      _setBusy(false);
    }
  }

  Future<String?> resetPassword(String email) async {
    _lastError = null;
    if (!SupabaseConfig.isConfigured) {
      _lastError = 'Supabase is not configured for this build.';
      notifyListeners();
      return _lastError;
    }
    _setBusy(true);
    try {
      await _client.auth.resetPasswordForEmail(email);
      return null;
    } on AuthException catch (e) {
      _lastError = _humanError(e);
      notifyListeners();
      return _lastError;
    } finally {
      _setBusy(false);
    }
  }

  Future<void> signOut() async {
    _guestMode = false;
    if (SupabaseConfig.isConfigured) {
      try {
        await _client.auth.signOut();
      } catch (_) {}
    }
    _user = null;
    _lastError = null;
    notifyListeners();
  }

  void enterGuestMode() {
    _guestMode = true;
    _user = null;
    _lastError = null;
    notifyListeners();
  }

  void exitGuestMode() {
    _guestMode = false;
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

  static String _humanError(AuthException e) {
    switch (e.code) {
      case 'invalid_credentials':
        return 'Incorrect email or password.';
      case 'email_not_confirmed':
        return 'Confirm your email first (check your inbox).';
      case 'user_already_registered':
      case 'user_exists':
        return 'That email is already registered. Try logging in.';
      default:
        return e.message;
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
