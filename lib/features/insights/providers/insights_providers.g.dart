// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'insights_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$monthTransactionsHash() => r'97f15e375274597dd0ac085d15b475316517437d';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

/// Transactions for an arbitrary [month] (family version of the home stream).
///
/// Copied from [monthTransactions].
@ProviderFor(monthTransactions)
const monthTransactionsProvider = MonthTransactionsFamily();

/// Transactions for an arbitrary [month] (family version of the home stream).
///
/// Copied from [monthTransactions].
class MonthTransactionsFamily
    extends Family<AsyncValue<List<TransactionsTableData>>> {
  /// Transactions for an arbitrary [month] (family version of the home stream).
  ///
  /// Copied from [monthTransactions].
  const MonthTransactionsFamily();

  /// Transactions for an arbitrary [month] (family version of the home stream).
  ///
  /// Copied from [monthTransactions].
  MonthTransactionsProvider call(DateTime month) {
    return MonthTransactionsProvider(month);
  }

  @override
  MonthTransactionsProvider getProviderOverride(
    covariant MonthTransactionsProvider provider,
  ) {
    return call(provider.month);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'monthTransactionsProvider';
}

/// Transactions for an arbitrary [month] (family version of the home stream).
///
/// Copied from [monthTransactions].
class MonthTransactionsProvider
    extends AutoDisposeStreamProvider<List<TransactionsTableData>> {
  /// Transactions for an arbitrary [month] (family version of the home stream).
  ///
  /// Copied from [monthTransactions].
  MonthTransactionsProvider(DateTime month)
    : this._internal(
        (ref) => monthTransactions(ref as MonthTransactionsRef, month),
        from: monthTransactionsProvider,
        name: r'monthTransactionsProvider',
        debugGetCreateSourceHash:
            const bool.fromEnvironment('dart.vm.product')
                ? null
                : _$monthTransactionsHash,
        dependencies: MonthTransactionsFamily._dependencies,
        allTransitiveDependencies:
            MonthTransactionsFamily._allTransitiveDependencies,
        month: month,
      );

  MonthTransactionsProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.month,
  }) : super.internal();

  final DateTime month;

  @override
  Override overrideWith(
    Stream<List<TransactionsTableData>> Function(MonthTransactionsRef provider)
    create,
  ) {
    return ProviderOverride(
      origin: this,
      override: MonthTransactionsProvider._internal(
        (ref) => create(ref as MonthTransactionsRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        month: month,
      ),
    );
  }

  @override
  AutoDisposeStreamProviderElement<List<TransactionsTableData>>
  createElement() {
    return _MonthTransactionsProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is MonthTransactionsProvider && other.month == month;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, month.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin MonthTransactionsRef
    on AutoDisposeStreamProviderRef<List<TransactionsTableData>> {
  /// The parameter `month` of this provider.
  DateTime get month;
}

class _MonthTransactionsProviderElement
    extends AutoDisposeStreamProviderElement<List<TransactionsTableData>>
    with MonthTransactionsRef {
  _MonthTransactionsProviderElement(super.provider);

  @override
  DateTime get month => (origin as MonthTransactionsProvider).month;
}

String _$firstTransactionMonthHash() =>
    r'ff5b80c2d33f78ddf2064019449ce1d31d3f8638';

/// The user's first transaction month (lower bound for the month selector).
///
/// Copied from [firstTransactionMonth].
@ProviderFor(firstTransactionMonth)
final firstTransactionMonthProvider =
    AutoDisposeFutureProvider<DateTime?>.internal(
      firstTransactionMonth,
      name: r'firstTransactionMonthProvider',
      debugGetCreateSourceHash:
          const bool.fromEnvironment('dart.vm.product')
              ? null
              : _$firstTransactionMonthHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef FirstTransactionMonthRef = AutoDisposeFutureProviderRef<DateTime?>;
String _$categoryBreakdownHash() => r'64ef65addfafac302100b9f86699e0e200fe7586';

/// Category breakdown + summary for [month], including month-over-month deltas.
///
/// Copied from [categoryBreakdown].
@ProviderFor(categoryBreakdown)
const categoryBreakdownProvider = CategoryBreakdownFamily();

/// Category breakdown + summary for [month], including month-over-month deltas.
///
/// Copied from [categoryBreakdown].
class CategoryBreakdownFamily extends Family<InsightsData> {
  /// Category breakdown + summary for [month], including month-over-month deltas.
  ///
  /// Copied from [categoryBreakdown].
  const CategoryBreakdownFamily();

  /// Category breakdown + summary for [month], including month-over-month deltas.
  ///
  /// Copied from [categoryBreakdown].
  CategoryBreakdownProvider call(DateTime month) {
    return CategoryBreakdownProvider(month);
  }

  @override
  CategoryBreakdownProvider getProviderOverride(
    covariant CategoryBreakdownProvider provider,
  ) {
    return call(provider.month);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'categoryBreakdownProvider';
}

/// Category breakdown + summary for [month], including month-over-month deltas.
///
/// Copied from [categoryBreakdown].
class CategoryBreakdownProvider extends AutoDisposeProvider<InsightsData> {
  /// Category breakdown + summary for [month], including month-over-month deltas.
  ///
  /// Copied from [categoryBreakdown].
  CategoryBreakdownProvider(DateTime month)
    : this._internal(
        (ref) => categoryBreakdown(ref as CategoryBreakdownRef, month),
        from: categoryBreakdownProvider,
        name: r'categoryBreakdownProvider',
        debugGetCreateSourceHash:
            const bool.fromEnvironment('dart.vm.product')
                ? null
                : _$categoryBreakdownHash,
        dependencies: CategoryBreakdownFamily._dependencies,
        allTransitiveDependencies:
            CategoryBreakdownFamily._allTransitiveDependencies,
        month: month,
      );

  CategoryBreakdownProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.month,
  }) : super.internal();

  final DateTime month;

  @override
  Override overrideWith(
    InsightsData Function(CategoryBreakdownRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: CategoryBreakdownProvider._internal(
        (ref) => create(ref as CategoryBreakdownRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        month: month,
      ),
    );
  }

  @override
  AutoDisposeProviderElement<InsightsData> createElement() {
    return _CategoryBreakdownProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is CategoryBreakdownProvider && other.month == month;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, month.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin CategoryBreakdownRef on AutoDisposeProviderRef<InsightsData> {
  /// The parameter `month` of this provider.
  DateTime get month;
}

class _CategoryBreakdownProviderElement
    extends AutoDisposeProviderElement<InsightsData>
    with CategoryBreakdownRef {
  _CategoryBreakdownProviderElement(super.provider);

  @override
  DateTime get month => (origin as CategoryBreakdownProvider).month;
}

String _$transactionsByCategoryHash() =>
    r'6cd36faf9b7981b373cc6772f0222000efab1397';

/// All transactions in [categoryId] for [month], newest first (drill-down).
///
/// Copied from [transactionsByCategory].
@ProviderFor(transactionsByCategory)
const transactionsByCategoryProvider = TransactionsByCategoryFamily();

/// All transactions in [categoryId] for [month], newest first (drill-down).
///
/// Copied from [transactionsByCategory].
class TransactionsByCategoryFamily extends Family<List<TransactionsTableData>> {
  /// All transactions in [categoryId] for [month], newest first (drill-down).
  ///
  /// Copied from [transactionsByCategory].
  const TransactionsByCategoryFamily();

  /// All transactions in [categoryId] for [month], newest first (drill-down).
  ///
  /// Copied from [transactionsByCategory].
  TransactionsByCategoryProvider call(DateTime month, String categoryId) {
    return TransactionsByCategoryProvider(month, categoryId);
  }

  @override
  TransactionsByCategoryProvider getProviderOverride(
    covariant TransactionsByCategoryProvider provider,
  ) {
    return call(provider.month, provider.categoryId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'transactionsByCategoryProvider';
}

/// All transactions in [categoryId] for [month], newest first (drill-down).
///
/// Copied from [transactionsByCategory].
class TransactionsByCategoryProvider
    extends AutoDisposeProvider<List<TransactionsTableData>> {
  /// All transactions in [categoryId] for [month], newest first (drill-down).
  ///
  /// Copied from [transactionsByCategory].
  TransactionsByCategoryProvider(DateTime month, String categoryId)
    : this._internal(
        (ref) => transactionsByCategory(
          ref as TransactionsByCategoryRef,
          month,
          categoryId,
        ),
        from: transactionsByCategoryProvider,
        name: r'transactionsByCategoryProvider',
        debugGetCreateSourceHash:
            const bool.fromEnvironment('dart.vm.product')
                ? null
                : _$transactionsByCategoryHash,
        dependencies: TransactionsByCategoryFamily._dependencies,
        allTransitiveDependencies:
            TransactionsByCategoryFamily._allTransitiveDependencies,
        month: month,
        categoryId: categoryId,
      );

  TransactionsByCategoryProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.month,
    required this.categoryId,
  }) : super.internal();

  final DateTime month;
  final String categoryId;

  @override
  Override overrideWith(
    List<TransactionsTableData> Function(TransactionsByCategoryRef provider)
    create,
  ) {
    return ProviderOverride(
      origin: this,
      override: TransactionsByCategoryProvider._internal(
        (ref) => create(ref as TransactionsByCategoryRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        month: month,
        categoryId: categoryId,
      ),
    );
  }

  @override
  AutoDisposeProviderElement<List<TransactionsTableData>> createElement() {
    return _TransactionsByCategoryProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is TransactionsByCategoryProvider &&
        other.month == month &&
        other.categoryId == categoryId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, month.hashCode);
    hash = _SystemHash.combine(hash, categoryId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin TransactionsByCategoryRef
    on AutoDisposeProviderRef<List<TransactionsTableData>> {
  /// The parameter `month` of this provider.
  DateTime get month;

  /// The parameter `categoryId` of this provider.
  String get categoryId;
}

class _TransactionsByCategoryProviderElement
    extends AutoDisposeProviderElement<List<TransactionsTableData>>
    with TransactionsByCategoryRef {
  _TransactionsByCategoryProviderElement(super.provider);

  @override
  DateTime get month => (origin as TransactionsByCategoryProvider).month;
  @override
  String get categoryId =>
      (origin as TransactionsByCategoryProvider).categoryId;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
