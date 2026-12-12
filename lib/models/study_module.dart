class StudyModule {
  final String id;
  String title;
  int coefficient;
  int masteryLevel;
  DateTime examDate;
  int plannedMinutes;

  StudyModule({
    required this.id,
    required this.title,
    required this.coefficient,
    required this.masteryLevel,
    required this.examDate,
    required this.plannedMinutes,
  });

  String get priority {
    final days = examDate.difference(DateTime.now()).inDays;

    int score = (5 - masteryLevel) * 2 + coefficient;

    if (days <= 7) {
      score += 3;
    } else if (days <= 14) {
      score += 2;
    }

    if (score >= 9) return 'Élevée';
    if (score >= 5) return 'Moyenne';

    return 'Faible';
  }
}
