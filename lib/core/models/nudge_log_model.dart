import 'package:cloud_firestore/cloud_firestore.dart';

import 'firestore_conv.dart';

/// A logged nudge (in-app banner). Lives at `users/{uid}/nudgeLog/{id}`.
class NudgeLogModel {
  const NudgeLogModel({
    required this.id,
    required this.userId,
    required this.nudgeType,
    this.payload,
    this.deliveredVia = 'in_app',
    this.isDismissed = false,
    this.dismissedAt,
    required this.sentAt,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String nudgeType;

  /// JSON string, e.g. `{"message": "...", "category_id": "..."}`.
  final String? payload;
  final String deliveredVia;
  final bool isDismissed;
  final DateTime? dismissedAt;
  final DateTime sentAt;
  final DateTime createdAt;

  factory NudgeLogModel.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final d = doc.data() ?? const {};
    final sent = dateOr(d['sentAt'], DateTime.now());
    return NudgeLogModel(
      id: doc.id,
      userId: (d['userId'] as String?) ?? '',
      nudgeType: (d['nudgeType'] as String?) ?? '',
      payload: d['payload'] as String?,
      deliveredVia: (d['deliveredVia'] as String?) ?? 'in_app',
      isDismissed: (d['isDismissed'] as bool?) ?? false,
      dismissedAt: dateOrNull(d['dismissedAt']),
      sentAt: sent,
      createdAt: dateOr(d['createdAt'], sent),
    );
  }

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'nudgeType': nudgeType,
        'payload': payload,
        'deliveredVia': deliveredVia,
        'isDismissed': isDismissed,
        'dismissedAt': tsOrNull(dismissedAt),
        'sentAt': ts(sentAt),
        'createdAt': ts(createdAt),
      };
}
