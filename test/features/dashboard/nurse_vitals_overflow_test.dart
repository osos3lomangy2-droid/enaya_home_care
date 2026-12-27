import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:enaya_home_care/features/auth/domain/entities/hospital_user_entity.dart';
import 'package:enaya_home_care/features/dashboard/presentation/views/nurse/nurse_vitals_tab_view.dart';

void main() {
  const testNurse = HospitalUserEntity(
    id: 10,
    name: 'أ. مريم السالم',
    phone: '0501112233',
    role: UserRole.nurse,
  );

  Widget createWidget({
    required Size screenSize,
    required double textScale,
  }) {
    return MediaQuery(
      data: MediaQueryData(
        size: screenSize,
        textScaler: TextScaler.linear(textScale),
      ),
      child: const MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: NurseVitalsTabView(user: testNurse),
          ),
        ),
      ),
    );
  }

  group('NurseVitalsTabView Overflow & Responsiveness Tests', () {
    testWidgets('Renders cleanly without overflow on standard screen (390x844)', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(createWidget(
        screenSize: const Size(390, 844),
        textScale: 1.0,
      ));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('تسجيل مؤشرات حيوية جديدة'), findsOneWidget);
      expect(find.text('سجل قياسات الوردية الحالية'), findsOneWidget);
    });

    testWidgets('Does not overflow on small screen (320x568) with 1.5x font scale', (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 568));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(createWidget(
        screenSize: const Size(320, 568),
        textScale: 1.5,
      ));
      await tester.pumpAndSettle();

      // Zero overflow exceptions
      expect(tester.takeException(), isNull);
      expect(find.text('تسجيل مؤشرات حيوية جديدة'), findsOneWidget);
      expect(find.text('سجل قياسات الوردية الحالية'), findsOneWidget);
    });

    testWidgets('Dropdown contains long patient names without crashing or overflowing', (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(createWidget(
        screenSize: const Size(360, 640),
        textScale: 1.2,
      ));
      await tester.pumpAndSettle();

      // Verify dropdown is rendered without crashing or overflowing
      final dropdownFinder = find.byType(DropdownButtonFormField<int>);
      expect(dropdownFinder, findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}

