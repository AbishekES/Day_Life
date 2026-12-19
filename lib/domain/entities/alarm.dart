// lib/domain/entities/alarm.dart
// Alarm domain entity

import 'package:equatable/equatable.dart';

enum AlarmStatus {
  scheduled(0),
  fired(1),
  snoozed(2),
  dismissed(3),
  cancelled(4),
  missed(5);

  final int value;
  const AlarmStatus(this.value);

  static AlarmStatus fromInt(int value) => AlarmStatus.values.firstWhere(
    (e) => e.value == value,
    orElse: () => AlarmStatus.scheduled,
  );
}

enum AlarmType {
  task(0),
  standaloneWakeup(1);

  final int value;
  const AlarmType(this.value);

  static AlarmType fromInt(int value) => AlarmType.values.firstWhere(
    (e) => e.value == value,
    orElse: () => AlarmType.task,
  );
}

class AlarmEntity extends Equatable {
  final String id;
  final String ownerId;
  final String? taskId; // null = standalone alarm
  final int triggerAt; // UTC ms (next fire time)
  final int repeatDaysMask; // Bitmask Mon-Sun (0 = one-time)
  final bool isEnabled;
  final int osAlarmId; // Separate ID space from reminders
  final AlarmType alarmType;
  final String? sound;
  final bool vibration;
  final double volume; // 0.0-1.0
  final int durationSeconds;
  final bool autoSilence;
  final AlarmStatus status;
  final int snoozeCount;
  final int maxSnoozeCount;
  final int createdAt;
  final int updatedAt;

  const AlarmEntity({
    required this.id,
    required this.ownerId,
    this.taskId,
    required this.triggerAt,
    required this.repeatDaysMask,
    required this.isEnabled,
    required this.osAlarmId,
    required this.alarmType,
    this.sound,
    required this.vibration,
    required this.volume,
    required this.durationSeconds,
    required this.autoSilence,
    required this.status,
    required this.snoozeCount,
    required this.maxSnoozeCount,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isRecurring => repeatDaysMask != 0;
  bool get canSnooze => snoozeCount < maxSnoozeCount;
  bool get isActive =>
      isEnabled &&
      (status == AlarmStatus.scheduled || status == AlarmStatus.snoozed);

  List<int> get repeatDays {
    final days = <int>[];
    for (int i = 0; i < 7; i++) {
      if (repeatDaysMask & (1 << i) != 0) days.add(i); // 0=Mon..6=Sun
    }
    return days;
  }

  @override
  List<Object?> get props => [
    id,
    ownerId,
    taskId,
    triggerAt,
    repeatDaysMask,
    isEnabled,
    osAlarmId,
    alarmType,
    sound,
    vibration,
    volume,
    durationSeconds,
    autoSilence,
    status,
    snoozeCount,
    maxSnoozeCount,
    createdAt,
    updatedAt,
  ];

  AlarmEntity copyWith({
    String? id,
    String? ownerId,
    String? taskId,
    int? triggerAt,
    int? repeatDaysMask,
    bool? isEnabled,
    int? osAlarmId,
    AlarmType? alarmType,
    String? sound,
    bool? vibration,
    double? volume,
    int? durationSeconds,
    bool? autoSilence,
    AlarmStatus? status,
    int? snoozeCount,
    int? maxSnoozeCount,
    int? createdAt,
    int? updatedAt,
  }) {
    return AlarmEntity(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      taskId: taskId ?? this.taskId,
      triggerAt: triggerAt ?? this.triggerAt,
      repeatDaysMask: repeatDaysMask ?? this.repeatDaysMask,
      isEnabled: isEnabled ?? this.isEnabled,
      osAlarmId: osAlarmId ?? this.osAlarmId,
      alarmType: alarmType ?? this.alarmType,
      sound: sound ?? this.sound,
      vibration: vibration ?? this.vibration,
      volume: volume ?? this.volume,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      autoSilence: autoSilence ?? this.autoSilence,
      status: status ?? this.status,
      snoozeCount: snoozeCount ?? this.snoozeCount,
      maxSnoozeCount: maxSnoozeCount ?? this.maxSnoozeCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
