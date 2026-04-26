import 'package:hive/hive.dart';

import '../../../core/models/eisenhower.dart';

enum HabitFrequency { daily, weekly, customDays }

class Habit {
  Habit({
    required this.id,
    required this.title,
    required this.description,
    required this.quadrant,
    required this.frequency,
    required this.targetValue,
    required this.unit,
    this.customDays = const [],
    this.reminderHour,
    this.reminderMinute,
    this.colorValue,
    this.iconCodePoint,
    required this.createdAt,
    this.archived = false,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.allowGraceDay = true,
    this.totalXp = 0,
    this.lastCompletedDate,
  });

  final String id;
  final String title;
  final String description;
  final EisenhowerQuadrant quadrant;
  final HabitFrequency frequency;
  final int targetValue;
  final String unit;
  final List<int> customDays;
  final int? reminderHour;
  final int? reminderMinute;
  final int? colorValue;
  final int? iconCodePoint;
  final DateTime createdAt;
  final bool archived;
  final int currentStreak;
  final int longestStreak;
  final bool allowGraceDay;
  final int totalXp;
  final DateTime? lastCompletedDate;

  Habit copyWith({
    String? id,
    String? title,
    String? description,
    EisenhowerQuadrant? quadrant,
    HabitFrequency? frequency,
    int? targetValue,
    String? unit,
    List<int>? customDays,
    int? reminderHour,
    int? reminderMinute,
    int? colorValue,
    int? iconCodePoint,
    DateTime? createdAt,
    bool? archived,
    int? currentStreak,
    int? longestStreak,
    bool? allowGraceDay,
    int? totalXp,
    DateTime? lastCompletedDate,
  }) {
    return Habit(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      quadrant: quadrant ?? this.quadrant,
      frequency: frequency ?? this.frequency,
      targetValue: targetValue ?? this.targetValue,
      unit: unit ?? this.unit,
      customDays: customDays ?? this.customDays,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      colorValue: colorValue ?? this.colorValue,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      createdAt: createdAt ?? this.createdAt,
      archived: archived ?? this.archived,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      allowGraceDay: allowGraceDay ?? this.allowGraceDay,
      totalXp: totalXp ?? this.totalXp,
      lastCompletedDate: lastCompletedDate ?? this.lastCompletedDate,
    );
  }
}

class HabitAdapter extends TypeAdapter<Habit> {
  @override
  final int typeId = 2;

  @override
  Habit read(BinaryReader reader) {
    return Habit(
      id: reader.readString(),
      title: reader.readString(),
      description: reader.readString(),
      quadrant: EisenhowerQuadrant.values[reader.readInt()],
      frequency: HabitFrequency.values[reader.readInt()],
      targetValue: reader.readInt(),
      unit: reader.readString(),
      customDays: (reader.readList()).cast<int>(),
      reminderHour: reader.readBool() ? reader.readInt() : null,
      reminderMinute: reader.readBool() ? reader.readInt() : null,
      colorValue: reader.readBool() ? reader.readInt() : null,
      iconCodePoint: reader.readBool() ? reader.readInt() : null,
      createdAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      archived: reader.readBool(),
      currentStreak: reader.readInt(),
      longestStreak: reader.readInt(),
      allowGraceDay: reader.readBool(),
      totalXp: reader.readInt(),
      lastCompletedDate: reader.readBool()
          ? DateTime.fromMillisecondsSinceEpoch(reader.readInt())
          : null,
    );
  }

  @override
  void write(BinaryWriter writer, Habit obj) {
    writer
      ..writeString(obj.id)
      ..writeString(obj.title)
      ..writeString(obj.description)
      ..writeInt(obj.quadrant.index)
      ..writeInt(obj.frequency.index)
      ..writeInt(obj.targetValue)
      ..writeString(obj.unit)
      ..writeList(obj.customDays)
      ..writeBool(obj.reminderHour != null);

    if (obj.reminderHour != null) {
      writer.writeInt(obj.reminderHour!);
    }

    writer.writeBool(obj.reminderMinute != null);
    if (obj.reminderMinute != null) {
      writer.writeInt(obj.reminderMinute!);
    }

    writer.writeBool(obj.colorValue != null);
    if (obj.colorValue != null) {
      writer.writeInt(obj.colorValue!);
    }

    writer.writeBool(obj.iconCodePoint != null);
    if (obj.iconCodePoint != null) {
      writer.writeInt(obj.iconCodePoint!);
    }

    writer
      ..writeInt(obj.createdAt.millisecondsSinceEpoch)
      ..writeBool(obj.archived)
      ..writeInt(obj.currentStreak)
      ..writeInt(obj.longestStreak)
      ..writeBool(obj.allowGraceDay)
      ..writeInt(obj.totalXp)
      ..writeBool(obj.lastCompletedDate != null);

    if (obj.lastCompletedDate != null) {
      writer.writeInt(obj.lastCompletedDate!.millisecondsSinceEpoch);
    }
  }
}
