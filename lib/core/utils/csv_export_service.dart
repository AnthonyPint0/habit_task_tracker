import 'dart:convert';
import 'dart:io';

import 'package:csv/csv.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../features/habits/domain/habit.dart';
import '../../features/tasks/domain/task_item.dart';

class CsvExportService {
  Future<void> export({
    required List<Habit> habits,
    required List<TaskItem> tasks,
  }) async {
    final rows = <List<dynamic>>[
      ['Type', 'Title', 'Description', 'Status', 'Due/Created'],
      ...habits.map(
        (h) => [
          'Habit',
          h.title,
          h.description,
          h.archived ? 'Archived' : 'Active',
          h.createdAt.toIso8601String(),
        ],
      ),
      ...tasks.map(
        (t) => [
          'Task',
          t.title,
          t.description,
          t.status.name,
          t.dueDate?.toIso8601String() ?? '-',
        ],
      ),
    ];

    final csv = const ListToCsvConverter().convert(rows);
    if (kIsWeb) {
      final bytes = utf8.encode(csv);
      final inMemoryFile = XFile.fromData(
        bytes,
        mimeType: 'text/csv',
        name: 'habit_task_export.csv',
      );
      await Share.shareXFiles(
        [inMemoryFile],
        subject: 'Habit & Task Export',
      );
      return;
    }

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/habit_task_export.csv');
    await file.writeAsString(csv);
    await Share.shareXFiles([XFile(file.path)], subject: 'Habit & Task Export');
  }
}
