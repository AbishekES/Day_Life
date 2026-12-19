// lib/presentation/providers/task_providers.dart
// Riverpod providers for task-related UI state

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:day_life/domain/entities/task.dart';
import 'package:day_life/domain/entities/subtask.dart';
import 'package:day_life/domain/entities/reminder.dart';
import 'package:day_life/domain/entities/alarm.dart';
import 'package:day_life/domain/entities/history.dart';
import 'package:day_life/app/theme/app_enums.dart';
import 'package:day_life/presentation/providers/repository_providers.dart';
import 'package:day_life/core/services/current_owner_provider.dart';

// Helper to get today's date at midnight UTC
int _todayDate() {
  final now = DateTime.now();
  return DateTime.utc(now.year, now.month, now.day).millisecondsSinceEpoch;
}

// Watch tasks for a specific date
final tasksForDateProvider = StreamProvider.family<List<TaskEntity>, int>((ref, date) {
  final repo = ref.watch(taskRepositoryProvider);
  final ownerId = ref.watch(currentOwnerIdProvider);
  return repo.watchTasksForDate(ownerId, date);
});

// Watch tasks for today
final tasksForTodayProvider = StreamProvider<List<TaskEntity>>((ref) {
  final repo = ref.watch(taskRepositoryProvider);
  final ownerId = ref.watch(currentOwnerIdProvider);
  return repo.watchTasksForDate(ownerId, _todayDate());
});

// Watch upcoming tasks (next 7 days)
final upcomingTasksProvider = StreamProvider<List<TaskEntity>>((ref) {
  final repo = ref.watch(taskRepositoryProvider);
  final ownerId = ref.watch(currentOwnerIdProvider);
  final now = DateTime.now();
  final startDate = DateTime.utc(now.year, now.month, now.day).millisecondsSinceEpoch;
  final endDate = startDate + 7 * 24 * 60 * 60 * 1000;
  return repo.watchTasksForDateRange(ownerId, startDate, endDate);
});

// Watch tasks by status
final tasksByStatusProvider = StreamProvider.family<List<TaskEntity>, TaskStatus>((ref, status) {
  final repo = ref.watch(taskRepositoryProvider);
  final ownerId = ref.watch(currentOwnerIdProvider);
  return repo.getTasksByStatus(ownerId, status).asStream();
});

// Watch single task by ID
final taskByIdProvider = FutureProvider.family<TaskEntity?, String>((ref, id) {
  final repo = ref.watch(taskRepositoryProvider);
  final ownerId = ref.watch(currentOwnerIdProvider);
  return repo.getTaskById(ownerId, id);
});

// Subtasks for a task
final subtasksForTaskProvider = FutureProvider.family<List<SubtaskEntity>, String>((ref, taskId) {
  final repo = ref.watch(taskRepositoryProvider);
  final ownerId = ref.watch(currentOwnerIdProvider);
  return repo.getSubtasksForTask(ownerId, taskId);
});

// Reminders for a task
final remindersForTaskProvider = FutureProvider.family<List<ReminderEntity>, String>((ref, taskId) {
  final repo = ref.watch(taskRepositoryProvider);
  final ownerId = ref.watch(currentOwnerIdProvider);
  return repo.getRemindersForTask(ownerId, taskId);
});

// Alarms for a task
final alarmsForTaskProvider = FutureProvider.family<List<AlarmEntity>, String>((ref, taskId) {
  final repo = ref.watch(taskRepositoryProvider);
  final ownerId = ref.watch(currentOwnerIdProvider);
  return repo.getAlarmsForTask(ownerId, taskId);
});

// Task history
final taskHistoryProvider = FutureProvider.family<List<TaskHistoryEntity>, String>((ref, taskId) {
  final repo = ref.watch(taskRepositoryProvider);
  final ownerId = ref.watch(currentOwnerIdProvider);
  return repo.getTaskHistory(ownerId, taskId);
});

// Search tasks
final searchTasksProvider = FutureProvider.family<List<TaskEntity>, ({
  String query,
  TaskStatus? status,
  Priority? priority,
  String? categoryId,
  List<String>? tagIds,
  int? startDate,
  int? endDate,
})>((ref, params) {
  final repo = ref.watch(taskRepositoryProvider);
  final ownerId = ref.watch(currentOwnerIdProvider);
  return repo.searchTasks(
    ownerId,
    params.query,
    status: params.status,
    priority: params.priority,
    categoryId: params.categoryId,
    tagIds: params.tagIds,
    startDate: params.startDate,
    endDate: params.endDate,
  );
});

// Upcoming reminders
final upcomingRemindersProvider = StreamProvider<List<ReminderEntity>>((ref) {
  final repo = ref.watch(reminderRepositoryProvider);
  final ownerId = ref.watch(currentOwnerIdProvider);
  return repo.watchUpcomingReminders(ownerId);
});

// Upcoming alarms
final upcomingAlarmsProvider = StreamProvider<List<AlarmEntity>>((ref) {
  final repo = ref.watch(alarmRepositoryProvider);
  final ownerId = ref.watch(currentOwnerIdProvider);
  return repo.watchUpcomingAlarms(ownerId);
});