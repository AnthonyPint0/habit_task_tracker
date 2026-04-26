import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/models/eisenhower.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../domain/habit.dart';
import '../providers/habit_providers.dart';

class HabitsScreen extends ConsumerWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habits = ref.watch(habitsProvider);
    final progress = ref.watch(todayHabitProgressProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Habits')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateHabitDialog(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Add habit'),
      ),
      body: habits.isEmpty
          ? const EmptyState(
              title: 'No habits yet',
              subtitle: 'Create a habit and start your first streak.',
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
              itemCount: habits.length,
              itemBuilder: (context, index) {
                final habit = habits[index];
                final value = progress[habit.id] ?? 0;
                final percent = (value / habit.targetValue).clamp(0.0, 1.0);

                return Hero(
                  tag: 'habit-${habit.id}',
                  child: Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(14),
                      title: Text(habit.title),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text('${habit.description}\n${habit.quadrant.label}'),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(value: percent),
                          const SizedBox(height: 6),
                          Text('$value / ${habit.targetValue} ${habit.unit}'),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.local_fire_department, size: 16),
                              const SizedBox(width: 4),
                              Text(
                                'Streak ${habit.currentStreak}  •  Best ${habit.longestStreak}',
                              ),
                            ],
                          ),
                        ],
                      ),
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) async {
                          if (value == 'archive') {
                            await ref
                                .read(habitRepositoryProvider)
                                .archive(habit.id);
                          } else if (value == 'delete') {
                            await ref
                                .read(habitRepositoryProvider)
                                .delete(habit.id);
                          }
                          ref.invalidate(habitsProvider);
                        },
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: 'archive',
                            child: Text('Archive'),
                          ),
                          PopupMenuItem(value: 'delete', child: Text('Delete')),
                        ],
                      ),
                      onLongPress: () async {
                        final custom = await _showCustomLogDialog(context);
                        if (custom == null) return;
                        HapticFeedback.lightImpact();
                        await ref
                            .read(habitRepositoryProvider)
                            .logProgress(habit.id, custom);
                        ref.invalidate(todayHabitProgressProvider);
                        ref.invalidate(habitsProvider);
                      },
                      onTap: () async {
                        HapticFeedback.lightImpact();
                        await ref
                            .read(habitRepositoryProvider)
                            .logProgress(habit.id, 1);
                        ref.invalidate(todayHabitProgressProvider);
                        ref.invalidate(habitsProvider);
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }

  Future<int?> _showCustomLogDialog(BuildContext context) async {
    final controller = TextEditingController();
    return showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Custom log value'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(hintText: 'Enter amount to add'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(context, int.tryParse(controller.text) ?? 0),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _showCreateHabitDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final targetCtrl = TextEditingController(text: '8');
    final unitCtrl = TextEditingController(text: 'times');

    final created = await showDialog<Habit>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Habit'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              TextField(
                controller: targetCtrl,
                decoration: const InputDecoration(labelText: 'Target'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: unitCtrl,
                decoration: const InputDecoration(labelText: 'Unit'),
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
              final habit = Habit(
                id: const Uuid().v4(),
                title: titleCtrl.text.trim(),
                description: descCtrl.text.trim(),
                quadrant: EisenhowerQuadrant.importantNotUrgent,
                frequency: HabitFrequency.daily,
                targetValue: int.tryParse(targetCtrl.text) ?? 1,
                unit: unitCtrl.text.trim(),
                createdAt: DateTime.now(),
              );
              Navigator.pop(context, habit);
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );

    if (created == null || created.title.isEmpty) return;
    await ref.read(habitRepositoryProvider).upsert(created);
    ref.invalidate(habitsProvider);
    ref.invalidate(todayHabitProgressProvider);
  }
}
