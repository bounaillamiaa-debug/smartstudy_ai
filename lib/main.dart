import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/study_provider.dart';
import 'screens/modules_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Connexion anonyme avant le lancement de l'application
  if (FirebaseAuth.instance.currentUser == null) {
    await FirebaseAuth.instance.signInAnonymously();
  }

  debugPrint(
    'Utilisateur connecté : ${FirebaseAuth.instance.currentUser?.uid}',
  );

  runApp(
    ChangeNotifierProvider(
      create: (_) => StudyProvider(),
      child: const SmartStudyApp(),
    ),
  );
}

class SmartStudyApp extends StatelessWidget {
  const SmartStudyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SmartStudy AI',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFFFF7ED),
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF713D20),
        ),
      ),
      home: const ModulesScreen(),
    );
  }
}