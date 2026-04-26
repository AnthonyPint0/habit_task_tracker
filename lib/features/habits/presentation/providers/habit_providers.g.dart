// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'habit_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$habitRepositoryHash() => r'c454b351987669d2123958e95e08474553977db2';

/// See also [habitRepository].
@ProviderFor(habitRepository)
final habitRepositoryProvider = Provider<HabitRepository>.internal(
  habitRepository,
  name: r'habitRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$habitRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef HabitRepositoryRef = ProviderRef<HabitRepository>;
String _$habitsHash() => r'5121a9e8d1116ca5b3127d22b148559d6fd839e3';

/// See also [habits].
@ProviderFor(habits)
final habitsProvider = AutoDisposeProvider<List<Habit>>.internal(
  habits,
  name: r'habitsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$habitsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef HabitsRef = AutoDisposeProviderRef<List<Habit>>;
String _$todayHabitProgressHash() =>
    r'37fcbf477cbed1a090911061143beecf278b053a';

/// See also [todayHabitProgress].
@ProviderFor(todayHabitProgress)
final todayHabitProgressProvider =
    AutoDisposeProvider<Map<String, int>>.internal(
      todayHabitProgress,
      name: r'todayHabitProgressProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$todayHabitProgressHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TodayHabitProgressRef = AutoDisposeProviderRef<Map<String, int>>;
String _$totalWeeklyXpHash() => r'ba440701f912fa0a8c27fd8420c9134ed6404c55';

/// See also [totalWeeklyXp].
@ProviderFor(totalWeeklyXp)
final totalWeeklyXpProvider = AutoDisposeProvider<int>.internal(
  totalWeeklyXp,
  name: r'totalWeeklyXpProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$totalWeeklyXpHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TotalWeeklyXpRef = AutoDisposeProviderRef<int>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
