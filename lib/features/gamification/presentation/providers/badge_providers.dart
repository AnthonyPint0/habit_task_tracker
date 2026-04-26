import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/badge_repository.dart';
import '../../domain/app_badge.dart';
import '../../../habits/presentation/providers/habit_providers.dart';
import '../../../tasks/presentation/providers/task_providers.dart';

part 'badge_providers.g.dart';

@Riverpod(keepAlive: true)
BadgeRepository badgeRepository(Ref ref) => createBadgeRepository();

@riverpod
List<AppBadge> badges(Ref ref) {
  return ref.watch(badgeRepositoryProvider).allBadges();
}

@riverpod
int totalXp(Ref ref) {
  final habitsXp = ref.watch(totalWeeklyXpProvider);
  final completedTasks = ref
      .watch(tasksProvider)
      .where((t) => t.status.name == 'completed')
      .length;
  return habitsXp + (completedTasks * 15);
}
