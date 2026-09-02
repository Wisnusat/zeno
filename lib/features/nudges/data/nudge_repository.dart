import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import '../../../core/firestore/collection_refs.dart';
import '../../../core/enums/nudge_type.dart';
import '../../../core/models/models.dart';

/// Access point for nudge logging + frequency-cap checks (Firestore).
class NudgeRepository {
  NudgeRepository(this._db);

  final FirebaseFirestore _db;
  static const _uuid = Uuid();

  Col _log(String userId) => nudgeLogRef(_db, userId);

  /// Undismissed in-app nudges from the last 30 days, newest first. Drives the
  /// home banner.
  Stream<List<NudgeLogModel>> watchActive(String userId) {
    final cutoff = DateTime.now().subtract(const Duration(days: 30));
    return _log(userId)
        .where('isDismissed', isEqualTo: false)
        .where('sentAt', isGreaterThan: Timestamp.fromDate(cutoff))
        .orderBy('sentAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map(NudgeLogModel.fromDoc).toList());
  }

  /// Log a nudge (in-app delivery).
  Future<void> log({
    required String userId,
    required NudgeType type,
    String? payload,
  }) {
    final now = DateTime.now();
    final model = NudgeLogModel(
      id: _uuid.v4(),
      userId: userId,
      nudgeType: type.name,
      payload: payload,
      sentAt: now,
      createdAt: now,
    );
    return _log(userId).doc(model.id).set(model.toMap());
  }

  /// Mark a nudge dismissed (won't re-show).
  Future<void> dismiss(String userId, String id) {
    return _log(userId).doc(id).update({
      'isDismissed': true,
      'dismissedAt': Timestamp.now(),
    });
  }

  /// Most recent nudge time for the user (any type).
  Future<DateTime?> lastSentAt(String userId) async {
    final snap = await _log(userId)
        .orderBy('sentAt', descending: true)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return NudgeLogModel.fromDoc(snap.docs.first).sentAt;
  }

  /// Count of nudges sent in the last 7 days.
  Future<int> weeklyCount(String userId) async {
    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    final snap = await _log(userId)
        .where('sentAt', isGreaterThan: Timestamp.fromDate(cutoff))
        .get();
    return snap.docs.length;
  }

  /// Whether a [type] nudge was already sent since [since] (used for the
  /// per-day / per-month caps). [categoryId] narrows the payload match.
  Future<bool> sentSince({
    required String userId,
    required NudgeType type,
    required DateTime since,
    String? categoryId,
  }) async {
    final snap = await _log(userId)
        .where('nudgeType', isEqualTo: type.name)
        .where('sentAt', isGreaterThan: Timestamp.fromDate(since))
        .get();
    final rows = snap.docs.map(NudgeLogModel.fromDoc);
    if (categoryId == null) return rows.isNotEmpty;
    return rows.any((r) => (r.payload ?? '').contains(categoryId));
  }
}
