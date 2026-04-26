import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../../features/gamification/domain/app_badge.dart';
import '../../features/habits/domain/habit.dart';
import '../../features/tasks/domain/task_item.dart';
import '../../features/timetable/domain/timetable_slot.dart';

class HiveService {
  static const settingsBox = 'settings_box';
  static const slotsBox = 'slots_box';
  static const habitsBox = 'habits_box';
  static const tasksBox = 'tasks_box';
  static const logsBox = 'logs_box';
  static const badgesBox = 'badges_box';

  static Future<void> init() async {
    if (kIsWeb) {
      await Hive.initFlutter();
    } else {
      final appDir = await getApplicationDocumentsDirectory();
      await Hive.initFlutter(appDir.path);
    }

    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(TimetableSlotAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(HabitAdapter());
    if (!Hive.isAdapterRegistered(3)) Hive.registerAdapter(TaskItemAdapter());
    if (!Hive.isAdapterRegistered(4)) Hive.registerAdapter(AppBadgeAdapter());

    await Future.wait([
      Hive.openBox<dynamic>(settingsBox),
      Hive.openBox<TimetableSlot>(slotsBox),
      Hive.openBox<Habit>(habitsBox),
      Hive.openBox<TaskItem>(tasksBox),
      Hive.openBox<Map>(logsBox),
      Hive.openBox<AppBadge>(badgesBox),
    ]);
  }
}
