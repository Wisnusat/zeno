import 'package:cloud_firestore/cloud_firestore.dart';

import 'firestore_conv.dart';

/// A recurring income/expense template. Lives at
/// `users/{uid}/recurringTemplates/{id}`.
class RecurringTemplateModel {
  const RecurringTemplateModel({
    required this.id,
    required this.userId,
    required this.amountIdr,
    required this.type,
    required this.categoryId,
    this.note,
    required this.dayOfMonth,
    this.isActive = true,
    this.isDeleted = false,
    this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final int amountIdr;
  final String type;
  final String categoryId;
  final String? note;
  final int dayOfMonth;
  final bool isActive;
  final bool isDeleted;
  final DateTime? deletedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory RecurringTemplateModel.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data() ?? const {};
    final now = DateTime.now();
    return RecurringTemplateModel(
      id: doc.id,
      userId: (d['userId'] as String?) ?? '',
      amountIdr: intOf(d['amountIdr']),
      type: (d['type'] as String?) ?? 'expense',
      categoryId: (d['categoryId'] as String?) ?? '',
      note: d['note'] as String?,
      dayOfMonth: intOf(d['dayOfMonth'], 1),
      isActive: (d['isActive'] as bool?) ?? true,
      isDeleted: (d['isDeleted'] as bool?) ?? false,
      deletedAt: dateOrNull(d['deletedAt']),
      createdAt: dateOr(d['createdAt'], now),
      updatedAt: dateOr(d['updatedAt'], now),
    );
  }

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'amountIdr': amountIdr,
        'type': type,
        'categoryId': categoryId,
        'note': note,
        'dayOfMonth': dayOfMonth,
        'isActive': isActive,
        'isDeleted': isDeleted,
        'deletedAt': tsOrNull(deletedAt),
        'createdAt': ts(createdAt),
        'updatedAt': ts(updatedAt),
      };
}
