// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'badge_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$badgeRepositoryHash() => r'c00fb5b792a0aff6f14994f0c099ee95a2edfb82';

/// See also [badgeRepository].
@ProviderFor(badgeRepository)
final badgeRepositoryProvider = Provider<BadgeRepository>.internal(
  badgeRepository,
  name: r'badgeRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$badgeRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef BadgeRepositoryRef = ProviderRef<BadgeRepository>;
String _$badgesHash() => r'45f5bf32851ae03d8729aa63333ae67da2479b08';

/// See also [badges].
@ProviderFor(badges)
final badgesProvider = AutoDisposeProvider<List<AppBadge>>.internal(
  badges,
  name: r'badgesProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$badgesHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef BadgesRef = AutoDisposeProviderRef<List<AppBadge>>;
String _$totalXpHash() => r'6d7f97b74ba6ea77a1ba97acfbb84ad5f644dd1e';

/// See also [totalXp].
@ProviderFor(totalXp)
final totalXpProvider = AutoDisposeProvider<int>.internal(
  totalXp,
  name: r'totalXpProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$totalXpHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TotalXpRef = AutoDisposeProviderRef<int>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
