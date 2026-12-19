// lib/presentation/providers/settings_providers.dart
// Riverpod providers for settings-related UI state

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:day_life/domain/entities/settings.dart';
import 'package:day_life/presentation/providers/repository_providers.dart';
import 'package:day_life/core/services/current_owner_provider.dart';

// Watch app settings for current owner
final appSettingsProvider = FutureProvider<AppSettingsEntity?>((ref) {
  final repo = ref.watch(settingsRepositoryProvider);
  final ownerId = ref.watch(currentOwnerIdProvider);
  return repo.getSettings(ownerId);
});

// Theme mode
final themeModeProvider = FutureProvider<ThemeModeEntity?>((ref) {
  final settings = ref.watch(appSettingsProvider.future);
  return settings.then((s) => s?.themeMode);
});

// Week start day
final weekStartDayProvider = FutureProvider<int>((ref) {
  final settings = ref.watch(appSettingsProvider.future);
  return settings.then((s) => s?.weekStartDay ?? 1);
});

// Default reminder offsets
final defaultReminderOffsetsProvider = FutureProvider<List<int>>((ref) {
  final settings = ref.watch(appSettingsProvider.future);
  return settings.then((s) => s?.defaultReminderOffsets ?? [5, 10, 15, 30, 60]);
});

// Backup metadata
final backupsForOwnerProvider = FutureProvider<List<BackupMetadataEntity>>((ref) {
  final repo = ref.watch(settingsRepositoryProvider);
  final ownerId = ref.watch(currentOwnerIdProvider);
  return repo.getBackupsForOwner(ownerId);
});

// Latest backup
final latestBackupProvider = FutureProvider<BackupMetadataEntity?>((ref) {
  final repo = ref.watch(settingsRepositoryProvider);
  final ownerId = ref.watch(currentOwnerIdProvider);
  return repo.getLatestBackup(ownerId);
});