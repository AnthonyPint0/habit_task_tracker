import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/models/eisenhower.dart';
import '../../data/task_repository.dart';
import '../../domain/task_item.dart';

part 'task_providers.g.dart';

enum TaskFilter { today, upcoming, quadrant, linkedHabit, all }

@Riverpod(keepAlive: true)
TaskRepository taskRepository(Ref ref) => createTaskRepository();

@Riverpod(keepAlive: true)
class TaskSearch extends _$TaskSearch {
  @override
  String build() => '';

  void setQuery(String value) => state = value;
}

@Riverpod(keepAlive: true)
class TaskFilterState extends _$TaskFilterState {
  @override
  TaskFilter build() => TaskFilter.today;

  void setFilter(TaskFilter filter) => state = filter;
}

@Riverpod(keepAlive: true)
class SelectedQuadrant extends _$SelectedQuadrant {
  @override
  EisenhowerQuadrant? build() => null;

  void setQuadrant(EisenhowerQuadrant? q) => state = q;
}

@riverpod
List<TaskItem> tasks(Ref ref) {
  return ref.watch(taskRepositoryProvider).allTasks();
}

@riverpod
List<TaskItem> filteredTasks(Ref ref) {
  final tasks = ref.watch(tasksProvider);
  final filter = ref.watch(taskFilterStateProvider);
  final query = ref.watch(taskSearchProvider).toLowerCase().trim();
  final selectedQuadrant = ref.watch(selectedQuadrantProvider);
  final now = DateTime.now();

  final filtered = tasks.where((task) {
    final matchesQuery =
        query.isEmpty ||
        task.title.toLowerCase().contains(query) ||
        task.description.toLowerCase().contains(query) ||
        task.tags.any((tag) => tag.toLowerCase().contains(query));
    if (!matchesQuery) return false;

    switch (filter) {
      case TaskFilter.today:
        return task.dueDate != null &&
            task.dueDate!.year == now.year &&
            task.dueDate!.month == now.month &&
            task.dueDate!.day == now.day;
      case TaskFilter.upcoming:
        return task.dueDate != null && task.dueDate!.isAfter(now);
      case TaskFilter.quadrant:
        return selectedQuadrant == null || task.priority == selectedQuadrant;
      case TaskFilter.linkedHabit:
        return task.linkedHabitId != null;
      case TaskFilter.all:
        return true;
    }
  }).toList();

  filtered.sort((a, b) {
    if (a.status == TaskStatus.completed && b.status != TaskStatus.completed)
      return 1;
    if (a.status != TaskStatus.completed && b.status == TaskStatus.completed)
      return -1;
    return a.sortOrder.compareTo(b.sortOrder);
  });

  return filtered;
}
