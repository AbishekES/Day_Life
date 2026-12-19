// lib/presentation/providers/routine_providers.dart
// Riverpod providers for routine-related UI state

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:day_life/domain/entities/routine.dart';
import 'package:day_life/domain/entities/routine_step.dart';
import 'package:day_life/domain/entities/routine_daily_status.dart';
import 'package:day_life/presentation/providers/repository_providers.dart';
import 'package:day_life/core/services/current_owner_provider.dart';

// Helper to get today's date at midnight UTC
int _todayDate() {
  final now = DateTime.now();
  return DateTime.utc(now.year, now.month, now.day).millisecondsSinceEpoch;
}

// Watch all routines for current owner
final allRoutinesProvider = StreamProvider<List<RoutineEntity>>((ref) {
  final repo = ref.watch(routineRepositoryProvider);
  final ownerId = ref.watch(currentOwnerIdProvider);
  return repo.watchAllRoutines(ownerId);
});

// Watch enabled routines for current owner
final enabledRoutinesProvider = FutureProvider<List<RoutineEntity>>((ref) {
  final repo = ref.watch(routineRepositoryProvider);
  final ownerId = ref.watch(currentOwnerIdProvider);
  return repo.getEnabledRoutines(ownerId);
});

// Watch single routine by ID
final routineByIdProvider = FutureProvider.family<RoutineEntity?, String>((ref, id) {
  final repo = ref.watch(routineRepositoryProvider);
  final ownerId = ref.watch(currentOwnerIdProvider);
  return repo.getRoutine(ownerId, id);
});

// Steps for a routine
final stepsForRoutineProvider = FutureProvider.family<List<RoutineStepEntity>, String>((ref, routineId) {
  final repo = ref.watch(routineRepositoryProvider);
  final ownerId = ref.watch(currentOwnerIdProvider);
  return repo.getStepsForRoutine(ownerId, routineId);
});

// Today's daily status for a routine
final routineDailyStatusProvider = FutureProvider.family<RoutineDailyStatusEntity?, ({
  String routineId,
  int? date,
})>((ref, params) {
  final repo = ref.watch(routineRepositoryProvider);
  final ownerId = ref.watch(currentOwnerIdProvider);
  final date = params.date ?? _todayDate();
  return repo.getDailyStatus(ownerId, params.routineId, date);
});

// Step daily statuses for a routine on a specific date
final routineStepDailyStatusesProvider = FutureProvider.family<List<RoutineStepDailyStatusEntity>, ({
  String routineId,
  int? date,
})>((ref, params) {
  final repo = ref.watch(routineRepositoryProvider);
  final ownerId = ref.watch(currentOwnerIdProvider);
  final date = params.date ?? _todayDate();
  return repo.getStepDailyStatuses(ownerId, params.routineId, date);
});