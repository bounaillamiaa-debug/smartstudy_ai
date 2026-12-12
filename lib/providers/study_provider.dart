import 'package:flutter/foundation.dart';
import 'package:smartstudy_ai/models/study_module.dart';
import 'package:smartstudy_ai/models/study_session.dart';

class StudyProvider extends ChangeNotifier {
  // Liste des matières
  final List<StudyModule> _modules = [];

  // Liste des séances
  final List<StudySession> _sessions = [];

  // Accès en lecture aux matières
  List<StudyModule> get modules => List.unmodifiable(_modules);

  // Accès en lecture aux séances
  List<StudySession> get sessions => List.unmodifiable(_sessions);

  // Ajouter une matière
  void addModule(StudyModule module) {
    _modules.add(module);
    notifyListeners();
  }

  // Ajouter une séance
  void addSession(StudySession session) {
    _sessions.add(session);
    notifyListeners();
  }

  // Modifier une matière
  void updateModule(StudyModule updatedModule) {
    final index = _modules.indexWhere(
      (module) => module.id == updatedModule.id,
    );

    if (index != -1) {
      _modules[index] = updatedModule;
      notifyListeners();
    }
  }

  // Supprimer une matière et ses séances
  void deleteModule(String moduleId) {
    _modules.removeWhere((module) => module.id == moduleId);
    _sessions.removeWhere((session) => session.moduleId == moduleId);
    notifyListeners();
  }

  // Modifier une séance
  void updateSession(StudySession updatedSession) {
    final index = _sessions.indexWhere(
      (session) => session.id == updatedSession.id,
    );

    if (index != -1) {
      _sessions[index] = updatedSession;
      notifyListeners();
    }
  }

  // Supprimer une séance
  void deleteSession(String sessionId) {
    _sessions.removeWhere((session) => session.id == sessionId);
    notifyListeners();
  }

  // Marquer une séance comme terminée
  void completeSession(String sessionId) {
    final index = _sessions.indexWhere((session) => session.id == sessionId);

    if (index != -1) {
      _sessions[index].isCompleted = true;
      notifyListeners();
    }
  }
}
