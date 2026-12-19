// lib/domain/entities/category.dart
// Category domain entity

import 'package:equatable/equatable.dart';

class CategoryEntity extends Equatable {
  final String id;
  final String ownerId;
  final String name;
  final int color; // ARGB
  final String? icon;
  final bool isSystem;
  final int sortOrder;
  final int createdAt;
  final int updatedAt;

  const CategoryEntity({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.color,
    this.icon,
    required this.isSystem,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
    id, ownerId, name, color, icon, isSystem, sortOrder, createdAt, updatedAt,
  ];

  CategoryEntity copyWith({
    String? id,
    String? ownerId,
    String? name,
    int? color,
    String? icon,
    bool? isSystem,
    int? sortOrder,
    int? createdAt,
    int? updatedAt,
  }) {
    return CategoryEntity(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      color: color ?? this.color,
      icon: icon ?? this.icon,
      isSystem: isSystem ?? this.isSystem,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}