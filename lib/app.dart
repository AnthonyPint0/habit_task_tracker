import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/navigation/app_router.dart';
import 'core/providers/app_providers.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/loading_shimmer.dart';
import 'features/habits/presentation/providers/habit_providers.dart';
import 'features/tasks/presentation/providers/task_providers.dart';
import 'features/timetable/presentation/providers/timetable_providers.dart';

class HabitTaskTrackerApp extends ConsumerWidget {
  const HabitTaskTrackerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final init = ref.watch(appInitProvider);

    return init.when(
      loading: () => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.system,
        home: const Scaffold(body: LoadingShimmer()),
      ),
      error: (err, st) => MaterialApp(
        home: Scaffold(body: Center(child: Text('Init error: $err'))),
      ),
      data: (_) {
        final themeMode = ref.watch(themeModeNotifierProvider);

        // Seed initial local data once after Hive is ready.
        Future<void>(() async {
          await ref.read(timetableRepositoryProvider).seedDemoDataIfEmpty();
          await ref.read(habitRepositoryProvider).seedDemoDataIfEmpty();
          await ref.read(taskRepositoryProvider).seedDemoDataIfEmpty();
        });

        final router = ref.watch(routerProvider);
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: 'Habit & Task Tracker',
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: themeMode,
          routerConfig: router,
        );
      },
    );
  }
}
