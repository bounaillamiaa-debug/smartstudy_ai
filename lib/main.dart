import 'package:material_ui/material_ui.dart';

import 'screens/modules_screen.dart';

void main() {
  runApp(const SmartStudyApp());
}

class SmartStudyApp extends StatelessWidget {
  const SmartStudyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SmartStudy AI',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF4F1E7),
        useMaterial3: true,
      ),
      home: const ModulesScreen(),
    );
  }
}
