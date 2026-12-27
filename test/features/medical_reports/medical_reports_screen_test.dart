import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:enaya_home_care/core/di/injection_container.dart' as di;
import 'package:enaya_home_care/features/medical_reports/presentation/screens/medical_reports_screen.dart';

void main() {
  setUpAll(() async {
    await di.initDependencyInjection();
    di.sl.unregister<http.Client>();
    di.sl.registerLazySingleton<http.Client>(() => MockClient((req) async {
          final filterType = req.url.queryParameters['report_type'];
          final allReports = [
            {
              'id': 101,
              'report_number': 'REP/2026/00101',
              'title': 'فحص السكر التراكمي (HbA1c) ووظائف الكلى',
              'patient_id': 101,
              'patient_name': 'عبدالرحمن الشهري',
              'patient_mrn': 'MRN-2026-9021',
              'doctor_id': 1,
              'doctor_name': 'د. خالد عبد الرحمن',
              'report_type': 'lab',
              'report_type_label': 'تحاليل مخبرية',
              'date': '2026-12-20',
              'laboratory_name': 'مختبر العالمية للرعاية المنزلية',
              'state': 'confirmed',
              'result_value': '5.6 %',
              'normal_range': '4.0 - 5.7 %',
              'status_flag': 'normal',
              'status_flag_label': 'طبيعي ومستقر',
              'summary': 'النتائج ضمن المعدل الطبيعي.',
              'recommendations': 'متابعة دورية.',
              'has_pdf': true,
              'download_url': '/api/homecare/medical-reports/101/download',
            },
            {
              'id': 102,
              'report_number': 'REP/2026/00102',
              'title': 'أشعة سينية رقمية للصدر (Chest X-Ray Digital)',
              'patient_id': 101,
              'patient_name': 'عبدالرحمن الشهري',
              'patient_mrn': 'MRN-2026-9021',
              'doctor_id': 3,
              'doctor_name': 'د. عبد العزيز الشمري',
              'report_type': 'radiology',
              'report_type_label': 'أشعة وتصوير طبي',
              'date': '2026-12-10',
              'laboratory_name': 'قسم الأشعة',
              'state': 'confirmed',
              'result_value': 'Clear',
              'normal_range': 'سليم',
              'status_flag': 'normal',
              'status_flag_label': 'طبيعي ومستقر',
              'summary': 'حقول الرئتين نظيفة.',
              'recommendations': 'متابعة روتينية.',
              'has_pdf': true,
              'download_url': '/api/homecare/medical-reports/102/download',
            },
          ];
          final filtered = (filterType != null && filterType.isNotEmpty)
              ? allReports.where((r) => r['report_type'] == filterType).toList()
              : allReports;
          return http.Response(
            jsonEncode({'status': 'success', 'reports': filtered}),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }));
  });

  Widget createWidgetUnderTest() {
    return const MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: MedicalReportsScreen(
          patientId: 101,
          patientName: 'عبدالرحمن الشهري',
          patientMrn: 'MRN-2026-9021',
        ),
      ),
    );
  }

  group('MedicalReportsScreen UI & Overflow Tests', () {
    testWidgets('Renders patient header, filter chips, and reports list', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      expect(find.text('التقارير والفحوصات الطبية'), findsOneWidget);
      expect(find.text('عبدالرحمن الشهري'), findsOneWidget);
      expect(find.text('الكل'), findsOneWidget);
      expect(find.text('تحاليل مخبرية'), findsWidgets);
      expect(find.text('أشعة وتصوير'), findsOneWidget);
      expect(find.text('تقييم تأهيلي'), findsOneWidget);

      expect(find.text('فحص السكر التراكمي (HbA1c) ووظائف الكلى'), findsOneWidget);
      expect(find.text('التقرير الرسمي (PDF)'), findsWidgets);
    });

    testWidgets('Filtering by radiology displays only radiology report', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      await tester.tap(find.text('أشعة وتصوير'));
      await tester.pumpAndSettle();

      expect(find.text('أشعة سينية رقمية للصدر (Chest X-Ray Digital)'), findsOneWidget);
      expect(find.text('فحص السكر التراكمي (HbA1c) ووظائف الكلى'), findsNothing);
    });

    testWidgets('Tapping clinical details opens modal bottom sheet', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      await tester.tap(find.text('التفاصيل السريرية').first);
      await tester.pumpAndSettle();

      expect(find.text('الخلاصة والنتائج السريرية:'), findsOneWidget);
      expect(find.text('معاينة وطباعة التقرير الطبي المعتمد'), findsOneWidget);
    });

    testWidgets('Tapping PDF report button opens verified official report dialog', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      await tester.tap(find.text('التقرير الرسمي (PDF)').first);
      await tester.pumpAndSettle();

      expect(find.text('تقرير طبي رسمي معتمد'), findsOneWidget);
      expect(find.text('تحميل التقرير (PDF)'), findsOneWidget);
    });

    testWidgets('Does not overflow on small screen (320px) with 1.5 textScale', (tester) async {
      FlutterErrorDetails? caughtDetails;
      final originalOnError = FlutterError.onError;
      FlutterError.onError = (details) {
        caughtDetails = details;
      };

      tester.view.physicalSize = const Size(320 * 2, 700 * 2);
      tester.view.devicePixelRatio = 2.0;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 700),
            textScaler: TextScaler.linear(1.5),
          ),
          child: createWidgetUnderTest(),
        ),
      );
      await tester.pumpAndSettle();

      FlutterError.onError = originalOnError;
      expect(caughtDetails, isNull);

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
    });
  });
}
