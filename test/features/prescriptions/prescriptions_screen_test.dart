import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:enaya_home_care/core/di/injection_container.dart';
import 'package:enaya_home_care/features/prescriptions/presentation/views/prescriptions_screen.dart';

void main() {
  setUp(() async {
    await initDependencyInjection();
    sl.unregister<http.Client>();
    sl.registerLazySingleton<http.Client>(() => MockClient((req) async {
          if (req.url.path.contains('refill')) {
            return http.Response(
              jsonEncode({
                'status': 'success',
                'message': 'تم تسجيل طلب إعادة الصرف بنجاح',
                'refills_remaining': 1,
              }),
              200,
              headers: {'content-type': 'application/json; charset=utf-8'},
            );
          }
          return http.Response(
            jsonEncode({
              'status': 'success',
              'prescriptions': [
                {
                  'id': 501,
                  'name': 'RX/2026/00501',
                  'patient_id': 101,
                  'patient_name': 'عبدالرحمن الشهري',
                  'patient_mrn': 'MRN-2026-9021',
                  'doctor_name': 'د. خالد عبد الرحمن',
                  'date': '2026-11-25',
                  'diagnosis': 'متابعة ضغط الدم والسكري',
                  'state': 'active',
                  'state_label': 'سارية',
                  'notes': 'الالتزام بالجرعات.',
                  'lines': [
                    {
                      'id': 5001,
                      'medication_name': 'أملوديبين 5 ملغ',
                      'dosage': '5 ملغ',
                      'frequency': 'مرة يومياً',
                      'route': 'oral',
                      'route_label': 'فموي',
                      'duration_days': 30,
                      'instructions': 'صباحاً مع كوب ماء',
                      'is_dispensed': false,
                      'refill_allowed': true,
                      'refills_remaining': 2,
                    },
                    {
                      'id': 5002,
                      'medication_name': 'ميتفورمين 500 ملغ',
                      'dosage': '500 ملغ',
                      'frequency': 'مرتين يومياً',
                      'route': 'oral',
                      'route_label': 'فموي',
                      'duration_days': 30,
                      'instructions': 'بعد الأكل',
                      'is_dispensed': false,
                      'refill_allowed': true,
                      'refills_remaining': 3,
                    },
                  ],
                },
                {
                  'id': 502,
                  'name': 'RX/2026/00488',
                  'patient_id': 101,
                  'patient_name': 'عبدالرحمن الشهري',
                  'patient_mrn': 'MRN-2026-9021',
                  'doctor_name': 'د. سارة المنصور',
                  'date': '2026-11-10',
                  'diagnosis': 'تنظيم الكوليسترول',
                  'state': 'dispensed',
                  'state_label': 'مصروفة',
                  'notes': '',
                  'lines': [
                    {
                      'id': 5003,
                      'medication_name': 'أتورفاستاتين 20 ملغ',
                      'dosage': '20 ملغ',
                      'frequency': 'مرة يومياً مساءً',
                      'route': 'oral',
                      'route_label': 'فموي',
                      'duration_days': 30,
                      'instructions': 'قبل النوم',
                      'is_dispensed': true,
                      'refill_allowed': true,
                      'refills_remaining': 1,
                    },
                  ],
                },
                {
                  'id': 503,
                  'name': 'RX/2026/00412',
                  'patient_id': 101,
                  'patient_name': 'عبدالرحمن الشهري',
                  'patient_mrn': 'MRN-2026-9021',
                  'doctor_name': 'د. عبد العزيز الشمري',
                  'date': '2026-10-02',
                  'diagnosis': 'دعم العظام',
                  'state': 'completed',
                  'state_label': 'مكتملة',
                  'notes': '',
                  'lines': [],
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

  group('PrescriptionsScreen Widget Tests', () {
    testWidgets('Displays patient header and medication cards cleanly', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: PrescriptionsScreen(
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
      expect(find.text('RX/2026/00501'), findsOneWidget);
      expect(find.textContaining('أملوديبين'), findsOneWidget);
      expect(find.textContaining('ميتفورمين'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Filters prescriptions between active, dispensed, and previous', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: PrescriptionsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('RX/2026/00501'), findsOneWidget);
      expect(find.text('RX/2026/00488'), findsOneWidget);
      expect(find.text('RX/2026/00412'), findsOneWidget);

      await tester.tap(find.text('المصروفة'));
      await tester.pumpAndSettle();
      expect(find.text('RX/2026/00488'), findsOneWidget);
      expect(find.text('RX/2026/00501'), findsNothing);

      await tester.tap(find.text('السابقة'));
      await tester.pumpAndSettle();
      expect(find.text('RX/2026/00412'), findsOneWidget);
      expect(find.text('RX/2026/00488'), findsNothing);

      await tester.tap(find.text('الوصفات السارية'));
      await tester.pumpAndSettle();
      expect(find.text('RX/2026/00501'), findsOneWidget);
      expect(find.text('RX/2026/00412'), findsNothing);

      expect(tester.takeException(), isNull);
    });

    testWidgets('Refill request and dosage details bottom sheet work cleanly', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: PrescriptionsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap refill request on first medication (remaining 2 -> 1)
      final refillButton = find.text('طلب إعادة الصرف (متبقي 2)');
      expect(refillButton, findsOneWidget);
      await tester.ensureVisible(refillButton);
      await tester.tap(refillButton);
      await tester.pumpAndSettle();

      expect(find.text('طلب إعادة الصرف (متبقي 2)'), findsNothing);
      expect(find.text('طلب إعادة الصرف (متبقي 1)'), findsNWidgets(2));
      expect(find.textContaining('تم تسجيل طلب إعادة الصرف'), findsOneWidget);

      // Tap dosage details on first medication
      final detailsButton = find.text('تفاصيل الجرعة').first;
      await tester.ensureVisible(detailsButton);
      await tester.tap(detailsButton);
      await tester.pumpAndSettle();

      expect(find.text('إرشادات الاستخدام:'), findsOneWidget);
      expect(find.text('إغلاق'), findsOneWidget);
      await tester.tap(find.text('إغلاق'));
      await tester.pumpAndSettle();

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
              child: PrescriptionsScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
