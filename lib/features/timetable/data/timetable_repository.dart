import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../../../core/models/eisenhower.dart';
import '../../../core/storage/hive_service.dart';
import '../domain/timetable_slot.dart';

class TimetableRepository {
  TimetableRepository(this._box);

  final Box<TimetableSlot> _box;

  List<TimetableSlot> allSlots() =>
      _box.values.toList()..sort((a, b) => a.startTime.compareTo(b.startTime));

  Future<void> upsert(TimetableSlot slot) async {
    await _box.put(slot.id, slot);
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  Future<void> seedDemoDataIfEmpty() async {
    if (_box.isNotEmpty) return;

    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day, 9);
    final gymStart = DateTime(now.year, now.month, now.day, 14);
    final id1 = const Uuid().v4();
    final id2 = const Uuid().v4();

    await _box.putAll({
      id1: TimetableSlot(
        id: id1,
        title: 'Physics Lecture',
        description: 'Cover chapters 12-14. Focus on Faraday\'s law.',
        startTime: todayStart,
        endTime: todayStart.add(const Duration(hours: 2)),
        isRecurring: true,
        daysOfWeek: [
          DateTime.monday,
          DateTime.tuesday,
          DateTime.wednesday,
          DateTime.thursday,
          DateTime.friday,
        ],
        linkedTaskIds: const [],
        quadrant: EisenhowerQuadrant.importantUrgent,
        reminderMinutesBefore: 15,
      ),
      id2: TimetableSlot(
        id: id2,
        title: 'Gym Session',
        description: 'Upper body focus. Progressive overload.',
        startTime: gymStart,
        endTime: gymStart.add(const Duration(hours: 1, minutes: 30)),
        isRecurring: true,
        daysOfWeek: [DateTime.monday, DateTime.wednesday, DateTime.friday],
        linkedTaskIds: const [],
        quadrant: EisenhowerQuadrant.importantNotUrgent,
        reminderMinutesBefore: 20,
      ),
    });
  }

  TimetableSlot? activeSlot(DateTime now) {
    final matching = allSlots().where((slot) {
      if (slot.isRecurring) {
        if (!slot.daysOfWeek.contains(now.weekday)) return false;
      } else {
        final d = slot.specificDate;
        if (d == null ||
            d.year != now.year ||
            d.month != now.month ||
            d.day != now.day) {
          return false;
        }
      }

      final start = DateTime(
        now.year,
        now.month,
        now.day,
        slot.startTime.hour,
        slot.startTime.minute,
      );
      final end = DateTime(
        now.year,
        now.month,
        now.day,
        slot.endTime.hour,
        slot.endTime.minute,
      );
      return now.isAfter(start) && now.isBefore(end);
    }).toList();

    if (matching.isEmpty) return null;
    matching.sort(
      (a, b) =>
          _priorityWeight(b.quadrant).compareTo(_priorityWeight(a.quadrant)),
    );
    return matching.first;
  }

  List<TimetableSlot> upcomingToday(DateTime now) {
    return allSlots().where((slot) {
      if (slot.isRecurring && !slot.daysOfWeek.contains(now.weekday)) {
        return false;
      }
      if (!slot.isRecurring) {
        final d = slot.specificDate;
        if (d == null ||
            d.year != now.year ||
            d.month != now.month ||
            d.day != now.day) {
          return false;
        }
      }

      final start = DateTime(
        now.year,
        now.month,
        now.day,
        slot.startTime.hour,
        slot.startTime.minute,
      );
      return start.isAfter(now);
    }).toList()..sort((a, b) => a.startTime.compareTo(b.startTime));
  }

  int _priorityWeight(EisenhowerQuadrant q) {
    switch (q) {
      case EisenhowerQuadrant.importantUrgent:
        return 4;
      case EisenhowerQuadrant.importantNotUrgent:
        return 3;
      case EisenhowerQuadrant.notImportantUrgent:
        return 2;
      case EisenhowerQuadrant.notImportantNotUrgent:
        return 1;
    }
  }
}

TimetableRepository createTimetableRepository() {
  final box = Hive.box<TimetableSlot>(HiveService.slotsBox);
  return TimetableRepository(box);
}
