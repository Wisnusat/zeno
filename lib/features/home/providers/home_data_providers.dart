import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/firestore/firestore_provider.dart';
import '../../../core/models/models.dart';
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
String? currentUserId(Ref ref) => ref.watch(currentUserProvider)?.uid;

// ---------------------------------------------------------------------------
// Repositories
// ---------------------------------------------------------------------------

@riverpod
CategoryRepository categoryRepository(Ref ref) =>
    CategoryRepository(ref.watch(firestoreProvider));

@riverpod
TransactionRepository transactionRepository(Ref ref) =>
    TransactionRepository(ref.watch(firestoreProvider));

@riverpod
GoalRepository goalRepository(Ref ref) =>
    GoalRepository(ref.watch(firestoreProvider));

// ---------------------------------------------------------------------------
// Raw data streams (Firestore)
// ---------------------------------------------------------------------------

/// All active categories (system + user) for the signed-in user.
@riverpod
Stream<List<CategoryModel>> categories(Ref ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(const []);
  return ref.watch(categoryRepositoryProvider).watchAll(userId);
}

/// All of the current calendar month's transactions, newest first.
@riverpod
Stream<List<TransactionModel>> monthlyTransactions(Ref ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(const []);
  return ref
      .watch(transactionRepositoryProvider)
      .watchMonth(userId, DateTime.now());
}

/// The 5 most recent transactions across all dates.
@riverpod
Stream<List<TransactionModel>> recentTransactions(Ref ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(const []);
  return ref.watch(transactionRepositoryProvider).watchRecent(userId, limit: 5);
}

/// Active saving goals (used to reserve money from the daily budget).
@riverpod
Stream<List<SavingGoalModel>> activeSavingGoals(Ref ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(const []);
  return ref.watch(goalRepositoryProvider).watchActiveGoals(userId);
}
