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
}
