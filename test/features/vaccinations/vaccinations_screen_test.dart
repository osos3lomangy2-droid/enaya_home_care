import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:enaya_home_care/core/di/injection_container.dart';
import 'package:enaya_home_care/features/vaccinations/presentation/views/vaccinations_screen.dart';

void main() {
  setUp(() async {
    await initDependencyInjection();
    sl.unregister<http.Client>();
    sl.registerLazySingleton<http.Client>(() => MockClient((req) async {
          if (req.url.path.contains('schedule')) {
            return http.Response(
              jsonEncode({
                'status': 'success',
                'message': 'تم تأكيد حجز موعد التطعيم بنجاح',
                'reference': 'VAC/2026/00799',
              }),
              200,
              headers: {'content-type': 'application/json; charset=utf-8'},
            );
          }
          return http.Response(
            jsonEncode({
              'status': 'success',
              'vaccinations': [
                {
                  'id': 701,
                  'name': 'VAC/2026/00701',
                  'patient_id': 101,
                  'patient_name': 'عبدالرحمن الشهري',
                  'patient_mrn': 'MRN-2026-9021',
                  'vaccine_name': 'لقاح الإنفلونزا الموسمية الرباعي',
                  'target_disease': 'الإنفلونزا الموسمية',
                  'dose_number': 1,
                  'date_administered': '2026-10-15',
                  'next_dose_date': '2027-10-15',
                  'administered_by': 'أ. مريم السالم',
                  'batch_number': 'BTH-FL-9021',
                  'state': 'completed',
                  'state_label': 'مكتملة ومأخوذة',
                  'notes': '',
                },
                {
                  'id': 702,
                  'name': 'VAC/2026/00640',
                  'patient_id': 101,
                  'patient_name': 'عبدالرحمن الشهري',
                  'patient_mrn': 'MRN-2026-9021',
                  'vaccine_name': 'لقاح المكورات الرئوية Prevnar 13',
                  'target_disease': 'الالتهاب الرئوي',
                  'dose_number': 1,
                  'date_administered': '2026-05-10',
                  'next_dose_date': '',
                  'administered_by': 'د. خالد عبد الرحمن',
                  'batch_number': 'BTH-PNC-4412',
                  'state': 'completed',
                  'state_label': 'مكتملة ومأخوذة',
                  'notes': '',
                },
                {
                  'id': 703,
                  'name': 'VAC/2026/00780',
                  'patient_id': 101,
                  'patient_name': 'عبدالرحمن الشهري',
                  'patient_mrn': 'MRN-2026-9021',
                  'vaccine_name': 'الجرعة التنشيطية للقاح الحزام الناري Shingrix',
                  'target_disease': 'الحزام الناري',
                  'dose_number': 2,
                  'date_administered': '',
                  'next_dose_date': '2026-12-15',
                  'administered_by': 'فريق التطعيم المنزلي',
                  'batch_number': 'BTH-SHG-2026',
                  'state': 'scheduled',
                  'state_label': 'موعد مجدول',
                  'notes': '',
                },
              ],
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }));
  });

  tearDown(() async {
    await sl.reset();
  });

  group('VaccinationsScreen Widget Tests', () {
    testWidgets('Displays patient header, upcoming alert card, and vaccines list', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: VaccinationsScreen(
              patientId: 101,
              patientName: 'عبدالرحمن الشهري',
              patientMrn: 'MRN-2026-9021',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('عبدالرحمن الشهري'), findsOneWidget);
      expect(find.text('MRN-2026-9021'), findsOneWidget);
      expect(find.text('جرعة وقائية قادمة ومستحقة'), findsOneWidget);
      expect(find.text('لقاح الإنفلونزا الموسمية الرباعي'), findsOneWidget);
      expect(find.text('لقاح المكورات الرئوية Prevnar 13'), findsOneWidget);
      expect(find.text('الجرعة التنشيطية للقاح الحزام الناري Shingrix'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Filters vaccinations between completed and upcoming', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: VaccinationsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('مكتملة ومأخوذة').first);
      await tester.pumpAndSettle();
      expect(find.text('لقاح الإنفلونزا الموسمية الرباعي'), findsOneWidget);
      expect(find.text('لقاح المكورات الرئوية Prevnar 13'), findsOneWidget);

      await tester.tap(find.text('قادمة ومستحقة').first);
      await tester.pumpAndSettle();
      expect(find.text('لقاح الإنفلونزا الموسمية الرباعي'), findsNothing);
      expect(find.text('الجرعة التنشيطية للقاح الحزام الناري Shingrix'), findsWidgets);

      expect(tester.takeException(), isNull);
    });

    testWidgets('Opens digital certificate sheet and schedule vaccination sheet', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: VaccinationsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Open Digital Certificate Sheet
      final certBtn = find.text('الشهادة الرقمية والإرشادات').first;
      await tester.ensureVisible(certBtn);
      await tester.tap(certBtn);
      await tester.pumpAndSettle();

      expect(find.text('شهادة التطعيم الرقمية المعتمدة'), findsOneWidget);
      expect(find.text('إرشادات ما بعد التطعيم:'), findsOneWidget);
      await tester.tap(find.text('إغلاق'));
      await tester.pumpAndSettle();

      // Open Schedule Vaccination Sheet
      final scheduleBtn = find.text('حجز موعد التطعيم');
      await tester.ensureVisible(scheduleBtn);
      await tester.tap(scheduleBtn);
      await tester.pumpAndSettle();

      expect(find.text('حجز موعد تلقي اللقاح'), findsOneWidget);
      await tester.tap(find.text('زيارة ممرض منزلي لإعطاء اللقاح'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('تأكيد حجز موعد اللقاح'));
      await tester.pumpAndSettle();

      expect(find.textContaining('تم تأكيد حجز موعد'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Zero overflow on small screen (320x640) with 1.5 textScale', (tester) async {
      tester.view.physicalSize = const Size(320 * 2.0, 640 * 2.0);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 640),
            textScaler: TextScaler.linear(1.5),
          ),
          child: const MaterialApp(
            home: Directionality(
              textDirection: TextDirection.rtl,
              child: VaccinationsScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}

