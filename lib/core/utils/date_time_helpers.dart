import 'package:intl/intl.dart';

String formatTimeRange(DateTime start, DateTime end) {
  final formatter = DateFormat('hh:mm a');
  return '${formatter.format(start)} - ${formatter.format(end)}';
}

String formatDuration(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60);
  if (hours > 0) {
    return '${hours}h ${minutes}m';
  }
  return '${duration.inMinutes} min';
}

bool isSameDate(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}
