import 'package:cloud_firestore/cloud_firestore.dart';

import 'firestore_conv.dart';

/// A single ledger entry. Lives at `users/{uid}/transactions/{id}`.
///
/// `amountIdr` is integer IDR. `transactionDate` is the user-selected day at
/// local midnight (not a server timestamp).
class TransactionModel {
  const TransactionModel({
    required this.id,
    required this.userId,
    required this.amountIdr,
    required this.type,
    required this.categoryId,
    this.note,
    required this.transactionDate,
    this.isRecurring = false,
    this.recurringTemplateId,
    this.isDeleted = false,
    this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final int amountIdr;

  /// `income` | `expense` | `goal_contribution`.
  final String type;
  final String categoryId;
  final String? note;
  final DateTime transactionDate;
  final bool isRecurring;
  final String? recurringTemplateId;
  final bool isDeleted;
  final DateTime? deletedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory TransactionModel.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data() ?? const {};
    final now = DateTime.now();
    return TransactionModel(
      id: doc.id,
      userId: (d['userId'] as String?) ?? '',
      amountIdr: intOf(d['amountIdr']),
      type: (d['type'] as String?) ?? 'expense',
      categoryId: (d['categoryId'] as String?) ?? '',
      note: d['note'] as String?,
      transactionDate: dateOr(d['transactionDate'], now),
      isRecurring: (d['isRecurring'] as bool?) ?? false,
      recurringTemplateId: d['recurringTemplateId'] as String?,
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
        'transactionDate': ts(transactionDate),
        'isRecurring': isRecurring,
        'recurringTemplateId': recurringTemplateId,
        'isDeleted': isDeleted,
        'deletedAt': tsOrNull(deletedAt),
        'createdAt': ts(createdAt),
        'updatedAt': ts(updatedAt),
      };

  TransactionModel copyWith({
    int? amountIdr,
    String? type,
    String? categoryId,
    String? note,
    DateTime? transactionDate,
    bool? isRecurring,
    String? recurringTemplateId,
    bool? isDeleted,
    DateTime? deletedAt,
    DateTime? updatedAt,
  }) {
    return TransactionModel(
      id: id,
      userId: userId,
      amountIdr: amountIdr ?? this.amountIdr,
      type: type ?? this.type,
      categoryId: categoryId ?? this.categoryId,
      note: note ?? this.note,
      transactionDate: transactionDate ?? this.transactionDate,
      isRecurring: isRecurring ?? this.isRecurring,
      recurringTemplateId: recurringTemplateId ?? this.recurringTemplateId,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: deletedAt ?? this.deletedAt,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
