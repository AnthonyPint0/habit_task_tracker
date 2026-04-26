import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/timetable_repository.dart';
import '../../domain/timetable_slot.dart';

part 'timetable_providers.g.dart';

@Riverpod(keepAlive: true)
TimetableRepository timetableRepository(Ref ref) => createTimetableRepository();

@riverpod
Stream<DateTime> wallClock(Ref ref) async* {
  while (true) {
    yield DateTime.now();
    await Future<void>.delayed(const Duration(seconds: 1));
  }
}

@riverpod
List<TimetableSlot> allSlots(Ref ref) {
  ref.watch(wallClockProvider);
  return ref.watch(timetableRepositoryProvider).allSlots();
}

@riverpod
TimetableSlot? activeSlot(Ref ref) {
  final now = ref.watch(wallClockProvider).valueOrNull ?? DateTime.now();
  return ref.watch(timetableRepositoryProvider).activeSlot(now);
}

@riverpod
List<TimetableSlot> upcomingSlots(Ref ref) {
  final now = ref.watch(wallClockProvider).valueOrNull ?? DateTime.now();
  return ref.watch(timetableRepositoryProvider).upcomingToday(now);
}
