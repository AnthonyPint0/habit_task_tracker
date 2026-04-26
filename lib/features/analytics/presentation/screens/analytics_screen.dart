import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/eisenhower.dart';
import '../providers/analytics_provider.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final range = ref.watch(analyticsRangeStateProvider);
    final summary = ref.watch(analyticsSummaryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Analytics')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        children: [
          SegmentedButton<AnalyticsRange>(
            segments: AnalyticsRange.values
                .map((e) => ButtonSegment(value: e, label: Text(e.name)))
                .toList(),
            selected: {range},
            onSelectionChanged: (v) => ref
                .read(analyticsRangeStateProvider.notifier)
                .setRange(v.first),
          ),
          const SizedBox(height: 16),
          _MetricCard(
            title: 'Habit completion rate',
            value: '${(summary.habitCompletionRate * 100).toStringAsFixed(0)}%',
          ),
          _MetricCard(
            title: 'Task completion rate',
            value: '${(summary.taskCompletionRate * 100).toStringAsFixed(0)}%',
          ),
          _MetricCard(
            title: 'Timetable adherence',
            value: '${(summary.timetableAdherence * 100).toStringAsFixed(0)}%',
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                gridData: const FlGridData(show: false),
                titlesData: const FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                barGroups: [
                  BarChartGroupData(
                    x: 1,
                    barRods: [
                      BarChartRodData(toY: summary.habitCompletionRate * 100),
                    ],
                  ),
                  BarChartGroupData(
                    x: 2,
                    barRods: [
                      BarChartRodData(toY: summary.taskCompletionRate * 100),
                    ],
                  ),
                  BarChartGroupData(
                    x: 3,
                    barRods: [
                      BarChartRodData(toY: summary.timetableAdherence * 100),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 220,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 35,
                sections: EisenhowerQuadrant.values.map((q) {
                  final value = (summary.quadrantCount[q] ?? 0).toDouble();
                  return PieChartSectionData(
                    title: value.toInt().toString(),
                    value: value == 0 ? 0.2 : value,
                    radius: 62,
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 260,
            child: RadarChart(
              RadarChartData(
                dataSets: [
                  RadarDataSet(
                    fillColor: Theme.of(
                      context,
                    ).colorScheme.primary.withValues(alpha: 0.3),
                    borderColor: Theme.of(context).colorScheme.primary,
                    entryRadius: 2,
                    dataEntries: const [
                      RadarEntry(value: 70),
                      RadarEntry(value: 50),
                      RadarEntry(value: 82),
                      RadarEntry(value: 43),
                    ],
                  ),
                ],
                radarShape: RadarShape.polygon,
                tickCount: 5,
                titleTextStyle: Theme.of(context).textTheme.bodySmall,
                getTitle: (index, angle) {
                  const labels = ['Habit A', 'Habit B', 'Habit C', 'Habit D'];
                  return RadarChartTitle(text: labels[index]);
                },
              ),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Best habit: ${summary.bestHabit}'),
                  Text('Most missed: ${summary.mostMissedHabit}'),
                  Text(
                    'Longest current streak: ${summary.longestCurrentStreak}',
                  ),
                  Text('Tasks completed today: ${summary.tasksCompletedToday}'),
                  Text(
                    'Tasks completed this week: ${summary.tasksCompletedThisWeek}',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        title: Text(title),
        trailing: Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
