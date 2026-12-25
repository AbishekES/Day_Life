import 'package:supabase_flutter/supabase_flutter.dart';

/// Central Supabase configuration.
///
/// Credentials can be overridden at build time via `--dart-define`:
/// ```
/// flutter run --dart-define=SUPABASE_URL=https://wekeaknvknvaroirpybq.supabase.co
///              --dart-define=SUPABASE_ANON_KEY=sb_publishable_I4tXj_fP17is4y3hZLOQAg_cT-xS7MF
/// ```
///
/// When no credentials are available, [isConfigured] is `false` and
/// authentication is unavailable: sign-in / sign-up surface a clear
/// "not configured" hint, so no account can be created until credentials
/// are supplied. Local storage still works fully offline.
class SupabaseConfig {
  SupabaseConfig._();

  static const String _envUrl = String.fromEnvironment('https://wekeaknvknvaroirpybq.supabase.co');
  static const String _envAnonKey = String.fromEnvironment('sb_publishable_I4tXj_fP17is4y3hZLOQAg_cT-xS7MF');

  /// Project defaults: the public project URL and publishable key, which are
  /// safe to embed in a client app. `--dart-define` takes precedence.
  static const String _defaultUrl = 'https://wekeaknvknvaroirpybq.supabase.co';
  static const String _defaultAnonKey =
      'sb_publishable_I4tXj_fP17is4y3hZLOQAg_cT-xS7MF';

  static String get url => _envUrl.isNotEmpty ? _envUrl : _defaultUrl;
  static String get anonKey =>
      _envAnonKey.isNotEmpty ? _envAnonKey : _defaultAnonKey;

  static bool _initialized = false;

  static bool get _hasCredentials =>
      url.isNotEmpty &&
      anonKey.isNotEmpty &&
      !url.toLowerCase().startsWith('http://localhost');

  /// True once Supabase has been initialized with valid credentials. Guard all
  /// access to [client] with this flag.
  static bool get isConfigured => _initialized;

  /// The Supabase client. Only valid once [initialize] has completed and
  /// [isConfigured] is `true`.
  static SupabaseClient get client => Supabase.instance.client;

  /// Initializes Supabase when credentials are available. When they are absent
  /// the app stays fully offline: this is a no-op and [client] must never be
  /// touched (guard it with [isConfigured]).
  static Future<void> initialize() async {
    if (!_hasCredentials) return;
    await Supabase.initialize(url: url, publishableKey: anonKey);
    _initialized = true;
  }
}
