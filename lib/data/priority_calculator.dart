
import '../models/study_module.dart';
import '../models/priority_result.dart';

class PriorityCalculator {
  static PriorityResult calculate(StudyModule module) {
    final today = DateTime.now();
    final exam = DateTime(
      module.examDate.year,
      module.examDate.month,
      module.examDate.day,
    );
    final currentDay = DateTime(today.year, today.month, today.day);

    final daysRemaining = exam.difference(currentDay).inDays;

    int score = 3 * (5 - module.masteryLevel)
        + 2 * module.coefficient;

    if (daysRemaining >= 0 && daysRemaining <= 7) {
      score += 5;
    }

    String label;
    if (score >= 20) {
      label = 'Élevée';
    } else if (score >= 12) {
      label = 'Moyenne';
    } else {
      label = 'Faible';
    }

    String explanation;

    if (module.masteryLevel <= 2 &&
        daysRemaining >= 0 &&
        daysRemaining <= 7) {
      explanation =
          'Priorité élevée car la maîtrise est faible et le contrôle est proche.';
    } else if (module.masteryLevel <= 2) {
      explanation = 'Priorité liée à un niveau de maîtrise faible.';
    } else if (daysRemaining >= 0 && daysRemaining <= 7) {
      explanation = 'Priorité liée à un contrôle proche.';
    } else {
      explanation = 'Le niveau de maîtrise et la date du contrôle sont moins urgents.';
    }

    return PriorityResult(
      score: score,
      label: label,
      explanation: explanation,
    );
  }
}
