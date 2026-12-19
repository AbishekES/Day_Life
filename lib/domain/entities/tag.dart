// lib/domain/entities/tag.dart
// Tag domain entity

import 'package:equatable/equatable.dart';

class TagEntity extends Equatable {
  final String id;
  final String ownerId;
  final String name;
  final int? color;
  final int createdAt;
  final int updatedAt;

  const TagEntity({
    required this.id,
    required this.ownerId,
    required this.name,
    this.color,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [id, ownerId, name, color, createdAt, updatedAt];

  TagEntity copyWith({
    String? id,
    String? ownerId,
    String? name,
    int? color,
    int? createdAt,
    int? updatedAt,
  }) {
    return TagEntity(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      color: color ?? this.color,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}