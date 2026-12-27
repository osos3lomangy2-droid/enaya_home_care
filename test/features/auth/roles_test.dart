import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:enaya_home_care/core/di/injection_container.dart';
import 'package:enaya_home_care/core/error/exceptions.dart';
import 'package:enaya_home_care/core/localization/app_strings.dart';
import 'package:enaya_home_care/core/theme/app_settings_cubit.dart';
import 'package:enaya_home_care/features/auth/domain/entities/hospital_user_entity.dart';
import 'package:enaya_home_care/features/auth/data/models/hospital_user_model.dart';
import 'package:enaya_home_care/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:http/http.dart' as http;
import 'package:enaya_home_care/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

void main() {
  setUpAll(() async {
    AppStrings.setLocale(true);
    await initDependencyInjection();
  });

  tearDownAll(() {
    sl.reset();
  });

  group('Role System Entity & Model Tests', () {
    test('UserRole labels and fromString parsing', () {
      expect(UserRole.fromString('doctor'), equals(UserRole.doctor));
      expect(UserRole.fromString('DOCTOR'), equals(UserRole.doctor));
      expect(UserRole.fromString('nurse'), equals(UserRole.nurse));
      expect(UserRole.fromString('patient'), equals(UserRole.patient));
      expect(UserRole.fromString(null), equals(UserRole.patient));

      expect(UserRole.doctor.label, equals('طبيب معالج'));
      expect(UserRole.nurse.label, equals('طاقم التمريض'));
      expect(UserRole.patient.label, equals('مريض'));
    });

    test('HospitalUserModel fromJson parses doctor role correctly', () {
      final json = {
        'id': 4,
        'name': 'د. خالد القحطاني',
        'phone': '0501234567',
        'role': 'doctor',
        'specialization': 'geriatric',
        'specialization_label': 'طب المسنين والرعاية الممتدة',
        'department': 'extended_care',
        'department_label': 'الرعاية الممتدة',
        'license_number': 'DOC-12345',
      };

      final model = HospitalUserModel.fromJson(json);
      expect(model.id, equals(4));
      expect(model.isDoctor, isTrue);
      expect(model.isNurse, isFalse);
      expect(model.isPatient, isFalse);
      expect(model.specializationLabel, equals('طب المسنين والرعاية الممتدة'));
    });

    test('HospitalUserModel fromJson parses nurse role correctly', () {
      final json = {
        'id': 10,
        'name': 'أ. مريم السالم',
        'phone': '0559876543',
        'role': 'nurse',
        'department': 'extended_care',
        'department_label': 'قسم الرعاية الممتدة',
        'shift': 'morning',
        'shift_label': 'وردية صباحية',
        'license_number': 'NUR-98765',
      };

      final model = HospitalUserModel.fromJson(json);
      expect(model.id, equals(10));
      expect(model.isDoctor, isFalse);
      expect(model.isNurse, isTrue);
      expect(model.shiftLabel, equals('وردية صباحية'));
    });
  });

  group('DashboardScreen Adaptive Role Widget Tests', () {
    testWidgets('Doctor sees doctor tabs and doctor banner', (tester) async {
      final doctorUser = HospitalUserEntity(
        id: 4,
        name: 'د. خالد القحطاني',
        phone: '0501234567',
        role: UserRole.doctor,
        specializationLabel: 'استشاري طب المسنين',
        departmentLabel: 'الرعاية الممتدة',
      );

      tester.view.physicalSize = const Size(1024 * 2.0, 768 * 2.0);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider(
            create: (_) => AppSettingsCubit(),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: DashboardScreen(user: doctorUser),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('لوحة متابعة الطبيب المنزلي'), findsWidgets);
      expect(find.text('د. خالد القحطاني'), findsWidgets);
      expect(find.text('زيارات اليوم'), findsOneWidget);
    });

    testWidgets('Nurse sees nurse station and vitals station', (tester) async {
      final nurseUser = HospitalUserEntity(
        id: 10,
        name: 'أ. مريم السالم',
        phone: '0559876543',
        role: UserRole.nurse,
        departmentLabel: 'قسم التمريض المنزلي',
        shiftLabel: 'وردية صباحية',
      );

      tester.view.physicalSize = const Size(1024 * 2.0, 768 * 2.0);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider(
            create: (_) => AppSettingsCubit(),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: DashboardScreen(user: nurseUser),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('لوحة التمريض المنزلي'), findsWidgets);
      expect(find.text('أ. مريم السالم'), findsWidgets);
      expect(find.text('تسجيل قراءة حيوية جديدة للمريض'), findsOneWidget);
    });

    testWidgets('Doctor on Mobile Screen has doctor appbar, role badge, and doctor overview', (tester) async {
      final doctorUser = HospitalUserEntity(
        id: 4,
        name: 'د. خالد القحطاني',
        phone: '0501234567',
        role: UserRole.doctor,
        specializationLabel: 'طبيب رعاية منزلية',
        departmentLabel: 'الرعاية المنزلية',
      );

      tester.view.physicalSize = const Size(390 * 2.0, 844 * 2.0);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider(
            create: (_) => AppSettingsCubit(),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: DashboardScreen(user: doctorUser),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('لوحة متابعة الطبيب المنزلي'), findsWidgets);
      expect(find.text('طبيب'), findsWidgets);
      expect(find.text('زيارات اليوم'), findsOneWidget);
    });

    testWidgets('Nurse on Mobile Screen has nurse appbar, role badge, and shift station', (tester) async {
      final nurseUser = HospitalUserEntity(
        id: 10,
        name: 'أ. مريم السالم',
        phone: '0559876543',
        role: UserRole.nurse,
        departmentLabel: 'قسم التمريض المنزلي',
        shiftLabel: 'وردية صباحية',
      );

      tester.view.physicalSize = const Size(390 * 2.0, 844 * 2.0);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider(
            create: (_) => AppSettingsCubit(),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: DashboardScreen(user: nurseUser),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('لوحة التمريض المنزلي'), findsWidgets);
      expect(find.text('تمريض'), findsWidgets);
      expect(find.text('تسجيل قراءة حيوية جديدة للمريض'), findsOneWidget);
    });

    testWidgets('Role Switcher Bottom Sheet works and switches interface immediately', (tester) async {
      final nurseUser = HospitalUserEntity(
        id: 10,
        name: 'أ. مريم السالم',
        phone: '0559876543',
        role: UserRole.nurse,
        departmentLabel: 'قسم التمريض المنزلي',
      );

      tester.view.physicalSize = const Size(390 * 2.0, 844 * 2.0);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider(
            create: (_) => AppSettingsCubit(),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: DashboardScreen(user: nurseUser),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Initially nurse
      expect(find.text('تمريض'), findsWidgets);

      // Tap on role badge to open switcher
      await tester.tap(find.text('تمريض').first);
      await tester.pumpAndSettle();

      // Check bottom sheet options
      expect(find.text('تبديل صلاحية العرض السريع'), findsOneWidget);
      expect(find.text('واجهة الطبيب المنزلي'), findsOneWidget);
      expect(find.text('واجهة طاقم التمريض المنزلي'), findsOneWidget);

      // Tap on Doctor option
      await tester.tap(find.text('واجهة الطبيب المنزلي'));
      await tester.pumpAndSettle();

      // Now the screen should have transformed to Doctor view!
      expect(find.text('لوحة متابعة الطبيب المنزلي'), findsWidgets);
      expect(find.text('زيارات اليوم'), findsOneWidget);
    });

    testWidgets('Driver sees field trips and patients map header', (tester) async {
      final driverUser = const HospitalUserEntity(
        id: 3,
        name: 'أحمد العنزي (فريق ميداني 04)',
        phone: '0543322110',
        role: UserRole.driver,
        specializationLabel: 'مسؤول توصيل وزيارات ميدانية',
        departmentLabel: 'قسم التوصيل والزيارات المنزلية',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider(
            create: (_) => AppSettingsCubit(),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: DashboardScreen(user: driverUser),
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('مهام التوصيل والزيارات الميدانية'), findsWidgets);
    });
  });

  group('Email and Phone Multi-Role Login Resolution Tests', () {
    http.Client mockRoleClient(String role, String name, String identifier) {
      return MockClient((req) async => http.Response(
            jsonEncode({
              'status': 'success',
              'role': role,
              'token': 'test-token-$role',
              'user': {
                'id': 10,
                'name': name,
                'phone': identifier,
                'role': role,
              },
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          ));
    }

    test('AuthRemoteDataSourceImpl resolves Doctor from server response', () async {
      final ds = AuthRemoteDataSourceImpl(
        client: mockRoleClient('doctor', 'د. خالد القحطاني', 'doctor@enaya.com'),
      );
      final user = await ds.loginOrRegister(phone: 'doctor@enaya.com');
      expect(user.role, equals(UserRole.doctor));
      expect(user.isDoctor, isTrue);
      expect(user.name, contains('خالد'));
    });

    test('AuthRemoteDataSourceImpl resolves Nurse from server response', () async {
      final ds = AuthRemoteDataSourceImpl(
        client: mockRoleClient('nurse', 'أ. مريم السالم', 'nurse@enaya.com'),
      );
      final user = await ds.loginOrRegister(phone: 'nurse@enaya.com');
      expect(user.role, equals(UserRole.nurse));
      expect(user.isNurse, isTrue);
      expect(user.name, contains('مريم'));
    });

    test('AuthRemoteDataSourceImpl resolves Ambulance Driver from server response', () async {
      final ds = AuthRemoteDataSourceImpl(
        client: mockRoleClient('driver', 'أحمد العنزي', 'driver@enaya.com'),
      );
      final user = await ds.loginOrRegister(phone: 'driver@enaya.com');
      expect(user.role, equals(UserRole.driver));
      expect(user.isDriver, isTrue);
      expect(user.name, contains('العنزي'));
    });

    test('AuthRemoteDataSourceImpl resolves Physio and Caregiver roles and rejects offline bypass', () async {
      final physioDs = AuthRemoteDataSourceImpl(
        client: mockRoleClient('physio', 'د. عمر الغامدي', 'physio@alalameya.com'),
      );
      final physio = await physioDs.loginOrRegister(phone: 'physio@alalameya.com');
      expect(physio.role, equals(UserRole.physio));
      expect(physio.isPhysio, isTrue);

      final caregiverDs = AuthRemoteDataSourceImpl(
        client: mockRoleClient('caregiver', 'أ. أميرة الحربي', 'caregiver@alalameya.com'),
      );
      final caregiver = await caregiverDs.loginOrRegister(phone: 'caregiver@alalameya.com');
      expect(caregiver.role, equals(UserRole.caregiver));
      expect(caregiver.isCaregiver, isTrue);

      final offlineDs = AuthRemoteDataSourceImpl(
        client: MockClient((_) async => http.Response('{"error":"offline"}', 503)),
      );
      expect(
        () => offlineDs.loginOrRegister(phone: '0550000000'),
        throwsA(isA<ServerException>()),
      );
    });
  });
}
