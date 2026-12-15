
import 'package:flutter/material.dart';
import '../models/study_module.dart';

class StudyProvider extends ChangeNotifier {
  final List<StudyModule> _modules = [];

  List<StudyModule> get modules => List.unmodifiable(_modules);

  void addModule(StudyModule module) {
    _modules.add(module);
    notifyListeners();
  }

  void updateModule(StudyModule updatedModule) {
    final index = _modules.indexWhere(
      (module) => module.id == updatedModule.id,
    );

    if (index != -1) {
      _modules[index] = updatedModule;
      notifyListeners();
    }
  }

  void deleteModule(String id) {
    _modules.removeWhere((module) => module.id == id);
    notifyListeners();
  }
}
