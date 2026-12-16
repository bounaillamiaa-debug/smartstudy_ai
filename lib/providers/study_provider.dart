
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/study_module.dart';

class StudyProvider extends ChangeNotifier {
  final List<StudyModule> _modules = [];

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<StudyModule> get modules => List.unmodifiable(_modules);

  // Référence aux modules de l'utilisateur connecté
  CollectionReference<Map<String, dynamic>> get _modulesCollection {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Aucun utilisateur connecté');
    }

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('modules');
  }

  // Charger les modules depuis Firestore
  Future<void> loadModules() async {
    final snapshot = await _modulesCollection.get();

    _modules.clear();

    for (var doc in snapshot.docs) {
      _modules.add(
        StudyModule.fromMap(doc.id, doc.data()),
      );
    }

    notifyListeners();
  }

  // Ajouter un module
  Future<void> addModule(StudyModule module) async {
    await _modulesCollection.doc(module.id).set(module.toMap());

    _modules.add(module);
    notifyListeners();
  }

  // Modifier un module
  Future<void> updateModule(StudyModule updatedModule) async {
    final index = _modules.indexWhere(
      (module) => module.id == updatedModule.id,
    );

    if (index != -1) {
      await _modulesCollection
          .doc(updatedModule.id)
          .update(updatedModule.toMap());

      _modules[index] = updatedModule;
      notifyListeners();
    }
  }

  // Supprimer un module
  Future<void> deleteModule(String id) async {
    await _modulesCollection.doc(id).delete();

    _modules.removeWhere((module) => module.id == id);
    notifyListeners();
  }
}
