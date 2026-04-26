import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/habit_repository.dart';
import '../../domain/habit.dart';

part 'habit_providers.g.dart';

@Riverpod(keepAlive: true)
HabitRepository habitRepository(Ref ref) => createHabitRepository();

@riverpod
List<Habit> habits(Ref ref) {
  return ref.watch(habitRepositoryProvider).allHabits();
}

@riverpod
Map<String, int> todayHabitProgress(Ref ref) {
  final repo = ref.watch(habitRepositoryProvider);
  final habits = ref.watch(habitsProvider);
  return {
    for (final habit in habits) habit.id: repo.progressForToday(habit.id),
  };
}

@riverpod
int totalWeeklyXp(Ref ref) {
  final habits = ref.watch(habitsProvider);
  return habits.fold<int>(0, (sum, habit) => sum + habit.totalXp);
}
