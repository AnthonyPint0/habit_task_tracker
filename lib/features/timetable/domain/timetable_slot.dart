import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import '../../../core/models/eisenhower.dart';

class TimetableSlot {
  TimetableSlot({
    required this.id,
    required this.title,
    required this.description,
    required this.startTime,
    required this.endTime,
    required this.isRecurring,
    required this.daysOfWeek,
    this.specificDate,
    this.linkedTaskIds = const [],
    required this.quadrant,
    this.manualGradientStart,
    this.manualGradientEnd,
    this.reminderMinutesBefore,
  });

  final String id;
  final String title;
  final String description;
  final DateTime startTime;
  final DateTime endTime;
  final bool isRecurring;
  final List<int> daysOfWeek;
  final DateTime? specificDate;
  final List<String> linkedTaskIds;
  final EisenhowerQuadrant quadrant;
  final int? manualGradientStart;
  final int? manualGradientEnd;
  final int? reminderMinutesBefore;

  Color? get startColor =>
      manualGradientStart == null ? null : Color(manualGradientStart!);
  Color? get endColor =>
      manualGradientEnd == null ? null : Color(manualGradientEnd!);

  TimetableSlot copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? startTime,
    DateTime? endTime,
    bool? isRecurring,
    List<int>? daysOfWeek,
    DateTime? specificDate,
    List<String>? linkedTaskIds,
    EisenhowerQuadrant? quadrant,
    int? manualGradientStart,
    int? manualGradientEnd,
    int? reminderMinutesBefore,
  }) {
    return TimetableSlot(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      isRecurring: isRecurring ?? this.isRecurring,
      daysOfWeek: daysOfWeek ?? this.daysOfWeek,
      specificDate: specificDate ?? this.specificDate,
      linkedTaskIds: linkedTaskIds ?? this.linkedTaskIds,
      quadrant: quadrant ?? this.quadrant,
      manualGradientStart: manualGradientStart ?? this.manualGradientStart,
      manualGradientEnd: manualGradientEnd ?? this.manualGradientEnd,
      reminderMinutesBefore:
          reminderMinutesBefore ?? this.reminderMinutesBefore,
    );
  }
}

class TimetableSlotAdapter extends TypeAdapter<TimetableSlot> {
  @override
  final int typeId = 1;

  @override
  TimetableSlot read(BinaryReader reader) {
    return TimetableSlot(
      id: reader.readString(),
      title: reader.readString(),
      description: reader.readString(),
      startTime: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      endTime: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      isRecurring: reader.readBool(),
      daysOfWeek: (reader.readList()).cast<int>(),
      specificDate: reader.readBool()
          ? DateTime.fromMillisecondsSinceEpoch(reader.readInt())
          : null,
      linkedTaskIds: (reader.readList()).cast<String>(),
      quadrant: EisenhowerQuadrant.values[reader.readInt()],
      manualGradientStart: reader.readBool() ? reader.readInt() : null,
      manualGradientEnd: reader.readBool() ? reader.readInt() : null,
      reminderMinutesBefore: reader.readBool() ? reader.readInt() : null,
    );
  }

  @override
  void write(BinaryWriter writer, TimetableSlot obj) {
    writer
      ..writeString(obj.id)
      ..writeString(obj.title)
      ..writeString(obj.description)
      ..writeInt(obj.startTime.millisecondsSinceEpoch)
      ..writeInt(obj.endTime.millisecondsSinceEpoch)
      ..writeBool(obj.isRecurring)
      ..writeList(obj.daysOfWeek)
      ..writeBool(obj.specificDate != null);

    if (obj.specificDate != null) {
      writer.writeInt(obj.specificDate!.millisecondsSinceEpoch);
    }

    writer
      ..writeList(obj.linkedTaskIds)
      ..writeInt(obj.quadrant.index)
      ..writeBool(obj.manualGradientStart != null);

    if (obj.manualGradientStart != null) {
      writer.writeInt(obj.manualGradientStart!);
    }

    writer.writeBool(obj.manualGradientEnd != null);
    if (obj.manualGradientEnd != null) {
      writer.writeInt(obj.manualGradientEnd!);
    }

    writer.writeBool(obj.reminderMinutesBefore != null);
    if (obj.reminderMinutesBefore != null) {
      writer.writeInt(obj.reminderMinutesBefore!);
    }
  }
}
