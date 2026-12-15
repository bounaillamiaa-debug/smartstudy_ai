
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/modules_screen.dart';
import 'providers/study_provider.dart';

void main() {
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
