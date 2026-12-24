import 'package:supabase_flutter/supabase_flutter.dart';

/// Central Supabase configuration.
///
/// Credentials are injected at build time via `--dart-define`:
/// ```
/// flutter run --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
///              --dart-define=SUPABASE_ANON_KEY=eyJ...
/// ```
///
/// If the app is built without these, [isConfigured] is `false` and the
/// application runs fully in offline-first local mode: all features still work
/// against the local Drift database, cloud sync is a no-op, and authentication
/// falls back to a local (guest-only) mode with a clear "not configured" hint.
class SupabaseConfig {
  SupabaseConfig._();

  static const String url = String.fromEnvironment('SUPABASE_URL');
  static const String anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  /// The Supabase client. Only valid once [Supabase.initialize] has been called
  /// in [main]. Guard all access with [isConfigured].
  static SupabaseClient get client => Supabase.instance.client;

  static bool get isConfigured =>
      url.isNotEmpty &&
      anonKey.isNotEmpty &&
      !url.toLowerCase().startsWith('http://localhost');

  /// Initializes Supabase when configured. When credentials are absent the
  /// app stays fully offline: this is a no-op and [client] must never be
  /// touched (guard it with [isConfigured]).
  static Future<void> initialize() async {
    if (!isConfigured) return;
    await Supabase.initialize(url: url, publishableKey: anonKey);
  }
}
