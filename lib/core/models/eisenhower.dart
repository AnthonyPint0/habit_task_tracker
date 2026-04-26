enum EisenhowerQuadrant {
  importantUrgent,
  importantNotUrgent,
  notImportantUrgent,
  notImportantNotUrgent,
}

extension EisenhowerQuadrantX on EisenhowerQuadrant {
  String get label {
    switch (this) {
      case EisenhowerQuadrant.importantUrgent:
        return 'Important & Urgent';
      case EisenhowerQuadrant.importantNotUrgent:
        return 'Important & Not Urgent';
      case EisenhowerQuadrant.notImportantUrgent:
        return 'Not Important & Urgent';
      case EisenhowerQuadrant.notImportantNotUrgent:
        return 'Not Important & Not Urgent';
    }
  }
}
