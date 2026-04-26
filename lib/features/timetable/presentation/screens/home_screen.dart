import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/models/eisenhower.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/utils/csv_export_service.dart';
import '../../../../core/utils/date_time_helpers.dart';
import '../../../../core/utils/gradient_generator.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../habits/presentation/providers/habit_providers.dart';
import '../../../tasks/presentation/providers/task_providers.dart';
import '../../domain/timetable_slot.dart';
import '../providers/timetable_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeSlot = ref.watch(activeSlotProvider);
    final upcoming = ref.watch(upcomingSlotsProvider);
    final habits = ref.watch(habitsProvider);
    final habitProgress = ref.watch(todayHabitProgressProvider);
    final tasks = ref
        .watch(tasksProvider)
        .where((t) => t.status.name != 'completed')
        .toList();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: MediaQuery.sizeOf(context).height * 0.68,
            title: Text(activeSlot?.title ?? 'Today'),
            actions: [
              IconButton(
                tooltip: 'Export CSV',
                onPressed: () async {
                  await CsvExportService().export(
                    habits: habits,
                    tasks: ref.read(tasksProvider),
                  );
                },
                icon: const Icon(Icons.file_download_outlined),
              ),
              IconButton(
                tooltip: 'New slot',
                onPressed: () => _showCreateSlotDialog(context, ref),
                icon: const Icon(Icons.add_alarm_outlined),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.parallax,
              background: AnimatedSwitcher(
                duration: const Duration(milliseconds: 500),
                child: activeSlot == null
                    ? _FallbackHero(
                        key: const ValueKey('fallback_hero'),
                        habitsCount: habits.length,
                        completed: habits
                            .where(
                              (h) =>
                                  (habitProgress[h.id] ?? 0) >= h.targetValue,
                            )
                            .length,
                      )
                    : _ActiveSlotHero(
                        key: ValueKey(activeSlot.id),
                        slot: activeSlot,
                      ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                SectionHeader(
                  title: "Today's habits",
                  trailing: Text('${habits.length} total'),
                ),
                const SizedBox(height: 8),
                ...habits.map((habit) {
                  final value = habitProgress[habit.id] ?? 0;
                  final progress = (value / habit.targetValue).clamp(0.0, 1.0);
                  return Card(
                    child: ListTile(
                      title: Text(habit.title),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          LinearProgressIndicator(value: progress),
                          const SizedBox(height: 6),
                          Text('$value/${habit.targetValue} ${habit.unit}'),
                        ],
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: () async {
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
                }),
                const SizedBox(height: 16),
                const SectionHeader(title: 'Upcoming slots today'),
                const SizedBox(height: 8),
                if (upcoming.isEmpty)
                  const Card(
                    child: ListTile(title: Text('No more slots today')),
                  )
                else
                  ...upcoming.map(
                    (slot) => Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.primaryContainer,
                          child: Text(
                            DateFormat('HH:mm').format(slot.startTime),
                          ),
                        ),
                        title: Text(slot.title),
                        subtitle: Text(
                          '${slot.description}\n${formatTimeRange(slot.startTime, slot.endTime)}',
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                SectionHeader(
                  title: 'Pending tasks',
                  trailing: Text('${tasks.length}'),
                ),
                const SizedBox(height: 8),
                if (tasks.isEmpty)
                  const Card(child: ListTile(title: Text('No pending tasks')))
                else
                  ...tasks
                      .take(6)
                      .map(
                        (task) => Card(
                          child: ListTile(
                            title: Text(task.title),
                            subtitle: Text(task.description),
                          ),
                        ),
                      ),
                const SizedBox(height: 16),
                const SectionHeader(title: 'Weekly consistency strip'),
                const SizedBox(height: 12),
                Container(
                  height: 48,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: LinearGradient(
                      colors: [
                        Theme.of(
                          context,
                        ).colorScheme.primary.withValues(alpha: 0.22),
                        Theme.of(
                          context,
                        ).colorScheme.tertiary.withValues(alpha: 0.22),
                      ],
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(
                      7,
                      (i) => Container(
                        width: 10,
                        height: 10 + (i * 3),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 100),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showCreateSlotDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final reminderCtrl = TextEditingController(text: '15');
    TimeOfDay start = const TimeOfDay(hour: 9, minute: 0);
    TimeOfDay end = const TimeOfDay(hour: 10, minute: 0);
    EisenhowerQuadrant quadrant = EisenhowerQuadrant.importantUrgent;
    bool useManualGradient = false;
    int? startColor;
    int? endColor;

    final slot = await showDialog<TimetableSlot>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            title: const Text('Create timetable slot'),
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
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: start,
                            );
                            if (picked != null) setState(() => start = picked);
                          },
                          child: Text('Start ${start.format(context)}'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: end,
                            );
                            if (picked != null) setState(() => end = picked);
                          },
                          child: Text('End ${end.format(context)}'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<EisenhowerQuadrant>(
                    initialValue: quadrant,
                    items: EisenhowerQuadrant.values
                        .map(
                          (q) =>
                              DropdownMenuItem(value: q, child: Text(q.label)),
                        )
                        .toList(),
                    onChanged: (value) =>
                        setState(() => quadrant = value ?? quadrant),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: reminderCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Reminder minutes before start',
                    ),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Use manual gradient'),
                    value: useManualGradient,
                    onChanged: (value) =>
                        setState(() => useManualGradient = value),
                  ),
                  if (useManualGradient)
                    Wrap(
                      spacing: 8,
                      children:
                          [
                                Colors.red,
                                Colors.orange,
                                Colors.blue,
                                Colors.green,
                                Colors.cyan,
                                Colors.pink,
                              ]
                              .map(
                                (color) => GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      if (startColor == null) {
                                        startColor = color.toARGB32();
                                      } else {
                                        endColor = color.toARGB32();
                                      }
                                    });
                                  },
                                  child: CircleAvatar(
                                    backgroundColor: color,
                                    radius: 12,
                                  ),
                                ),
                              )
                              .toList(),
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
                  final now = DateTime.now();
                  final startDate = DateTime(
                    now.year,
                    now.month,
                    now.day,
                    start.hour,
                    start.minute,
                  );
                  final endDate = DateTime(
                    now.year,
                    now.month,
                    now.day,
                    end.hour,
                    end.minute,
                  );
                  Navigator.pop(
                    context,
                    TimetableSlot(
                      id: const Uuid().v4(),
                      title: titleCtrl.text.trim(),
                      description: descCtrl.text.trim(),
                      startTime: startDate,
                      endTime: endDate,
                      isRecurring: true,
                      daysOfWeek: [now.weekday],
                      quadrant: quadrant,
                      reminderMinutesBefore: int.tryParse(reminderCtrl.text),
                      manualGradientStart: useManualGradient
                          ? startColor
                          : null,
                      manualGradientEnd: useManualGradient ? endColor : null,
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

    if (slot == null || slot.title.isEmpty) return;
    await ref.read(timetableRepositoryProvider).upsert(slot);
    if (slot.reminderMinutesBefore != null) {
      final schedule = slot.startTime.subtract(
        Duration(minutes: slot.reminderMinutesBefore!),
      );
      await NotificationService.instance.scheduleReminder(
        id: slot.id.hashCode,
        title: 'Upcoming slot: ${slot.title}',
        body: slot.description,
        scheduleAt: schedule,
      );
    }
    ref.invalidate(allSlotsProvider);
    ref.invalidate(activeSlotProvider);
    ref.invalidate(upcomingSlotsProvider);
  }
}

class _ActiveSlotHero extends ConsumerWidget {
  const _ActiveSlotHero({super.key, required this.slot});

  final TimetableSlot slot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(wallClockProvider).valueOrNull ?? DateTime.now();
    final taskList = ref.watch(tasksProvider);
    dynamic linkedTask;
    for (final task in taskList) {
      if (slot.linkedTaskIds.contains(task.id)) {
        linkedTask = task;
        break;
      }
    }
    final slotStart = DateTime(
      now.year,
      now.month,
      now.day,
      slot.startTime.hour,
      slot.startTime.minute,
    );
    final slotEnd = DateTime(
      now.year,
      now.month,
      now.day,
      slot.endTime.hour,
      slot.endTime.minute,
    );
    final total = slotEnd.difference(slotStart).inSeconds.clamp(1, 999999);
    final elapsed = now.difference(slotStart).inSeconds.clamp(0, total);
    final left = slotEnd.difference(now);
    final progress = elapsed / total;

    final gradient = generateGradient(
      slot.id,
      manualStart: slot.startColor,
      manualEnd: slot.endColor,
    );

    return InkWell(
      onTap: () => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (_) => _SlotDetailSheet(slot: slot),
      ),
      child: Container(
        decoration: BoxDecoration(gradient: gradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 60, 18, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  formatTimeRange(slotStart, slotEnd),
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(color: Colors.white70),
                ),
                const SizedBox(height: 10),
                Text(
                  slot.title,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  slot.description,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(color: Colors.white70),
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.task_alt, color: Colors.white),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          linkedTask == null
                              ? 'No linked task active'
                              : '${linkedTask.title}\n${linkedTask.description}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Text(
                  '${left.isNegative ? 0 : left.inMinutes} min remaining',
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 7,
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    '${(progress * 100).toStringAsFixed(0)}% of session',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    'scroll for today ↓',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FallbackHero extends StatelessWidget {
  const _FallbackHero({
    super.key,
    required this.habitsCount,
    required this.completed,
  });

  final int habitsCount;
  final int completed;

  @override
  Widget build(BuildContext context) {
    final today = DateFormat('EEEE, MMM d').format(DateTime.now());
    final percent = habitsCount == 0
        ? 0
        : (completed / habitsCount * 100).round();

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF17253D), Color(0xFF0E1224)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 70, 20, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Good focus day',
                style: Theme.of(
                  context,
                ).textTheme.headlineSmall?.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 8),
              Text(today, style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 24),
              Card(
                color: Colors.white.withValues(alpha: 0.12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Daily completion',
                        style: Theme.of(
                          context,
                        ).textTheme.titleMedium?.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$percent%',
                        style: Theme.of(context).textTheme.displaySmall
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Current streak: 5 days',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              Center(
                child: Text(
                  'No active slot right now',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.75)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlotDetailSheet extends StatelessWidget {
  const _SlotDetailSheet({required this.slot});

  final TimetableSlot slot;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.65,
      minChildSize: 0.45,
      maxChildSize: 0.9,
      builder: (_, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.all(20),
        children: [
          Text(slot.title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(slot.description),
          const SizedBox(height: 16),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Time range'),
            subtitle: Text(formatTimeRange(slot.startTime, slot.endTime)),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Quadrant'),
            subtitle: Text(slot.quadrant.label),
          ),
          const SizedBox(height: 12),
          Text(
            'Linked tasks (${slot.linkedTaskIds.length})',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (slot.linkedTaskIds.isEmpty)
            const Text('No linked tasks in this slot yet.')
          else
            ...slot.linkedTaskIds.map(
              (id) => ListTile(
                title: Text(id),
                leading: const Icon(Icons.check_circle_outline),
              ),
            ),
        ],
      ),
    );
  }
}
