import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

import 'package:meal_planing/onboarding_screen.dart';

void main() {
  testWidgets('Onboarding renders and advances pages', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: OnboardingScreen()));

    expect(find.text('Personalized Meal Planning'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('Eat Seasonal, Stay Healthy'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Track Your Health Journey'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
  });
}
