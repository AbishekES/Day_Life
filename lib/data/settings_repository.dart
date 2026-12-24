import '../database/app_database.dart';

/// Key/value settings persisted per user (table `settings`).
class SettingsRepository {
  SettingsRepository(this.db);

  final AppDatabase db;

  static const String keyThemeMode = 'theme_mode';
  static const String keyLanguage = 'language_code';
  static const String keyOnboardingDone = 'onboarding_done';
  static const String keyLastSync = 'last_sync_ms';
  static const String keySnoozeMinutes = 'snooze_minutes';
  static const String keyGraceMinutes = 'grace_minutes';

  Future<String?> get(String key) => db.getSetting(key);

  Future<void> set(String key, String value) => db.setSetting(key, value);

  Future<bool> getBool(String key, {bool fallback = false}) async {
    final v = await get(key);
    if (v == null) return fallback;
    return v == 'true' || v == '1';
  }

  Future<void> setBool(String key, bool value) => set(key, value ? 'true' : 'false');

  Future<int?> getInt(String key) async {
    final v = await get(key);
    return v == null ? null : int.tryParse(v);
  }

  Future<Map<String, String>> getAll() async {
    final rows = await db.select(db.settingsTable).get();
    return {for (final r in rows) r.key: r.value};
  }
}
