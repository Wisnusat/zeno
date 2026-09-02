// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'affordability_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$savingsCapacityHash() => r'05d21540898375a18142eeda2e779392adb45c29';

/// Average monthly net (income − expense) over the last 3 months with data,
/// clamped ≥ 0. Drives the save-up plan.
///
/// Copied from [savingsCapacity].
@ProviderFor(savingsCapacity)
final savingsCapacityProvider = AutoDisposeProvider<int>.internal(
  savingsCapacity,
  name: r'savingsCapacityProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$savingsCapacityHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef SavingsCapacityRef = AutoDisposeProviderRef<int>;
String _$affordabilityHash() => r'd9e647f967667406259c6c19e692bf3e01721953';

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

/// Computes the verdict + save-up plan for a candidate [price].
///
/// Copied from [affordability].
@ProviderFor(affordability)
const affordabilityProvider = AffordabilityFamily();

/// Computes the verdict + save-up plan for a candidate [price].
///
/// Copied from [affordability].
class AffordabilityFamily extends Family<Affordability> {
  /// Computes the verdict + save-up plan for a candidate [price].
  ///
  /// Copied from [affordability].
  const AffordabilityFamily();

  /// Computes the verdict + save-up plan for a candidate [price].
  ///
  /// Copied from [affordability].
  AffordabilityProvider call(int price) {
    return AffordabilityProvider(price);
  }

  @override
  AffordabilityProvider getProviderOverride(
    covariant AffordabilityProvider provider,
  ) {
    return call(provider.price);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'affordabilityProvider';
}

/// Computes the verdict + save-up plan for a candidate [price].
///
/// Copied from [affordability].
class AffordabilityProvider extends AutoDisposeProvider<Affordability> {
  /// Computes the verdict + save-up plan for a candidate [price].
  ///
  /// Copied from [affordability].
  AffordabilityProvider(int price)
    : this._internal(
        (ref) => affordability(ref as AffordabilityRef, price),
        from: affordabilityProvider,
        name: r'affordabilityProvider',
        debugGetCreateSourceHash:
            const bool.fromEnvironment('dart.vm.product')
                ? null
                : _$affordabilityHash,
        dependencies: AffordabilityFamily._dependencies,
        allTransitiveDependencies:
            AffordabilityFamily._allTransitiveDependencies,
        price: price,
      );

  AffordabilityProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.price,
  }) : super.internal();

  final int price;

  @override
  Override overrideWith(
    Affordability Function(AffordabilityRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: AffordabilityProvider._internal(
        (ref) => create(ref as AffordabilityRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        price: price,
      ),
    );
  }

  @override
  AutoDisposeProviderElement<Affordability> createElement() {
    return _AffordabilityProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is AffordabilityProvider && other.price == price;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, price.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin AffordabilityRef on AutoDisposeProviderRef<Affordability> {
  /// The parameter `price` of this provider.
  int get price;
}

class _AffordabilityProviderElement
    extends AutoDisposeProviderElement<Affordability>
    with AffordabilityRef {
  _AffordabilityProviderElement(super.provider);

  @override
  int get price => (origin as AffordabilityProvider).price;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
