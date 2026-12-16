
import 'package:cloud_firestore/cloud_firestore.dart';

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

  // Convertir un module en données pour Firestore
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'coefficient': coefficient,
      'masteryLevel': masteryLevel,
      'examDate': Timestamp.fromDate(examDate),
      'plannedMinutes': plannedMinutes,
    };
  }

  // Reconstituer un module depuis Firestore
  factory StudyModule.fromMap(String id, Map<String, dynamic> map) {
    return StudyModule(
      id: id,
      title: map['title'] as String,
      coefficient: (map['coefficient'] as num).toInt(),
      masteryLevel: (map['masteryLevel'] as num).toInt(),
      examDate: (map['examDate'] as Timestamp).toDate(),
      plannedMinutes: (map['plannedMinutes'] as num).toInt(),
    );
  }
}
