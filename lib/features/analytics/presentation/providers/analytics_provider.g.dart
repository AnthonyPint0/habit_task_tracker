// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analytics_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$analyticsSummaryHash() => r'bb09d6dbdf383f3c6877e9e0091830a96e02d96f';

/// See also [analyticsSummary].
@ProviderFor(analyticsSummary)
final analyticsSummaryProvider = AutoDisposeProvider<AnalyticsSummary>.internal(
  analyticsSummary,
  name: r'analyticsSummaryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$analyticsSummaryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef AnalyticsSummaryRef = AutoDisposeProviderRef<AnalyticsSummary>;
String _$analyticsRangeStateHash() =>
    r'b59d1099dfb785fc15f7f1a515af74e28b11d160';

/// See also [AnalyticsRangeState].
@ProviderFor(AnalyticsRangeState)
final analyticsRangeStateProvider =
    NotifierProvider<AnalyticsRangeState, AnalyticsRange>.internal(
      AnalyticsRangeState.new,
      name: r'analyticsRangeStateProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$analyticsRangeStateHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$AnalyticsRangeState = Notifier<AnalyticsRange>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
