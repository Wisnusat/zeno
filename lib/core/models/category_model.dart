import 'package:cloud_firestore/cloud_firestore.dart';

import 'firestore_conv.dart';

/// A spending/income category. Lives at `users/{uid}/categories/{id}`.
///
/// System categories (`isSystem == true`, deterministic `sys-*` ids) are seeded
/// once per account; user categories are created by the user.
class CategoryModel {
  const CategoryModel({
    required this.id,
    this.userId,
    required this.name,
    this.icon = '📦',
    this.colorHex = '#888780',
    this.monthlyBudgetIdr,
    this.sortOrder = 0,
    this.isSystem = false,
    this.isDeleted = false,
    this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String? userId;
  final String name;
  final String icon;
  final String colorHex;
  final int? monthlyBudgetIdr;
  final int sortOrder;
  final bool isSystem;
  final bool isDeleted;
  final DateTime? deletedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory CategoryModel.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data() ?? const {};
    final now = DateTime.now();
    return CategoryModel(
      id: doc.id,
      userId: d['userId'] as String?,
      name: (d['name'] as String?) ?? '',
      icon: (d['icon'] as String?) ?? '📦',
      colorHex: (d['colorHex'] as String?) ?? '#888780',
      monthlyBudgetIdr: intOrNull(d['monthlyBudgetIdr']),
      sortOrder: intOf(d['sortOrder']),
      isSystem: (d['isSystem'] as bool?) ?? false,
      isDeleted: (d['isDeleted'] as bool?) ?? false,
      deletedAt: dateOrNull(d['deletedAt']),
      createdAt: dateOr(d['createdAt'], now),
      updatedAt: dateOr(d['updatedAt'], now),
    );
  }

  Map<String, dynamic> toMap() => {
        if (userId != null) 'userId': userId,
        'name': name,
        'icon': icon,
        'colorHex': colorHex,
        'monthlyBudgetIdr': monthlyBudgetIdr,
        'sortOrder': sortOrder,
        'isSystem': isSystem,
        'isDeleted': isDeleted,
        'deletedAt': tsOrNull(deletedAt),
        'createdAt': ts(createdAt),
        'updatedAt': ts(updatedAt),
      };

  CategoryModel copyWith({
    String? name,
    String? icon,
    String? colorHex,
    int? monthlyBudgetIdr,
    int? sortOrder,
    bool? isDeleted,
    DateTime? deletedAt,
    DateTime? updatedAt,
  }) {
    return CategoryModel(
      id: id,
      userId: userId,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      colorHex: colorHex ?? this.colorHex,
      monthlyBudgetIdr: monthlyBudgetIdr ?? this.monthlyBudgetIdr,
      sortOrder: sortOrder ?? this.sortOrder,
      isSystem: isSystem,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: deletedAt ?? this.deletedAt,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
