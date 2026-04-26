import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/models/eisenhower.dart';
import '../../../habits/presentation/providers/habit_providers.dart';
import '../../../tasks/domain/task_item.dart';
import '../../../tasks/presentation/providers/task_providers.dart';
import '../../../timetable/presentation/providers/timetable_providers.dart';

part 'analytics_provider.g.dart';

enum AnalyticsRange { daily, weekly, monthly, yearly }

class AnalyticsSummary {
  const AnalyticsSummary({
    required this.habitCompletionRate,
    required this.taskCompletionRate,
    required this.timetableAdherence,
    required this.quadrantCount,
    required this.bestHabit,
    required this.mostMissedHabit,
    required this.longestCurrentStreak,
    required this.tasksCompletedToday,
    required this.tasksCompletedThisWeek,
  });

  final double habitCompletionRate;
  final double taskCompletionRate;
  final double timetableAdherence;
  final Map<EisenhowerQuadrant, int> quadrantCount;
  final String bestHabit;
  final String mostMissedHabit;
  final int longestCurrentStreak;
  final int tasksCompletedToday;
  final int tasksCompletedThisWeek;
}

@Riverpod(keepAlive: true)
class AnalyticsRangeState extends _$AnalyticsRangeState {
  @override
  AnalyticsRange build() => AnalyticsRange.weekly;

  void setRange(AnalyticsRange range) => state = range;
}

@riverpod
AnalyticsSummary analyticsSummary(Ref ref) {
  final habits = ref.watch(habitsProvider);
  final progress = ref.watch(todayHabitProgressProvider);
  final tasks = ref.watch(tasksProvider);
  final slots = ref.watch(allSlotsProvider);

  final completedHabits = habits
      .where((h) => (progress[h.id] ?? 0) >= h.targetValue)
      .length;
  final habitRate = habits.isEmpty ? 0.0 : completedHabits / habits.length;

  final doneTasks = tasks.where((t) => t.status == TaskStatus.completed).length;
  final taskRate = tasks.isEmpty ? 0.0 : doneTasks / tasks.length;

  final linkedSlots = slots.where((s) => s.linkedTaskIds.isNotEmpty).length;
  final adherence = slots.isEmpty ? 0.0 : linkedSlots / slots.length;

  final quadrantCount = <EisenhowerQuadrant, int>{
    for (final q in EisenhowerQuadrant.values) q: 0,
  };
  for (final task in tasks) {
    quadrantCount[task.priority] = (quadrantCount[task.priority] ?? 0) + 1;
  }

  final sortedByStreak = [...habits]
    ..sort((a, b) => b.currentStreak.compareTo(a.currentStreak));
  final sortedByProgress = [...habits]
    ..sort((a, b) {
      final pa = (progress[a.id] ?? 0) / a.targetValue;
      final pb = (progress[b.id] ?? 0) / b.targetValue;
      return pb.compareTo(pa);
    });

  final now = DateTime.now();
  final weekStart = now.subtract(Duration(days: now.weekday - 1));

  return AnalyticsSummary(
    habitCompletionRate: habitRate,
    taskCompletionRate: taskRate,
    timetableAdherence: adherence,
    quadrantCount: quadrantCount,
    bestHabit: sortedByProgress.isEmpty ? 'None' : sortedByProgress.first.title,
    mostMissedHabit: sortedByProgress.isEmpty
        ? 'None'
        : sortedByProgress.last.title,
    longestCurrentStreak: sortedByStreak.isEmpty
        ? 0
        : sortedByStreak.first.currentStreak,
    tasksCompletedToday: tasks
        .where(
          (t) =>
              t.status == TaskStatus.completed &&
              t.dueDate != null &&
              t.dueDate!.year == now.year &&
              t.dueDate!.month == now.month &&
              t.dueDate!.day == now.day,
        )
        .length,
    tasksCompletedThisWeek: tasks
        .where(
          (t) =>
              t.status == TaskStatus.completed &&
              t.dueDate != null &&
              t.dueDate!.isAfter(weekStart),
        )
        .length,
  );
}
