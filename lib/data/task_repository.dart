import 'package:drift/drift.dart' show Value;

import '../database/app_database.dart';

/// Domain operations for tasks, on top of [AppDatabase].
class TaskRepository {
  TaskRepository(this.db);

  final AppDatabase db;

  Stream<List<Task>> watchAll({bool? completed}) =>
      db.watchTasks(completed: completed);

  Future<List<Task>> getAll({bool? completed}) =>
      db.getTasks(completed: completed);

  Future<Task> get(int id) => db.getTask(id);

  /// Tasks whose due time falls in `[fromMs, toMs]` and are not completed.
  Future<List<Task>> dueBetween(int fromMs, int toMs) async {
    final all = await db.getTasks(completed: false);
    return all
        .where((t) =>
            t.dueAt != null &&
            t.dueAt! >= fromMs &&
            t.dueAt! <= toMs)
        .toList();
  }

  Future<int> create({
    required String title,
    String? description,
    DateTime? dueAt,
    int priority = 1,
    String? category,
    bool completed = false,
  }) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return db.insertTask(TasksCompanion.insert(
      title: title,
      description: Value(description),
      dueAt: Value(dueAt?.millisecondsSinceEpoch),
      priority: Value(priority),
      completed: Value(completed),
      category: Value(category),
      createdAt: now,
      updatedAt: now,
    ));
  }

  Future<void> update({
    required int id,
    String? title,
    String? description,
    DateTime? dueAt,
    int? priority,
    String? category,
  }) async {
    final row = await db.getTask(id);
    await db.updateTask(TasksCompanion(
      id: Value(id),
      title: Value(title ?? row.title),
      description: Value(description ?? row.description),
      dueAt: Value(dueAt?.millisecondsSinceEpoch ?? row.dueAt),
      priority: Value(priority ?? row.priority),
      completed: Value(row.completed),
      category: Value(category ?? row.category),
      createdAt: Value(row.createdAt),
      updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
    ));
  }

  Future<void> setCompleted(int id, bool completed) =>
      (db.update(db.tasks)..where((t) => t.id.equals(id))).write(
            TasksCompanion(
              completed: Value(completed),
              updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
            ),
          );

  /// Toggles completion; returns the new state.
  Future<bool> toggleCompleted(int id) async {
    final row = await db.getTask(id);
    await setCompleted(id, !row.completed);
    return !row.completed;
  }

  /// Deletes the task and any reminders attached to it.
  Future<void> remove(int id) async {
    await (db.delete(db.reminders)..where((t) => t.taskId.equals(id))).go();
    await db.deleteTask(id);
  }
}
