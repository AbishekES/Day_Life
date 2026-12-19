// lib/domain/entities/reminder.dart
// Reminder domain entity

import 'package:equatable/equatable.dart';

enum ReminderStatus {
  scheduled(0),
  fired(1),
  snoozed(2),
  dismissed(3),
  cancelled(4),
  missed(5);

  final int value;
  const ReminderStatus(this.value);

  static ReminderStatus fromInt(int value) => ReminderStatus.values.firstWhere(
    (e) => e.value == value,
    orElse: () => ReminderStatus.scheduled,
  );
}

class ReminderEntity extends Equatable {
  final String id;
  final String ownerId;
  final String taskId;
  final int? offsetMinutes; // Minutes before start (null = custom time)
  final int triggerAt; // UTC ms when reminder fires
  final String? customTime; // "HH:mm" for all-day tasks
  final int osNotificationId; // Deterministic 31-bit int
  final String? notificationChannel;
  final String? sound;
  final bool vibration;
  final int snoozeCount;
  final int maxSnoozeCount;
  final int defaultSnoozeMinutes;
  final ReminderStatus status;
  final int createdAt;
  final int updatedAt;

  const ReminderEntity({
    required this.id,
    required this.ownerId,
    required this.taskId,
    this.offsetMinutes,
    required this.triggerAt,
    this.customTime,
    required this.osNotificationId,
    this.notificationChannel,
    this.sound,
    required this.vibration,
    required this.snoozeCount,
    required this.maxSnoozeCount,
    required this.defaultSnoozeMinutes,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get canSnooze => snoozeCount < maxSnoozeCount;
  bool get isActive =>
      status == ReminderStatus.scheduled || status == ReminderStatus.snoozed;

  @override
  List<Object?> get props => [
    id,
    ownerId,
    taskId,
    offsetMinutes,
    triggerAt,
    customTime,
    osNotificationId,
    notificationChannel,
    sound,
    vibration,
    snoozeCount,
    maxSnoozeCount,
    defaultSnoozeMinutes,
    status,
    createdAt,
    updatedAt,
  ];

  ReminderEntity copyWith({
    String? id,
    String? ownerId,
    String? taskId,
    int? offsetMinutes,
    int? triggerAt,
    String? customTime,
    int? osNotificationId,
    String? notificationChannel,
    String? sound,
    bool? vibration,
    int? snoozeCount,
    int? maxSnoozeCount,
    int? defaultSnoozeMinutes,
    ReminderStatus? status,
    int? createdAt,
    int? updatedAt,
  }) {
    return ReminderEntity(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      taskId: taskId ?? this.taskId,
      offsetMinutes: offsetMinutes ?? this.offsetMinutes,
      triggerAt: triggerAt ?? this.triggerAt,
      customTime: customTime ?? this.customTime,
      osNotificationId: osNotificationId ?? this.osNotificationId,
      notificationChannel: notificationChannel ?? this.notificationChannel,
      sound: sound ?? this.sound,
      vibration: vibration ?? this.vibration,
      snoozeCount: snoozeCount ?? this.snoozeCount,
      maxSnoozeCount: maxSnoozeCount ?? this.maxSnoozeCount,
      defaultSnoozeMinutes: defaultSnoozeMinutes ?? this.defaultSnoozeMinutes,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
