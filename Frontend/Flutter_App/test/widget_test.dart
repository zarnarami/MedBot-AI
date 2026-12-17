import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medbot_ai/app.dart';
import 'package:medbot_ai/navigation/app_routes.dart';

void main() {
  testWidgets('Welcome screen navigates to MainShell and switches tabs', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MedBotApp(initialRoute: AppRoutes.welcome));

    expect(find.text('MedBot-AI'), findsOneWidget);
    expect(find.text('Continue as Demo Guest'), findsOneWidget);

    await tester.tap(find.text('Continue as Demo Guest'));
    await tester.pumpAndSettle();

    expect(find.text('Upcoming Appointments'), findsOneWidget);

    await tester.tap(find.text('Doctors'));
    await tester.pumpAndSettle();
    expect(find.text('Dr. Meera Sharma (SAMPLE)'), findsOneWidget);
  });

  testWidgets('Language switching updates UI labels', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MedBotApp(initialRoute: AppRoutes.languageSettings),
    );

    expect(find.text('Language Settings'), findsOneWidget);
    await tester.tap(find.text('हिन्दी'));
    await tester.pumpAndSettle();

    expect(find.text('भाषा सेटिंग्स'), findsOneWidget);
  });
}
