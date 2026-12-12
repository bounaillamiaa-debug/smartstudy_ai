class StudySession {
  final String id;
  final String moduleId;
  final DateTime date;
  final int durationMinutes;
  bool isCompleted;

  StudySession({
    required this.id,
    required this.moduleId,
    required this.date,
    required this.durationMinutes,
    this.isCompleted = false,
  });
}
