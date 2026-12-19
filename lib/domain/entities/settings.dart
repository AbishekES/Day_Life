// lib/domain/entities/settings.dart
// App settings domain entity

import 'package:equatable/equatable.dart';

enum ThemeModeEntity {
  system(0),
  light(1),
  dark(2);

  final int value;
  const ThemeModeEntity(this.value);

  static ThemeModeEntity fromInt(int value) =>
      ThemeModeEntity.values.firstWhere(
        (e) => e.value == value,
        orElse: () => ThemeModeEntity.system,
      );
}

class AppSettingsEntity extends Equatable {
  final String ownerId;
  final ThemeModeEntity themeMode;
  final int weekStartDay; // 1=Mon..7=Sun
  final List<int> defaultReminderOffsets; // Minutes
  final String? reminderSound;
  final bool reminderVibration;
  final String? alarmSound;
  final bool alarmVibration;
  final bool completionConfirmation;
  final int streakThreshold; // Percent
  final int gracePeriodMinutes;
  final int maxSnoozeCount;
  final int createdAt;
  final int updatedAt;

  const AppSettingsEntity({
    required this.ownerId,
    required this.themeMode,
    required this.weekStartDay,
    required this.defaultReminderOffsets,
    this.reminderSound,
    required this.reminderVibration,
    this.alarmSound,
    required this.alarmVibration,
    required this.completionConfirmation,
    required this.streakThreshold,
    required this.gracePeriodMinutes,
    required this.maxSnoozeCount,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
    ownerId,
    themeMode,
    weekStartDay,
    defaultReminderOffsets,
    reminderSound,
    reminderVibration,
    alarmSound,
    alarmVibration,
    completionConfirmation,
    streakThreshold,
    gracePeriodMinutes,
    maxSnoozeCount,
    createdAt,
    updatedAt,
  ];

  AppSettingsEntity copyWith({
    String? ownerId,
    ThemeModeEntity? themeMode,
    int? weekStartDay,
    List<int>? defaultReminderOffsets,
    String? reminderSound,
    bool? reminderVibration,
    String? alarmSound,
    bool? alarmVibration,
    bool? completionConfirmation,
    int? streakThreshold,
    int? gracePeriodMinutes,
    int? maxSnoozeCount,
    int? createdAt,
    int? updatedAt,
  }) {
    return AppSettingsEntity(
      ownerId: ownerId ?? this.ownerId,
      themeMode: themeMode ?? this.themeMode,
      weekStartDay: weekStartDay ?? this.weekStartDay,
      defaultReminderOffsets:
          defaultReminderOffsets ?? this.defaultReminderOffsets,
      reminderSound: reminderSound ?? this.reminderSound,
      reminderVibration: reminderVibration ?? this.reminderVibration,
      alarmSound: alarmSound ?? this.alarmSound,
      alarmVibration: alarmVibration ?? this.alarmVibration,
      completionConfirmation:
          completionConfirmation ?? this.completionConfirmation,
      streakThreshold: streakThreshold ?? this.streakThreshold,
      gracePeriodMinutes: gracePeriodMinutes ?? this.gracePeriodMinutes,
      maxSnoozeCount: maxSnoozeCount ?? this.maxSnoozeCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class BackupMetadataEntity extends Equatable {
  final String id;
  final String ownerId;
  final int schemaVersion;
  final String appVersion;
  final int exportedAt;
  final String checksum; // SHA-256 hex
  final String dataJson; // Full backup payload
  final int createdAt;

  const BackupMetadataEntity({
    required this.id,
    required this.ownerId,
    required this.schemaVersion,
    required this.appVersion,
    required this.exportedAt,
    required this.checksum,
    required this.dataJson,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
    id,
    ownerId,
    schemaVersion,
    appVersion,
    exportedAt,
    checksum,
    dataJson,
    createdAt,
  ];
}
