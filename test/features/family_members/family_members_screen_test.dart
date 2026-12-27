import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:enaya_home_care/core/di/injection_container.dart';
import 'package:enaya_home_care/features/appointments/presentation/screens/book_appointment_screen.dart';
import 'package:enaya_home_care/features/family_members/presentation/views/family_members_screen.dart';

void main() {
  setUp(() async {
    await initDependencyInjection();
    sl.unregister<http.Client>();
    sl.registerLazySingleton<http.Client>(() => MockClient((req) async {
          if (req.method == 'POST') {
            final body = jsonDecode(req.body) as Map<String, dynamic>;
            return http.Response(
              jsonEncode({
                'status': 'success',
                'member': {
                  'id': 604,
                  'name': body['name'],
                  'patient_id': body['patient_id'],
                  'patient_mrn': 'MRN-2026-9021',
                  'relationship': body['relationship'],
                  'national_id_iqama': body['national_id_iqama'],
                  'gender': body['gender'],
                  'birth_date': body['birth_date'],
                  'blood_type': body['blood_type'],
                  'chronic_conditions': body['chronic_conditions'],
                },
              }),
              200,
              headers: {'content-type': 'application/json; charset=utf-8'},
            );
          }
          return http.Response(
            jsonEncode({
              'status': 'success',
              'members': [
                {
                  'id': 601,
                  'name': 'محمد الشهري',
                  'patient_id': 101,
                  'patient_mrn': 'MRN-2026-9021',
                  'relationship': 'father',
                  'relationship_label': 'والد',
                  'national_id_iqama': '1012345678',
                  'gender': 'male',
                  'gender_label': 'ذكر',
                  'birth_date': '1954-03-12',
                  'blood_type': 'A+',
                  'chronic_conditions': 'ضغط الدم والسكري',
                },
                {
                  'id': 602,
                  'name': 'سارة القحطاني',
                  'patient_id': 101,
                  'patient_mrn': 'MRN-2026-9021',
                  'relationship': 'spouse',
                  'relationship_label': 'زوجة',
                  'national_id_iqama': '1087654321',
                  'gender': 'female',
                  'gender_label': 'أنثى',
                  'birth_date': '1988-07-20',
                  'blood_type': 'O+',
                  'chronic_conditions': '',
                },
                {
                  'id': 603,
                  'name': 'فهد الشهري',
                  'patient_id': 101,
                  'patient_mrn': 'MRN-2026-9021',
                  'relationship': 'son',
                  'relationship_label': 'ابن',
                  'national_id_iqama': '1122334455',
                  'gender': 'male',
                  'gender_label': 'ذكر',
                  'birth_date': '2018-11-05',
                  'blood_type': 'O+',
                  'chronic_conditions': 'حساسية موسمية',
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

  group('FamilyMembersScreen Widget Tests', () {
    testWidgets('Displays head of family header and dependent cards', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: FamilyMembersScreen(
              patientId: 101,
              patientName: 'عبدالرحمن الشهري',
              patientMrn: 'MRN-2026-9021',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('رب الأسرة: عبدالرحمن الشهري'), findsOneWidget);
      expect(find.text('MRN-2026-9021'), findsOneWidget);
      expect(find.text('3 أفراد مسجلين'), findsOneWidget);
      expect(find.text('محمد الشهري'), findsOneWidget);
      expect(find.text('سارة القحطاني'), findsOneWidget);
      expect(find.text('فهد الشهري'), findsOneWidget);
      expect(find.text('والد'), findsOneWidget);
      expect(find.text('زوجة'), findsOneWidget);
      expect(find.text('ابن'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Opens add dependent sheet, validates, and adds new dependent', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: FamilyMembersScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('إضافة تابع جديد'));
      await tester.pumpAndSettle();

      expect(find.text('إضافة تابع جديد للملف العائلي'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'اسم التابع بالكامل'),
        'نورة الشهري',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'رقم الهوية الوطنية / الإقامة'),
        '1133557799',
      );

      final saveBtn = find.text('حفظ التابع في الملف العائلي');
      await tester.ensureVisible(saveBtn);
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(find.text('نورة الشهري'), findsOneWidget);
      expect(find.text('4 أفراد مسجلين'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Tapping book clinic service for dependent navigates cleanly', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: FamilyMembersScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final bookBtn = find.text('حجز زيارة منزلية').first;
      await tester.ensureVisible(bookBtn);
      await tester.tap(bookBtn);
      await tester.pumpAndSettle();

      expect(find.byType(BookAppointmentScreen), findsOneWidget);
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
              child: FamilyMembersScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}

