import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:enaya_home_care/core/network/api_client.dart';
import 'package:enaya_home_care/features/auth/domain/entities/hospital_user_entity.dart';
import 'package:enaya_home_care/features/home_care/domain/models/home_care_visit_model.dart';
import 'package:enaya_home_care/features/home_care/presentation/views/field/field_trip_screen.dart';
import 'package:enaya_home_care/features/home_care/presentation/views/field/vitals_entry_sheet.dart';
import 'package:enaya_home_care/features/home_care/presentation/views/field/driver_field_trips_view.dart';
import 'package:enaya_home_care/features/home_care/presentation/views/location_picker_sheet.dart';
import 'package:enaya_home_care/features/home_care/presentation/views/patient_field_tracking_dialog.dart';
import 'package:enaya_home_care/features/home_care/data/services/google_maps_route_service.dart';

void main() {
  group('HomeCareVisitModel & HomeCareVitals Tests', () {
    test('HomeCareVitals calculations and labels', () {
      const vitals = HomeCareVitals(
        systolic: 120,
        diastolic: 80,
        heartRate: 72,
        spo2: 99,
        temperature: 36.6,
        bloodSugar: 105,
      );

      expect(vitals.bloodPressureLabel, '120 / 80 ملم زئبق');
      expect(vitals.isEmpty, false);

      final json = vitals.toJson();
      expect(json['systolic'], 120);
      expect(json['spo2'], 99);

      final fromJson = HomeCareVitals.fromJson(json);
      expect(fromJson.heartRate, 72);
      expect(fromJson.temperature, 36.6);

      const emptyVitals = HomeCareVitals();
      expect(emptyVitals.isEmpty, true);
      expect(emptyVitals.bloodPressureLabel, '-- / --');
    });

    test('HomeCareVisitModel status transitions and sample visits', () {
      final visits = HomeCareVisitModel.sampleVisits();
      expect(visits.length, greaterThanOrEqualTo(3));

      final visit = visits.first;
      expect(visit.visitNumber, 'HC-2026-0412');
      expect(visit.fullAddress, contains('حي الملقا'));

      final updated = visit.copyWith(status: HomeCareVisitStatus.completed);
      expect(updated.status, HomeCareVisitStatus.completed);
      expect(updated.status.label, 'مكتملة وموثقة');
      expect(updated.status.toApiString(), 'completed');
    });
  });

  group('Field Screens Widget Tests', () {
    const driverUser = HospitalUserEntity(
      id: 3,
      name: 'أحمد العنزي',
      phone: '0543322110',
      role: UserRole.driver,
      licenseNumber: 'DRV-KSA-88301',
    );

    const nurseUser = HospitalUserEntity(
      id: 2,
      name: 'أ. مريم السالم',
      phone: '0559876543',
      role: UserRole.nurse,
      licenseNumber: 'NUR-KSA-44109',
    );

    const doctorUser = HospitalUserEntity(
      id: 1,
      name: 'د. خالد القحطاني',
      phone: '0501234567',
      role: UserRole.doctor,
      licenseNumber: 'DOC-KSA-99482',
    );

    testWidgets('DriverFieldTripsView renders list of scheduled ambulance trips', (tester) async {
      final mockApi = ApiClient(
        client: MockClient((_) async => http.Response(
              jsonEncode({
                'ok': true,
                'visits': [
                  {
                    'id': 412,
                    'visit_number': 'HC-2026-0412',
                    'patient_name': 'عبدالله الشهري',
                    'service_name': 'تمريض منزلي',
                    'state': 'assigned',
                    'district': 'حي الملقا',
                    'street': 'طريق أنس بن مالك',
                    'latitude': 24.7958,
                    'longitude': 46.6190,
                    'scheduled_date': '2026-12-26',
                    'scheduled_time': '10:00 ص',
                  },
                ],
              }),
              200,
              headers: {'content-type': 'application/json; charset=utf-8'},
            )),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: DriverFieldTripsView(user: driverUser, apiClient: mockApi),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('رحلات نقل الطاقم اليوم'), findsOneWidget);
      expect(find.text('أحمد العنزي'), findsOneWidget);
      expect(find.textContaining('رحلات اليوم المجدولة'), findsOneWidget);
      expect(find.text('HC-2026-0412'), findsOneWidget);
    });

    testWidgets('FieldTripScreen renders Driver view with Google Maps and hides sensitive diagnosis', (tester) async {
      final visit = HomeCareVisitModel.sampleVisits().first;

      await tester.pumpWidget(
        MaterialApp(
          home: FieldTripScreen(
            initialVisit: visit,
            currentUser: driverUser,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Navigation & Maps
      expect(find.text('بدء الملاحة الحية المباشرة (In-App Turn-by-Turn 3D)'), findsOneWidget);
      expect(find.text('موقع المريض'), findsOneWidget);
      expect(find.text('مستفيد الرعاية المنزلية'), findsOneWidget);

      // PDPL Protection: driver does not see chronic diseases section
      expect(find.text('الأمراض المزمنة المسجلة:'), findsNothing);
      expect(find.text('العلامات الحيوية الميدانية'), findsNothing);
    });

    testWidgets('FieldTripScreen renders Nurse view with Vitals & Clinical notes', (tester) async {
      final visit = HomeCareVisitModel.sampleVisits().first;

      await tester.pumpWidget(
        MaterialApp(
          home: FieldTripScreen(
            initialVisit: visit,
            currentUser: nurseUser,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Nurse sees clinical vitals and patient diseases
      expect(find.text('العلامات الحيوية الميدانية'), findsOneWidget);
      expect(find.text('الأمراض المزمنة المسجلة:'), findsOneWidget);
      expect(find.text('السكري من النوع الثاني'), findsOneWidget);
    });

    testWidgets('FieldTripScreen renders Doctor view with assessment and referral buttons', (tester) async {
      final visit = HomeCareVisitModel.sampleVisits()[1];

      await tester.pumpWidget(
        MaterialApp(
          home: FieldTripScreen(
            initialVisit: visit,
            currentUser: doctorUser,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('التقييم والوصفة'), findsOneWidget);
      expect(find.text('تصعيد طارئ'), findsOneWidget);
    });

    testWidgets('VitalsEntrySheet renders and triggers save with valid values', (tester) async {
      HomeCareVitals? savedVitals;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: VitalsEntrySheet(
              initialVitals: const HomeCareVitals(systolic: 120, diastolic: 80),
              onSave: (v) => savedVitals = v,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('تسجيل وتحديث العلامات الحيوية'), findsOneWidget);
      expect(find.text('حفظ القياسات الحيوية'), findsOneWidget);

      await tester.tap(find.text('حفظ القياسات الحيوية'));
      await tester.pumpAndSettle();

      expect(savedVitals, isNotNull);
      expect(savedVitals?.systolic, 120);
      expect(savedVitals?.diastolic, 80);
    });

    testWidgets('FieldTripScreen responsive on narrow 320px screen without overflow', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final visit = HomeCareVisitModel.sampleVisits().first;

      await tester.pumpWidget(
        MaterialApp(
          home: FieldTripScreen(
            initialVisit: visit,
            currentUser: doctorUser,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    testWidgets('LocationPickerSheet renders map canvas and saves custom address', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: LocationPickerSheet(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('تحديد موقع المنزل على الخريطة'), findsOneWidget);
      expect(find.text('موقعي الحالي'), findsOneWidget);
      expect(find.text('تأكيد وحفظ العنوان لطلب الخدمة'), findsOneWidget);
      expect(find.text('حي الملقا'), findsWidgets);
    });

    testWidgets('PatientFieldTrackingDialog renders live tracking interface correctly', (tester) async {
      final visit = HomeCareVisitModel.sampleVisits().first;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PatientFieldTrackingDialog(visit: visit),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('تتبع وصول الطاقم الطبي'), findsOneWidget);
      expect(find.text('الفريق في الطريق إلى منزلك'), findsOneWidget);
      expect(find.text('جاري التنقل'), findsOneWidget);
      expect(find.byIcon(Icons.phone_rounded), findsOneWidget);
    });
  });

  group('GoogleMapsRouteService Tests', () {
    test('GoogleMapsRouteService decodes polyline accurately', () {
      // Known Google Maps encoded polyline: "_p~iF~ps|U_ulLnnqC_mqNvxq`@"
      // Points: (38.5, -120.2), (40.7, -120.95), (43.252, -126.453)
      const encoded = '_p~iF~ps|U_ulLnnqC_mqNvxq`@';
      final decoded = GoogleMapsRouteService.decodePolyline(encoded);
      expect(decoded.length, 3);
      expect(decoded[0].latitude, closeTo(38.5, 0.001));
      expect(decoded[0].longitude, closeTo(-120.2, 0.001));
      expect(decoded[1].latitude, closeTo(40.7, 0.001));
      expect(decoded[1].longitude, closeTo(-120.95, 0.001));
    });
  });
}
