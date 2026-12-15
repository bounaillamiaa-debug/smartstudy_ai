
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

  // Calcul de la priorité selon le niveau de maîtrise
  String get priority {
    if (masteryLevel <= 2) {
      return 'Élevée';
    } else if (masteryLevel <= 3) {
      return 'Moyenne';
    } else {
      return 'Faible';
    }
  }
}
