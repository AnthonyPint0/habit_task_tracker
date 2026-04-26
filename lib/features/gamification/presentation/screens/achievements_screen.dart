import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/empty_state.dart';
import '../providers/badge_providers.dart';

class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final badges = ref.watch(badgesProvider);
    final xp = ref.watch(totalXpProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Achievements')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        children: [
          Card(
            child: ListTile(
              title: const Text('Total XP'),
              subtitle: const Text('Habit logs + streaks + task completions'),
              trailing: Text(
                '$xp',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              title: const Text('Weekly leaderboard (local)'),
              subtitle: const Text('This week vs last week'),
              trailing: const Text('+18%'),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Unlocked badges',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (badges.isEmpty)
            const SizedBox(
              height: 320,
              child: EmptyState(
                title: 'No badges yet',
                subtitle: 'Complete habits and tasks to unlock milestones.',
              ),
            )
          else
            ...badges.map(
              (badge) => Card(
                child: ListTile(
                  leading: const Icon(Icons.workspace_premium),
                  title: Text(badge.title),
                  subtitle: Text(badge.description),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
