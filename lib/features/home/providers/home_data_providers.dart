import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../auth/providers/auth_provider.dart';
import '../../goals/data/goal_repository.dart';
import '../../transactions/data/category_repository.dart';
import '../../transactions/data/transaction_repository.dart';

part 'home_data_providers.g.dart';

// ---------------------------------------------------------------------------
// Identity
// ---------------------------------------------------------------------------

/// The signed-in user's id, or `null` when logged out.
@riverpod
String? currentUserId(Ref ref) => ref.watch(currentUserProvider)?.id;

// ---------------------------------------------------------------------------
// Repositories
// ---------------------------------------------------------------------------

@riverpod
CategoryRepository categoryRepository(Ref ref) =>
    CategoryRepository(ref.watch(appDatabaseProvider));

@riverpod
TransactionRepository transactionRepository(Ref ref) =>
    TransactionRepository(ref.watch(appDatabaseProvider));

@riverpod
GoalRepository goalRepository(Ref ref) =>
    GoalRepository(ref.watch(appDatabaseProvider));

// ---------------------------------------------------------------------------
// Seeding
// ---------------------------------------------------------------------------

/// Seeds the system categories once. Read by the home screen on first build.
@riverpod
Future<void> ensureCategoriesSeeded(Ref ref) {
  return ref.watch(categoryRepositoryProvider).ensureSeeded();
}

// ---------------------------------------------------------------------------
// Raw data streams (local Drift)
// ---------------------------------------------------------------------------

/// All active categories (system + user) for the signed-in user.
@riverpod
Stream<List<CategoriesTableData>> categories(Ref ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(const []);
  return ref.watch(categoryRepositoryProvider).watchAll(userId);
}

/// All of the current calendar month's transactions, newest first.
@riverpod
Stream<List<TransactionsTableData>> monthlyTransactions(Ref ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(const []);
  return ref
      .watch(transactionRepositoryProvider)
      .watchMonth(userId, DateTime.now());
}

/// The 5 most recent transactions across all dates.
@riverpod
Stream<List<TransactionsTableData>> recentTransactions(Ref ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(const []);
  return ref.watch(transactionRepositoryProvider).watchRecent(userId, limit: 5);
}

/// Active saving goals (used to reserve money from the daily budget).
@riverpod
Stream<List<SavingGoalsTableData>> activeSavingGoals(Ref ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(const []);
  return ref.watch(goalRepositoryProvider).watchActiveGoals(userId);
}
