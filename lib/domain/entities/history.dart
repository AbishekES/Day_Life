// lib/domain/entities/history.dart
// History domain entities

import 'package:equatable/equatable.dart';
import 'package:day_life/app/theme/app_enums.dart';

class TaskHistoryEntity extends Equatable {
  final String id;
  final String ownerId;
  final String taskId;
  final TaskStatus? fromStatus;
  final TaskStatus toStatus;
  final int changedAt;
  final String? metadata; // JSON

  const TaskHistoryEntity({
    required this.id,
    required this.ownerId,
    required this.taskId,
    this.fromStatus,
    required this.toStatus,
    required this.changedAt,
    this.metadata,
  });

  @override
  List<Object?> get props => [
    id,
    ownerId,
    taskId,
    fromStatus,
    toStatus,
    changedAt,
    metadata,
  ];
}

class AlarmHistoryEntity extends Equatable {
  final String id;
  final String ownerId;
  final String alarmId;
  final AlarmHistoryEvent event;
  final int occurredAt;
  final String? metadata; // JSON

  const AlarmHistoryEntity({
    required this.id,
    required this.ownerId,
    required this.alarmId,
    required this.event,
    required this.occurredAt,
    this.metadata,
  });

  @override
  List<Object?> get props => [
    id,
    ownerId,
    alarmId,
    event,
    occurredAt,
    metadata,
  ];
}

class ReminderHistoryEntity extends Equatable {
  final String id;
  final String ownerId;
  final String reminderId;
  final ReminderHistoryEvent event;
  final int occurredAt;
  final String? metadata; // JSON

  const ReminderHistoryEntity({
    required this.id,
    required this.ownerId,
    required this.reminderId,
    required this.event,
    required this.occurredAt,
    this.metadata,
  });

  @override
  List<Object?> get props => [
    id,
    ownerId,
    reminderId,
    event,
    occurredAt,
    metadata,
  ];
}

enum AlarmHistoryEvent {
  fired(0),
  snoozed(1),
  dismissed(2),
  missed(3),
  cancelled(4),
  recoveredAfterReboot(5);

  final int value;
  const AlarmHistoryEvent(this.value);

  static AlarmHistoryEvent fromInt(int value) =>
      AlarmHistoryEvent.values.firstWhere(
        (e) => e.value == value,
        orElse: () => AlarmHistoryEvent.fired,
      );
}

enum ReminderHistoryEvent {
  fired(0),
  snoozed(1),
  dismissed(2),
  missed(3),
  cancelled(4);

  final int value;
  const ReminderHistoryEvent(this.value);

  static ReminderHistoryEvent fromInt(int value) =>
      ReminderHistoryEvent.values.firstWhere(
        (e) => e.value == value,
        orElse: () => ReminderHistoryEvent.fired,
      );
}
