import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/models/eisenhower.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../domain/task_item.dart';
import '../providers/task_providers.dart';

class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(filteredTasksProvider);
    final filter = ref.watch(taskFilterStateProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Tasks')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateTaskDialog(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Add task'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Column(
              children: [
                TextField(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Search tasks',
                  ),
                  onChanged: (value) =>
                      ref.read(taskSearchProvider.notifier).setQuery(value),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: TaskFilter.values
                        .map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(item.name),
                              selected: filter == item,
                              onSelected: (_) => ref
                                  .read(taskFilterStateProvider.notifier)
                                  .setFilter(item),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
                if (filter == TaskFilter.quadrant)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Wrap(
                      spacing: 8,
                      children: EisenhowerQuadrant.values
                          .map(
                            (q) => FilterChip(
                              label: Text(q.label),
                              selected:
                                  ref.watch(selectedQuadrantProvider) == q,
                              onSelected: (_) => ref
                                  .read(selectedQuadrantProvider.notifier)
                                  .setQuadrant(q),
                            ),
                          )
                          .toList(),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: tasks.isEmpty
                ? const EmptyState(
                    title: 'No tasks found',
                    subtitle: 'Try changing your filter or create a new task.',
                  )
                : ReorderableListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                    itemCount: tasks.length,
                    onReorder: (oldIndex, newIndex) async {
                      final mutable = [...tasks];
                      if (newIndex > oldIndex) newIndex -= 1;
                      final item = mutable.removeAt(oldIndex);
                      mutable.insert(newIndex, item);
                      await ref.read(taskRepositoryProvider).reorder(mutable);
                      ref.invalidate(tasksProvider);
                      ref.invalidate(filteredTasksProvider);
                    },
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      return Card(
                        key: ValueKey(task.id),
                        child: CheckboxListTile(
                          value: task.status == TaskStatus.completed,
                          onChanged: (value) async {
                            await ref
                                .read(taskRepositoryProvider)
                                .toggleComplete(task.id, value ?? false);
                            ref.invalidate(tasksProvider);
                            ref.invalidate(filteredTasksProvider);
                          },
                          title: Text(task.title),
                          subtitle: Text(
                            '${task.description}\n${task.priority.label}${task.dueDate != null ? ' • ${DateFormat('MMM d, hh:mm a').format(task.dueDate!)}' : ''}',
                          ),
                          secondary: IconButton(
                            onPressed: () async {
                              await ref
                                  .read(taskRepositoryProvider)
                                  .delete(task.id);
                              ref.invalidate(tasksProvider);
                              ref.invalidate(filteredTasksProvider);
                            },
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _showCreateTaskDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    EisenhowerQuadrant selected = EisenhowerQuadrant.importantUrgent;

    final task = await showDialog<TaskItem>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            title: const Text('New task'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(labelText: 'Title'),
                  ),
                  TextField(
                    controller: descCtrl,
                    decoration: const InputDecoration(labelText: 'Description'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<EisenhowerQuadrant>(
                    initialValue: selected,
                    items: EisenhowerQuadrant.values
                        .map(
                          (q) =>
                              DropdownMenuItem(value: q, child: Text(q.label)),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => selected = v ?? selected),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  Navigator.pop(
                    context,
                    TaskItem(
                      id: const Uuid().v4(),
                      title: titleCtrl.text.trim(),
                      description: descCtrl.text.trim(),
                      dueDate: DateTime.now().add(const Duration(hours: 2)),
                      priority: selected,
                    ),
                  );
                },
                child: const Text('Create'),
              ),
            ],
          ),
        );
      },
    );

    if (task == null || task.title.isEmpty) return;
    await ref.read(taskRepositoryProvider).upsert(task);
    ref.invalidate(tasksProvider);
    ref.invalidate(filteredTasksProvider);
  }
}
