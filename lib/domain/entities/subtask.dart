// lib/domain/entities/subtask.dart
// Subtask domain entity

import 'package:equatable/equatable.dart';

class SubtaskEntity extends Equatable {
  final String id;
  final String ownerId;
  final String taskId;
  final String title;
  final bool isCompleted;
  final int sortOrder;
  final int createdAt;
  final int updatedAt;
  final int? completedAt;

  const SubtaskEntity({
    required this.id,
    required this.ownerId,
    required this.taskId,
    required this.title,
    required this.isCompleted,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
    this.completedAt,
  });

  @override
  List<Object?> get props => [
    id, ownerId, taskId, title, isCompleted, sortOrder,
    createdAt, updatedAt, completedAt,
  ];

  SubtaskEntity copyWith({
    String? id,
    String? ownerId,
    String? taskId,
    String? title,
    bool? isCompleted,
    int? sortOrder,
    int? createdAt,
    int? updatedAt,
    int? completedAt,
  }) {
    return SubtaskEntity(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      taskId: taskId ?? this.taskId,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}