import 'package:cloud_firestore/cloud_firestore.dart';

import 'firestore_conv.dart';

/// A savings goal. Lives at `users/{uid}/savingGoals/{id}`.
///
/// `currentAmountIdr` + `status` auto-complete are maintained client-side in
/// `GoalRepository.addContribution` (Firestore transaction).
class SavingGoalModel {
  const SavingGoalModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.targetAmountIdr,
    this.currentAmountIdr = 0,
    required this.monthlyTargetIdr,
    this.deadline,
    this.status = 'active',
    this.emoji = '🎯',
    this.isDeleted = false,
    this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final String name;
  final int targetAmountIdr;
  final int currentAmountIdr;
  final int monthlyTargetIdr;
  final DateTime? deadline;

  /// `active` | `completed` | `paused`.
  final String status;
  final String emoji;
  final bool isDeleted;
  final DateTime? deletedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory SavingGoalModel.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data() ?? const {};
    final now = DateTime.now();
    return SavingGoalModel(
      id: doc.id,
      userId: (d['userId'] as String?) ?? '',
      name: (d['name'] as String?) ?? '',
      targetAmountIdr: intOf(d['targetAmountIdr']),
      currentAmountIdr: intOf(d['currentAmountIdr']),
      monthlyTargetIdr: intOf(d['monthlyTargetIdr']),
      deadline: dateOrNull(d['deadline']),
      status: (d['status'] as String?) ?? 'active',
      emoji: (d['emoji'] as String?) ?? '🎯',
      isDeleted: (d['isDeleted'] as bool?) ?? false,
      deletedAt: dateOrNull(d['deletedAt']),
      createdAt: dateOr(d['createdAt'], now),
      updatedAt: dateOr(d['updatedAt'], now),
    );
  }

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'name': name,
        'targetAmountIdr': targetAmountIdr,
        'currentAmountIdr': currentAmountIdr,
        'monthlyTargetIdr': monthlyTargetIdr,
        'deadline': tsOrNull(deadline),
        'status': status,
        'emoji': emoji,
        'isDeleted': isDeleted,
        'deletedAt': tsOrNull(deletedAt),
        'createdAt': ts(createdAt),
        'updatedAt': ts(updatedAt),
      };
}
