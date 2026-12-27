import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:enaya_home_care/core/theme/app_theme.dart';
import 'package:enaya_home_care/features/home_care/presentation/views/home_care_catalog_screen.dart';

void main() {
  testWidgets('HomeCareCatalogScreen renders cleanly at 320px with 1.5x text scale in light & dark mode',
      (tester) async {
    for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
      tester.view.physicalSize = const Size(320 * 2, 720 * 2);
      tester.view.devicePixelRatio = 2.0;

      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: const Directionality(
            textDirection: TextDirection.rtl,
            child: MediaQuery(
              data: MediaQueryData(
                size: Size(320, 720),
                textScaler: TextScaler.linear(1.5),
              ),
              child: HomeCareCatalogScreen(
                patientId: 1,
                patientName: 'عميل تجريبي',
                patientPhone: '0551234567',
                patientMrn: 'MRN-001',
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('خدمات وباقات الرعاية المنزلية'), findsOneWidget);
      expect(tester.takeException(), isNull);

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
    }
  });
}
