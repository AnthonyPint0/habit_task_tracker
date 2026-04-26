import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../../core/models/eisenhower.dart';
import '../../../core/storage/hive_service.dart';
import '../domain/habit.dart';

class HabitRepository {
  HabitRepository(this._habitBox, this._logBox);

  final Box<Habit> _habitBox;
  final Box<Map> _logBox;

  List<Habit> allHabits({bool includeArchived = false}) {
    final list = _habitBox.values.toList();
    if (!includeArchived) {
      return list.where((h) => !h.archived).toList();
    }
    return list;
  }

  int progressForToday(String habitId) {
    return (_logBox.get(
              _todayLogKey(habitId),
              defaultValue: {'value': 0},
            )?['value']
            as int?) ??
        0;
  }

  Future<void> upsert(Habit habit) async {
    await _habitBox.put(habit.id, habit);
  }

  Future<void> archive(String id) async {
    final habit = _habitBox.get(id);
    if (habit == null) return;
    await _habitBox.put(id, habit.copyWith(archived: true));
  }

  Future<void> delete(String id) async {
    await _habitBox.delete(id);
  }

  Future<void> logProgress(String habitId, int delta) async {
    final habit = _habitBox.get(habitId);
    if (habit == null) return;

    final current = progressForToday(habitId);
    final next = (current + delta).clamp(0, habit.targetValue * 5);
    await _logBox.put(_todayLogKey(habitId), {'value': next});

    if (next >= habit.targetValue) {
      await _markComplete(habit);
    }
  }

  Future<void> markComplete(String habitId) async {
    final habit = _habitBox.get(habitId);
    if (habit == null) return;
    await _logBox.put(_todayLogKey(habitId), {'value': habit.targetValue});
    await _markComplete(habit);
  }

  // Streaks rely on the previous completion day and optional grace-day tolerance.
  Future<void> _markComplete(Habit habit) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final last = habit.lastCompletedDate;
    var currentStreak = habit.currentStreak;

    if (last == null) {
      currentStreak = 1;
    } else {
      final lastDay = DateTime(last.year, last.month, last.day);
      final diff = today.difference(lastDay).inDays;
      if (diff == 0) {
        currentStreak = habit.currentStreak;
      } else if (diff == 1 || (habit.allowGraceDay && diff == 2)) {
        currentStreak = habit.currentStreak + 1;
      } else {
        currentStreak = 1;
      }
    }

    final updated = habit.copyWith(
      lastCompletedDate: today,
      currentStreak: currentStreak,
      longestStreak: currentStreak > habit.longestStreak
          ? currentStreak
          : habit.longestStreak,
      totalXp: habit.totalXp + 10,
    );
    await _habitBox.put(updated.id, updated);
  }

  Future<void> seedDemoDataIfEmpty() async {
    if (_habitBox.isNotEmpty) return;

    final first = Habit(
      id: const Uuid().v4(),
      title: 'Drink water',
      description: 'Stay hydrated across the day.',
      quadrant: EisenhowerQuadrant.importantNotUrgent,
      frequency: HabitFrequency.daily,
      targetValue: 8,
      unit: 'glasses',
      createdAt: DateTime.now(),
      colorValue: 0xFF6A5AE0,
      iconCodePoint: 0xe3ab,
    );

    final second = Habit(
      id: const Uuid().v4(),
      title: 'Read 30 min',
      description: 'Read any non-fiction material.',
      quadrant: EisenhowerQuadrant.importantNotUrgent,
      frequency: HabitFrequency.daily,
      targetValue: 30,
      unit: 'min',
      createdAt: DateTime.now(),
      colorValue: 0xFF17B26A,
      iconCodePoint: 0xe093,
    );

    await _habitBox.putAll({first.id: first, second.id: second});
  }

  String _todayLogKey(String habitId) {
    return '${habitId}_${DateFormat('yyyy-MM-dd').format(DateTime.now())}';
  }
}

HabitRepository createHabitRepository() {
  final habitBox = Hive.box<Habit>(HiveService.habitsBox);
  final logBox = Hive.box<Map>(HiveService.logsBox);
  return HabitRepository(habitBox, logBox);
}
