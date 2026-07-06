import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift/drift.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../database/app_database.dart';
import '../enums/sync_status.dart';

/// shared_preferences key for the last successful sync timestamp (ISO 8601).
const kLastSyncedAtKey = 'last_synced_at';

/// Flushes local Drift changes to Supabase (offline-first sync).
///
/// Responsibilities:
/// - Pull canonical categories from Supabase so local `category_id`s match the
///   server (otherwise transaction inserts hit a foreign-key error).
/// - Push pending transactions (`sync_status = pending`) and best-effort upsert
///   goals + contributions.
/// - Re-flush on connectivity restore, with exponential backoff on failure.
///
/// Network I/O is async (non-blocking); a dedicated isolate is unnecessary for
/// this volume of data.
class SyncService {
  SyncService(this._db, this._client);

  final AppDatabase _db;
  final SupabaseClient _client;

  StreamSubscription<List<ConnectivityResult>>? _connSub;
  bool _flushing = false;
  int _backoffSeconds = 1;
  bool _categoriesPulled = false;
  bool _profilePulled = false;

  String? get _userId => _client.auth.currentUser?.id;

  /// Begin watching connectivity and run an initial sync.
  void start() {
    _connSub ??= Connectivity().onConnectivityChanged.listen((results) {
      final online = results.any((r) => r != ConnectivityResult.none);
      if (online) flush();
    });
    flush();
  }

  void dispose() {
    _connSub?.cancel();
    _connSub = null;
  }

  /// Hard-delete transactions stuck in `conflict` (e.g. legacy rows pointing at
  /// categories that no longer exist server-side). They never synced, so no
  /// server tombstone is needed.
  Future<void> clearFailed() {
    return (_db.delete(_db.transactionsTable)
      ..where((t) => t.syncStatus.equals(SyncStatus.conflict.name))).go();
  }

  /// Move conflicts back to pending and try again (for transient failures).
  Future<void> retryFailed() async {
    await (_db.update(_db.transactionsTable)
      ..where((t) => t.syncStatus.equals(SyncStatus.conflict.name))).write(
      TransactionsTableCompanion(syncStatus: Value(SyncStatus.pending.name)),
    );
    await flush();
  }

  /// Pull + push everything once. Safe to call repeatedly; guarded re-entrancy.
  Future<void> flush() async {
    final userId = _userId;
    if (_flushing || userId == null) return;
    _flushing = true;
    try {
      await _pullCategories(userId);
      await _pullProfile(userId);
      await _pushTransactions();
      await _pushGoals(userId);
      await _pushContributions(userId);
      _backoffSeconds = 1; // success → reset backoff
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(kLastSyncedAtKey, DateTime.now().toIso8601String());
    } on _NetworkInterrupt {
      _scheduleRetry();
    } finally {
      _flushing = false;
    }
  }

  // --- Pull reference data (categories) ----------------------------------

  Future<void> _pullCategories(String userId) async {
    if (_categoriesPulled) return;
    final List<dynamic> rows;
    try {
      rows = await _client.from('categories').select();
    } catch (_) {
      throw const _NetworkInterrupt();
    }

    final now = DateTime.now();
    await _db.transaction(() async {
      // Replace any locally-seeded system categories (which used placeholder
      // ids) with the server's canonical rows. User categories are preserved.
      await (_db.delete(_db.categoriesTable)
        ..where((c) => c.isSystem.equals(true))).go();
      await _db.batch((b) {
        for (final r in rows.cast<Map<String, dynamic>>()) {
          b.insert(
            _db.categoriesTable,
            CategoriesTableCompanion.insert(
              id: r['id'] as String,
              userId: Value(r['user_id'] as String?),
              name: r['name'] as String,
              icon: Value((r['icon'] as String?) ?? '📦'),
              colorHex: Value((r['color_hex'] as String?) ?? '#888780'),
              monthlyBudgetIdr: Value(r['monthly_budget_idr'] as int?),
              sortOrder: Value((r['sort_order'] as int?) ?? 0),
              isSystem: Value((r['is_system'] as bool?) ?? false),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
            mode: InsertMode.insertOrReplace,
          );
        }
      });
    });
    _categoriesPulled = true;
  }

  Future<void> _pullProfile(String userId) async {
    if (_profilePulled) return;
    final Map<String, dynamic>? row;
    try {
      row =
          await _client
              .from('user_profiles')
              .select()
              .eq('id', userId)
              .maybeSingle();
    } catch (_) {
      throw const _NetworkInterrupt();
    }
    if (row == null) {
      _profilePulled = true;
      return;
    }
    final now = DateTime.now();
    await _db
        .into(_db.userProfilesTable)
        .insertOnConflictUpdate(
          UserProfilesTableCompanion.insert(
            id: row['id'] as String,
            displayName: Value(row['display_name'] as String?),
            paydayDay: Value((row['payday_day'] as int?) ?? 1),
            dailyFloorIdr: Value((row['daily_floor_idr'] as int?) ?? 50000),
            monthlyIncomeIdr: Value((row['monthly_income_idr'] as int?) ?? 0),
            currencyLocale: Value(
              (row['currency_locale'] as String?) ?? 'id_ID',
            ),
            timezone: Value((row['timezone'] as String?) ?? 'Asia/Jakarta'),
            fcmToken: Value(row['fcm_token'] as String?),
            onboardingDone: Value((row['onboarding_done'] as bool?) ?? false),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
    _profilePulled = true;
  }

  // --- Push transactions --------------------------------------------------

  Future<void> _pushTransactions() async {
    final pending =
        await (_db.select(_db.transactionsTable)
          ..where((t) => t.syncStatus.equals(SyncStatus.pending.name))).get();

    for (final txn in pending) {
      try {
        await _client.from('transactions').upsert(_transactionRow(txn));
        await _setStatus(txn.id, SyncStatus.synced);
      } on PostgrestException {
        // 4xx (validation / RLS / FK) — won't fix on retry; flag conflict.
        await _setStatus(txn.id, SyncStatus.conflict);
      } catch (_) {
        throw const _NetworkInterrupt();
      }
    }
  }

  // --- Push user data (goals + contributions) -----------------------------

  Future<void> _pushGoals(String userId) async {
    final goals =
        await (_db.select(_db.savingGoalsTable)
          ..where((g) => g.userId.equals(userId))).get();
    if (goals.isEmpty) return;
    try {
      await _client.from('saving_goals').upsert(goals.map(_goalRow).toList());
    } on PostgrestException {
      // Skip — surfaced via advisors/logs; don't block transaction sync.
    } catch (_) {
      throw const _NetworkInterrupt();
    }
  }

  Future<void> _pushContributions(String userId) async {
    final contribs =
        await (_db.select(_db.goalContributionsTable)
          ..where((c) => c.userId.equals(userId))).get();
    if (contribs.isEmpty) return;
    try {
      await _client
          .from('goal_contributions')
          .upsert(contribs.map(_contributionRow).toList());
    } on PostgrestException {
      // Ignore — see above.
    } catch (_) {
      throw const _NetworkInterrupt();
    }
  }

  // --- Helpers ------------------------------------------------------------

  Future<void> _setStatus(String id, SyncStatus status) {
    return (_db.update(_db.transactionsTable)..where(
      (t) => t.id.equals(id),
    )).write(TransactionsTableCompanion(syncStatus: Value(status.name)));
  }

  void _scheduleRetry() {
    final delay = _backoffSeconds;
    _backoffSeconds = (_backoffSeconds * 2).clamp(1, 60);
    Future.delayed(Duration(seconds: delay), flush);
  }

  static String _date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  Map<String, dynamic> _transactionRow(TransactionsTableData t) => {
    'id': t.id,
    'user_id': t.userId,
    'amount_idr': t.amountIdr,
    'type': t.type,
    'category_id': t.categoryId,
    'note': t.note,
    'transaction_date': _date(t.transactionDate),
    'is_recurring': t.isRecurring,
    'recurring_template_id': t.recurringTemplateId,
    'created_at': t.createdAt.toUtc().toIso8601String(),
    'updated_at': t.updatedAt.toUtc().toIso8601String(),
    'deleted_at': t.deletedAt?.toUtc().toIso8601String(),
  };

  Map<String, dynamic> _goalRow(SavingGoalsTableData g) => {
    'id': g.id,
    'user_id': g.userId,
    'name': g.name,
    'target_amount_idr': g.targetAmountIdr,
    'current_amount_idr': g.currentAmountIdr,
    'monthly_target_idr': g.monthlyTargetIdr,
    'deadline': g.deadline == null ? null : _date(g.deadline!),
    'status': g.status,
    'emoji': g.emoji,
    'created_at': g.createdAt.toUtc().toIso8601String(),
    'updated_at': g.updatedAt.toUtc().toIso8601String(),
    'deleted_at': g.deletedAt?.toUtc().toIso8601String(),
  };

  Map<String, dynamic> _contributionRow(GoalContributionsTableData c) => {
    'id': c.id,
    'goal_id': c.goalId,
    'user_id': c.userId,
    'amount_idr': c.amountIdr,
    'contributed_at': _date(c.contributedAt),
    'note': c.note,
    'created_at': c.createdAt.toUtc().toIso8601String(),
  };
}

/// Thrown internally to signal a transient network failure (→ retry).
class _NetworkInterrupt implements Exception {
  const _NetworkInterrupt();
}
