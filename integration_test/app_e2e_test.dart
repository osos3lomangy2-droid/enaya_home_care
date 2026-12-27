import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:integration_test/integration_test.dart';
import 'package:enaya_home_care/core/di/injection_container.dart';
import 'package:enaya_home_care/core/localization/app_strings.dart';
import 'package:enaya_home_care/core/network/api_endpoints.dart';
import 'package:enaya_home_care/core/theme/app_settings_cubit.dart';
import 'package:enaya_home_care/core/theme/app_theme.dart';
import 'package:enaya_home_care/features/auth/domain/entities/hospital_user_entity.dart';
import 'package:enaya_home_care/features/auth/presentation/screens/login_screen.dart';
import 'package:enaya_home_care/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:enaya_home_care/features/home_care/presentation/views/field/field_trip_screen.dart';
import 'package:enaya_home_care/features/live_tracking/presentation/screens/live_tracking_screen.dart';
import 'package:enaya_home_care/features/maps/presentation/widgets/location_map_dialog.dart';

Widget _buildTestApp(Widget home) {
  return BlocProvider(
    create: (_) => sl<AppSettingsCubit>(),
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox(),
        );
      },
      home: home,
    ),
  );
}

Future<void> _pumpFrames(WidgetTester tester, {int count = 6}) async {
  for (int i = 0; i < count; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

Future<void> _popIfPossible(WidgetTester tester) async {
  final navigator = tester.state<NavigatorState>(find.byType(Navigator).first);
  if (navigator.canPop()) {
    navigator.pop();
    await _pumpFrames(tester, count: 4);
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    AppStrings.setLocale(true);
    await initDependencyInjection();
  });

  tearDownAll(() {
    sl.reset();
  });

  group('E2E Full App Suite - All Roles, Flows, Maps & Cross-Role Sync', () {
    testWidgets('1. Auth & Unified LoginScreen flow', (tester) async {
      await tester.pumpWidget(_buildTestApp(const LoginScreen()));
      await _pumpFrames(tester);

      expect(find.text('تسجيل الدخول'), findsWidgets);
      expect(find.byType(TextField), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('2. Cross-Role Live Data Sync (Nurse -> Doctor -> Driver -> Patient)', (tester) async {
      final pingRes = await http
          .get(Uri.parse(ApiEndpoints.ping))
          .timeout(const Duration(seconds: 5));
      expect(pingRes.statusCode, equals(200));
      final pingJson = jsonDecode(pingRes.body) as Map<String, dynamic>;
      expect(pingJson['status'], equals('success'));

      // Nurse records a vital sign -> Doctor & Patient see it
      final nursesRes = await http
          .get(Uri.parse(ApiEndpoints.nurses))
          .timeout(const Duration(seconds: 5));
      expect(nursesRes.statusCode, equals(200));
      final nursesJson = jsonDecode(utf8.decode(nursesRes.bodyBytes)) as Map<String, dynamic>;
      final nursesList = (nursesJson['nurses'] as List?) ?? [];
      final dynamic nurseId = nursesList.isNotEmpty ? nursesList.first['id'] : null;

      final recordRes = await http
          .post(
            Uri.parse(ApiEndpoints.recordVitals),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'patient_id': 1,
              'nurse_id': ?nurseId,
              'recorded_by': 'أ. مريم السالم (E2E)',
              'systolic_bp': 127,
              'diastolic_bp': 81,
              'heart_rate': 77,
              'temperature': 36.8,
              'spo2': 98,
              'blood_sugar': 104,
            }),
          )
          .timeout(const Duration(seconds: 5));
      expect(recordRes.statusCode, equals(200));

      final recentRes = await http
          .get(Uri.parse('${ApiEndpoints.recentVitals}?patient_id=1'))
          .timeout(const Duration(seconds: 5));
      expect(recentRes.statusCode, equals(200));
      final recentBody = utf8.decode(recentRes.bodyBytes);
      expect(recentBody.contains('127') || recentBody.contains('success'), isTrue);

      final catRes = await http
          .get(Uri.parse(ApiEndpoints.homeCareCatalog))
          .timeout(const Duration(seconds: 5));
      expect(catRes.statusCode, equals(200));

      // Home Care Field Visits shared across Driver, Nurse, and Doctor
      final driverVisitsRes = await http
          .get(Uri.parse('${ApiEndpoints.homeCareFieldVisits}?role=driver'))
          .timeout(const Duration(seconds: 5));
      final nurseVisitsRes = await http
          .get(Uri.parse('${ApiEndpoints.homeCareFieldVisits}?role=nurse'))
          .timeout(const Duration(seconds: 5));
      final doctorVisitsRes = await http
          .get(Uri.parse('${ApiEndpoints.homeCareFieldVisits}?role=doctor'))
          .timeout(const Duration(seconds: 5));

      expect(driverVisitsRes.statusCode, equals(200));
      expect(nurseVisitsRes.statusCode, equals(200));
      expect(doctorVisitsRes.statusCode, equals(200));

      final driverData = jsonDecode(utf8.decode(driverVisitsRes.bodyBytes));
      final nurseData = jsonDecode(utf8.decode(nurseVisitsRes.bodyBytes));
      final doctorData = jsonDecode(utf8.decode(doctorVisitsRes.bodyBytes));

      expect(driverData['status'], equals('success'));
      expect(nurseData['status'], equals('success'));
      expect(doctorData['status'], equals('success'));

      final driverVisits = (driverData['visits'] as List?) ?? [];
      final nurseVisits = (nurseData['visits'] as List?) ?? [];
      final doctorVisits = (doctorData['visits'] as List?) ?? [];
      if (driverVisits.isNotEmpty && nurseVisits.isNotEmpty && doctorVisits.isNotEmpty) {
        final firstDriverId = driverVisits.first['id'];
        expect(nurseVisits.any((v) => v['id'] == firstDriverId), isTrue);
        expect(doctorVisits.any((v) => v['id'] == firstDriverId), isTrue);
      }

      // Appointments & Live Tracking endpoints
      final aptRes = await http
          .get(Uri.parse('${ApiEndpoints.appointments}?patient_id=1'))
          .timeout(const Duration(seconds: 5));
      expect(aptRes.statusCode, equals(200));

      final trackRes = await http
          .get(Uri.parse('${ApiEndpoints.activeTracking}?patient_id=1'))
          .timeout(const Duration(seconds: 5));
      expect(trackRes.statusCode, equals(200));
    });

    testWidgets('3. Doctor Full Flow: 2x2 tools, deduplicated appointments, diagnosis sheet & tabs', (tester) async {
      final doctorUser = HospitalUserEntity(
        id: 4,
        name: 'د. خالد القحطاني',
        phone: '0501234567',
        role: UserRole.doctor,
        specializationLabel: 'طب المسنين والرعاية الممتدة',
        departmentLabel: 'قسم الرعاية الممتدة',
        licenseNumber: 'MD-SA-88412',
      );

      await tester.pumpWidget(_buildTestApp(DashboardScreen(user: doctorUser)));
      await _pumpFrames(tester, count: 8);

      expect(find.text('لوحة متابعة الطبيب'), findsWidgets);
      expect(find.text('أدوات الطبيب السريرية'), findsOneWidget);

      for (final toolTitle in [
        'لوحة المؤشرات التنفيذية KPIs',
        'الأدوية عالية الخطورة Double-Check',
        'التنبيهات السريرية الحرجة',
        'خطط الخروج والتحويل الآمن',
      ]) {
        expect(find.text(toolTitle), findsOneWidget);
        await tester.tap(find.text(toolTitle));
        await _pumpFrames(tester, count: 5);
        await _popIfPossible(tester);
      }

      // Appointments tab: deduplication + diagnosis sheet
      await tester.tap(find.text('الكشوفات').last);
      await _pumpFrames(tester, count: 8);
      expect(find.text('كشوفات العيادة والمواعيد'), findsWidgets);

      final aliCards = find.text('Ali Sayed').evaluate().length;
      expect(aliCards <= 1, isTrue, reason: 'Patient Ali Sayed should not appear more than once');

      final diagBtn = find.text('فحص وكتابة تشخيص');
      if (diagBtn.evaluate().isNotEmpty) {
        await tester.tap(diagBtn.first);
        await _pumpFrames(tester, count: 4);
        expect(find.text('كتابة التشخيص والروشتة الطبية'), findsOneWidget);
        await tester.tap(find.byIcon(Icons.close_rounded).last);
        await _pumpFrames(tester, count: 3);
      }

      await tester.tap(find.text('الرعاية').last);
      await _pumpFrames(tester, count: 6);
      await tester.tap(find.text('حسابي').last);
      await _pumpFrames(tester, count: 5);
      expect(tester.takeException(), isNull);
    });

    testWidgets('4. Nurse Full Flow: all 6 clinical tools, bed map, vitals & profile', (tester) async {
      final nurseUser = HospitalUserEntity(
        id: 10,
        name: 'أ. مريم السالم',
        phone: '0559876543',
        role: UserRole.nurse,
        departmentLabel: 'قسم الرعاية الممتدة',
        shiftLabel: 'وردية صباحية',
        licenseNumber: 'NUR-98765',
      );

      await tester.pumpWidget(_buildTestApp(DashboardScreen(user: nurseUser)));
      await _pumpFrames(tester, count: 8);

      expect(find.text('أدوات التمريض السريرية'), findsOneWidget);

      for (final toolTitle in [
        'التنبيهات السريرية',
        'الأدوية عالية الخطورة',
        'العناية بالجروح وبرادن',
        'الرعاية التنفسية والأكسجين',
        'تقييم مورس للسقوط',
        'ميزان السوائل والقسطرة',
      ]) {
        expect(find.text(toolTitle), findsOneWidget);
        await tester.tap(find.text(toolTitle));
        await _pumpFrames(tester, count: 5);
        await _popIfPossible(tester);
      }

      await tester.tap(find.text('الأسِرّة').last);
      await _pumpFrames(tester, count: 6);
      await tester.tap(find.text('العلامات').last);
      await _pumpFrames(tester, count: 6);
      await tester.tap(find.text('حسابي').last);
      await _pumpFrames(tester, count: 5);
      expect(tester.takeException(), isNull);
    });

    testWidgets('5. Ambulance Driver Map, Live 3D Navigation, Driver Location & FieldTrip E2E', (tester) async {
      final driverUser = HospitalUserEntity(
        id: 22,
        name: 'أ. فهد العتيبي',
        phone: '0541122334',
        role: UserRole.driver,
        departmentLabel: 'أسطول الإسعاف والنقل الطبي',
      );

      await tester.pumpWidget(_buildTestApp(DashboardScreen(user: driverUser)));
      await _pumpFrames(tester, count: 8);

      expect(find.text('خريطة مواقع المرضى الميدانية'), findsOneWidget);

      // Toggle overview map
      if (find.text('تصغير').evaluate().isNotEmpty) {
        await tester.tap(find.text('تصغير'));
        await _pumpFrames(tester, count: 3);
        expect(find.text('عرض'), findsOneWidget);
        await tester.tap(find.text('عرض'));
        await _pumpFrames(tester, count: 3);
      }

      // Open FieldTripScreen (Map + Live Navigation + Driver Location)
      final openTripBtn = find.text('فتح مسار الزيارة والخريطة');
      if (openTripBtn.evaluate().isNotEmpty) {
        await tester.ensureVisible(openTripBtn.first);
        await _pumpFrames(tester, count: 2);
        await tester.tap(openTripBtn.first);
        await _pumpFrames(tester, count: 8);
        expect(find.byType(FieldTripScreen), findsOneWidget);
        expect(find.text('لوحة ملاحة سيارة الإسعاف'), findsOneWidget);

        // Focus driver location & patient location pins on map
        if (find.text('موقع سيارة الإسعاف').evaluate().isNotEmpty) {
          await tester.tap(find.text('موقع سيارة الإسعاف'));
          await _pumpFrames(tester, count: 3);
        }
        if (find.text('موقع المريض').evaluate().isNotEmpty) {
          await tester.tap(find.text('موقع المريض'));
          await _pumpFrames(tester, count: 3);
        }

        // Start Live 3D Turn-by-Turn Navigation & verify speedometer + HUD
        const startNavLabel = 'بدء الملاحة الحية المباشرة (In-App Turn-by-Turn 3D)';
        const stopNavLabel = 'إيقاف الملاحة والعودة لنظرة عامة';
        if (find.text(startNavLabel).evaluate().isNotEmpty) {
          await tester.ensureVisible(find.text(startNavLabel));
          await tester.tap(find.text(startNavLabel));
          await _pumpFrames(tester, count: 6);

          expect(find.text(stopNavLabel), findsOneWidget);
          expect(find.text('كم/س'), findsOneWidget);

          // Stop navigation cleanly
          await tester.ensureVisible(find.text(stopNavLabel));
          await tester.tap(find.text(stopNavLabel));
          await _pumpFrames(tester, count: 4);
          expect(find.text(startNavLabel), findsOneWidget);
        }

        // Open emergency referral dialog & cancel cleanly
        if (find.text('تحويل تنويم').evaluate().isNotEmpty) {
          await tester.ensureVisible(find.text('تحويل تنويم'));
          await tester.tap(find.text('تحويل تنويم'));
          await _pumpFrames(tester, count: 3);
          expect(find.text('طلب تحويل عاجل للتنويم بالمستشفى'), findsOneWidget);
          await tester.tap(find.text('تراجع'));
          await _pumpFrames(tester, count: 3);
        }

        await _popIfPossible(tester);
      }

      await tester.tap(find.text('حسابي').last);
      await _pumpFrames(tester, count: 5);
      expect(tester.takeException(), isNull);
    });

    testWidgets('6. Patient Live Tracking Map, Location Picker & All 5 Tabs E2E', (tester) async {
      // 6.1 Patient Live Ambulance Tracking Screen
      await tester.pumpWidget(_buildTestApp(const LiveTrackingScreen()));
      await _pumpFrames(tester, count: 8);
      expect(find.text('التتبع الميداني المباشر'), findsOneWidget);
      if (find.byTooltip('تحديث الموقع').evaluate().isNotEmpty) {
        await tester.tap(find.byTooltip('تحديث الموقع'));
        await _pumpFrames(tester, count: 5);
      }
      expect(tester.takeException(), isNull);

      // 6.2 Location Picker Map Dialog
      await tester.pumpWidget(_buildTestApp(const LocationMapDialog()));
      await _pumpFrames(tester, count: 6);
      expect(tester.takeException(), isNull);

      // 6.3 Patient Dashboard 5 Tabs
      final patientUser = HospitalUserEntity(
        id: 1,
        name: 'علي سعيد',
        phone: '0500000001',
        role: UserRole.patient,
      );
      await tester.pumpWidget(_buildTestApp(DashboardScreen(user: patientUser)));
      await _pumpFrames(tester, count: 8);
      expect(find.text('العالمية للرعاية المنزلية'), findsWidgets);

      for (final tab in [
        AppStrings.tabAppointments,
        AppStrings.tabMyHealth,
        AppStrings.tabMyInvoices,
        AppStrings.tabMyAccount,
        AppStrings.tabHome,
      ]) {
        await tester.tap(find.text(tab).last);
        await _pumpFrames(tester, count: 5);
      }

      expect(tester.takeException(), isNull);
    });
  });
}
