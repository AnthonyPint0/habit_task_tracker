import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../../../core/models/eisenhower.dart';
import '../../../core/storage/hive_service.dart';
import '../domain/task_item.dart';

class TaskRepository {
  TaskRepository(this._box);

  final Box<TaskItem> _box;

  List<TaskItem> allTasks() =>
      _box.values.toList()..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

  Future<void> upsert(TaskItem task) async {
    await _box.put(task.id, task);
  }

  Future<void> toggleComplete(String id, bool completed) async {
    final task = _box.get(id);
    if (task == null) return;

    await _box.put(
      id,
      task.copyWith(
        status: completed ? TaskStatus.completed : TaskStatus.pending,
      ),
    );
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  Future<void> reorder(List<TaskItem> ordered) async {
    final updated = <String, TaskItem>{};
    for (var i = 0; i < ordered.length; i++) {
      updated[ordered[i].id] = ordered[i].copyWith(sortOrder: i);
    }
    await _box.putAll(updated);
  }

  Future<void> seedDemoDataIfEmpty() async {
    if (_box.isNotEmpty) return;
    final now = DateTime.now();
    final first = TaskItem(
      id: const Uuid().v4(),
      title: 'Solve practice problems 12.3 - 12.9',
      description: 'Textbook page 284',
      dueDate: now.add(const Duration(hours: 4)),
      priority: EisenhowerQuadrant.importantUrgent,
      tags: const ['Study'],
      sortOrder: 0,
    );
    final second = TaskItem(
      id: const Uuid().v4(),
      title: 'Study break - meditation',
      description: '30 minutes of guided breathing',
      dueDate: now.add(const Duration(hours: 6)),
      priority: EisenhowerQuadrant.importantNotUrgent,
      tags: const ['Wellness'],
      sortOrder: 1,
    );

    await _box.putAll({first.id: first, second.id: second});
  }
}

TaskRepository createTaskRepository() {
  return TaskRepository(Hive.box<TaskItem>(HiveService.tasksBox));
}
