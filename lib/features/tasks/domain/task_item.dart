import 'package:hive/hive.dart';

import '../../../core/models/eisenhower.dart';

enum TaskStatus { pending, inProgress, completed, cancelled }

class TaskItem {
  TaskItem({
    required this.id,
    required this.title,
    required this.description,
    this.dueDate,
    this.linkedHabitId,
    this.linkedSlotId,
    required this.priority,
    this.status = TaskStatus.pending,
    this.subtasks = const [],
    this.completedSubtasks = const [],
    this.tags = const [],
    this.sortOrder = 0,
  });

  final String id;
  final String title;
  final String description;
  final DateTime? dueDate;
  final String? linkedHabitId;
  final String? linkedSlotId;
  final EisenhowerQuadrant priority;
  final TaskStatus status;
  final List<String> subtasks;
  final List<int> completedSubtasks;
  final List<String> tags;
  final int sortOrder;

  TaskItem copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? dueDate,
    String? linkedHabitId,
    String? linkedSlotId,
    EisenhowerQuadrant? priority,
    TaskStatus? status,
    List<String>? subtasks,
    List<int>? completedSubtasks,
    List<String>? tags,
    int? sortOrder,
  }) {
    return TaskItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      linkedHabitId: linkedHabitId ?? this.linkedHabitId,
      linkedSlotId: linkedSlotId ?? this.linkedSlotId,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      subtasks: subtasks ?? this.subtasks,
      completedSubtasks: completedSubtasks ?? this.completedSubtasks,
      tags: tags ?? this.tags,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}

class TaskItemAdapter extends TypeAdapter<TaskItem> {
  @override
  final int typeId = 3;

  @override
  TaskItem read(BinaryReader reader) {
    return TaskItem(
      id: reader.readString(),
      title: reader.readString(),
      description: reader.readString(),
      dueDate: reader.readBool()
          ? DateTime.fromMillisecondsSinceEpoch(reader.readInt())
          : null,
      linkedHabitId: reader.readBool() ? reader.readString() : null,
      linkedSlotId: reader.readBool() ? reader.readString() : null,
      priority: EisenhowerQuadrant.values[reader.readInt()],
      status: TaskStatus.values[reader.readInt()],
      subtasks: (reader.readList()).cast<String>(),
      completedSubtasks: (reader.readList()).cast<int>(),
      tags: (reader.readList()).cast<String>(),
      sortOrder: reader.readInt(),
    );
  }

  @override
  void write(BinaryWriter writer, TaskItem obj) {
    writer
      ..writeString(obj.id)
      ..writeString(obj.title)
      ..writeString(obj.description)
      ..writeBool(obj.dueDate != null);

    if (obj.dueDate != null) {
      writer.writeInt(obj.dueDate!.millisecondsSinceEpoch);
    }

    writer.writeBool(obj.linkedHabitId != null);
    if (obj.linkedHabitId != null) {
      writer.writeString(obj.linkedHabitId!);
    }

    writer.writeBool(obj.linkedSlotId != null);
    if (obj.linkedSlotId != null) {
      writer.writeString(obj.linkedSlotId!);
    }

    writer
      ..writeInt(obj.priority.index)
      ..writeInt(obj.status.index)
      ..writeList(obj.subtasks)
      ..writeList(obj.completedSubtasks)
      ..writeList(obj.tags)
      ..writeInt(obj.sortOrder);
  }
}
