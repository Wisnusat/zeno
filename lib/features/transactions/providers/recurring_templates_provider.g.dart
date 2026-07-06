// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recurring_templates_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$recurringTemplatesHash() =>
    r'70ce0fcb69a2e8c0c9506d792317706934d4dde8';

/// Active recurring templates for the signed-in user.
///
/// Copied from [recurringTemplates].
@ProviderFor(recurringTemplates)
final recurringTemplatesProvider =
    AutoDisposeStreamProvider<List<RecurringTemplatesTableData>>.internal(
      recurringTemplates,
      name: r'recurringTemplatesProvider',
      debugGetCreateSourceHash:
          const bool.fromEnvironment('dart.vm.product')
              ? null
              : _$recurringTemplatesHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef RecurringTemplatesRef =
    AutoDisposeStreamProviderRef<List<RecurringTemplatesTableData>>;
String _$recurringPromptHash() => r'ae303112398475bb039716e5757d00ce20eef500';

/// Decides whether to show the payday recurring-confirm sheet.
///
/// Prompts once per month, on or after the user's payday, when active templates
/// exist and we haven't already prompted this month.
///
/// Copied from [RecurringPrompt].
@ProviderFor(RecurringPrompt)
final recurringPromptProvider =
    AutoDisposeNotifierProvider<RecurringPrompt, bool>.internal(
      RecurringPrompt.new,
      name: r'recurringPromptProvider',
      debugGetCreateSourceHash:
          const bool.fromEnvironment('dart.vm.product')
              ? null
              : _$recurringPromptHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$RecurringPrompt = AutoDisposeNotifier<bool>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
