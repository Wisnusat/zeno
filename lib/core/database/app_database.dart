import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'tables/categories_table.dart';
import 'tables/transactions_table.dart';
import 'tables/recurring_templates_table.dart';
import 'tables/saving_goals_table.dart';
import 'tables/goal_contributions_table.dart';
import 'tables/nudge_log_table.dart';
import 'tables/user_profiles_table.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [
  CategoriesTable,
  TransactionsTable,
  RecurringTemplatesTable,
  SavingGoalsTable,
  GoalContributionsTable,
  NudgeLogTable,
  UserProfilesTable,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'zeno_database',
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
      ),
    );
  }
}
