import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../database/database_provider.dart';
import '../enums/sync_status.dart';
import 'sync_service.dart';

part 'sync_provider.g.dart';

/// The app-wide [SyncService]. Kept alive for the session.
@Riverpod(keepAlive: true)
SyncService syncService(Ref ref) {
  final service = SyncService(
    ref.watch(appDatabaseProvider),
    Supabase.instance.client,
  );
  ref.onDispose(service.dispose);
  return service;
}

/// Number of transactions still waiting to sync (`sync_status = pending`).
@riverpod
Stream<int> pendingSyncCount(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  return (db.select(db.transactionsTable)..where(
    (t) => t.syncStatus.equals(SyncStatus.pending.name),
  )).watch().map((rows) => rows.length);
}

/// Whether any transactions are in a conflict state.
@riverpod
Stream<int> conflictCount(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  return (db.select(db.transactionsTable)..where(
    (t) => t.syncStatus.equals(SyncStatus.conflict.name),
  )).watch().map((rows) => rows.length);
}

/// Timestamp of the last successful sync. Re-reads whenever a sync happens
/// (it depends on the pending count, which changes on every flush).
@riverpod
Future<DateTime?> lastSyncedAt(Ref ref) async {
  ref.watch(pendingSyncCountProvider);
  final prefs = await SharedPreferences.getInstance();
  final iso = prefs.getString(kLastSyncedAtKey);
  return iso == null ? null : DateTime.tryParse(iso);
}
