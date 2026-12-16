
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:smartstudy_ai/main.dart';
import 'package:smartstudy_ai/providers/study_provider.dart';

void main() {
  testWidgets('SmartStudy AI affiche son application',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => StudyProvider(),
        child: const SmartStudyApp(),
      ),
    );

    expect(find.byType(SmartStudyApp), findsOneWidget);
  });
}
