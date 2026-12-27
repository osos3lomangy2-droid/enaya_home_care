import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:enaya_home_care/features/onboarding/presentation/screens/onboarding_screen.dart';

void main() {
  testWidgets('OnboardingGate shows 3 slides on first run and skips to child', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(
      const MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: OnboardingGate(
            child: Scaffold(body: Center(child: Text('LOGIN_DESTINATION'))),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('رعاية طبية مرخّصة في راحة منزلك'), findsOneWidget);
    expect(find.text('تخطي'), findsOneWidget);

    await tester.tap(find.text('تخطي'));
    await tester.pumpAndSettle();

    expect(find.text('LOGIN_DESTINATION'), findsOneWidget);
  });

  testWidgets('OnboardingGate goes straight to child when already completed', (tester) async {
    SharedPreferences.setMockInitialValues({OnboardingGate.prefKey: true});

    await tester.pumpWidget(
      const MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: OnboardingGate(
            child: Scaffold(body: Center(child: Text('LOGIN_DESTINATION'))),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('LOGIN_DESTINATION'), findsOneWidget);
  });
}
