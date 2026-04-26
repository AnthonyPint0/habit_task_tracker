// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'timetable_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$timetableRepositoryHash() =>
    r'98007d6fd02c6cadaa1435e5591e6c47f7a4926a';

/// See also [timetableRepository].
@ProviderFor(timetableRepository)
final timetableRepositoryProvider = Provider<TimetableRepository>.internal(
  timetableRepository,
  name: r'timetableRepositoryProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$timetableRepositoryHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TimetableRepositoryRef = ProviderRef<TimetableRepository>;
String _$wallClockHash() => r'ad4188574d1d8404952b5563c336b7ede59f39e4';

/// See also [wallClock].
@ProviderFor(wallClock)
final wallClockProvider = AutoDisposeStreamProvider<DateTime>.internal(
  wallClock,
  name: r'wallClockProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$wallClockHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef WallClockRef = AutoDisposeStreamProviderRef<DateTime>;
String _$allSlotsHash() => r'2d3f8285ec4b588c912360eb3064e1ec0729f122';

/// See also [allSlots].
@ProviderFor(allSlots)
final allSlotsProvider = AutoDisposeProvider<List<TimetableSlot>>.internal(
  allSlots,
  name: r'allSlotsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$allSlotsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef AllSlotsRef = AutoDisposeProviderRef<List<TimetableSlot>>;
String _$activeSlotHash() => r'aa53438cb805bfc0d35f9a006ea6c40e75be874c';

/// See also [activeSlot].
@ProviderFor(activeSlot)
final activeSlotProvider = AutoDisposeProvider<TimetableSlot?>.internal(
  activeSlot,
  name: r'activeSlotProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$activeSlotHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef ActiveSlotRef = AutoDisposeProviderRef<TimetableSlot?>;
String _$upcomingSlotsHash() => r'394e315a4fcf048b7df287731736eb532d04eed4';

/// See also [upcomingSlots].
@ProviderFor(upcomingSlots)
final upcomingSlotsProvider = AutoDisposeProvider<List<TimetableSlot>>.internal(
  upcomingSlots,
  name: r'upcomingSlotsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$upcomingSlotsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef UpcomingSlotsRef = AutoDisposeProviderRef<List<TimetableSlot>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
