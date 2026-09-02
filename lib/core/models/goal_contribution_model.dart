import 'package:cloud_firestore/cloud_firestore.dart';

import 'firestore_conv.dart';

/// A deposit toward a saving goal. Lives at
/// `users/{uid}/goalContributions/{id}` with a `goalId` field.
class GoalContributionModel {
  const GoalContributionModel({
    required this.id,
    required this.userId,
    required this.goalId,
    required this.amountIdr,
    required this.contributedAt,
    this.note,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String goalId;
  final int amountIdr;
  final DateTime contributedAt;
  final String? note;
  final DateTime createdAt;

  factory GoalContributionModel.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data() ?? const {};
    final now = DateTime.now();
    return GoalContributionModel(
      id: doc.id,
      userId: (d['userId'] as String?) ?? '',
      goalId: (d['goalId'] as String?) ?? '',
      amountIdr: intOf(d['amountIdr']),
      contributedAt: dateOr(d['contributedAt'], now),
      note: d['note'] as String?,
      createdAt: dateOr(d['createdAt'], now),
    );
  }

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'goalId': goalId,
        'amountIdr': amountIdr,
        'contributedAt': ts(contributedAt),
        'note': note,
        'createdAt': ts(createdAt),
      };
}
