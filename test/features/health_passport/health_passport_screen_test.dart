import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:enaya_home_care/core/error/failures.dart';
import 'package:enaya_home_care/features/health_passport/domain/entities/health_passport_entity.dart';
import 'package:enaya_home_care/features/health_passport/domain/entities/patient_allergy_entity.dart';
import 'package:enaya_home_care/features/health_passport/domain/repositories/health_passport_repository.dart';
import 'package:enaya_home_care/features/health_passport/presentation/cubit/health_passport_cubit.dart';
import 'package:enaya_home_care/features/health_passport/presentation/views/health_passport_screen.dart';

class FakeHealthPassportRepository implements HealthPassportRepository {
  @override
  Future<Either<Failure, HealthPassportEntity>> getHealthPassport({
    String? mrn,
    String? phone,
  }) async {
    return const Right(
      HealthPassportEntity(
        patientId: 101,
        patientName: 'عبدالرحمن الشهري',
        patientMrn: 'MRN-2026-9021',
        nationalId: '1084529310',
        birthDate: '1964-05-18',
        bloodGroup: 'A+',
        emergencyContact: 'خالد الشهري - 0509876543',
        qrVerificationCode: 'ENAYA-HP-MRN-2026-9021-2026',
        chronicConditions: [
          'ارتفاع ضغط الدم',
          'السكري من النوع الثاني',
        ],
        allergies: [
          PatientAllergyEntity(
            id: 1001,
            name: 'البنسلين (Penicillin)',
            allergyType: AllergyType.drug,
            severity: AllergySeverity.severe,
            reaction: 'ضيق تنفس وطفح جلدي',
            diagnosedDate: '2024-03-12',
            notes: 'يمنع صرف جميع مشتقات البنسلين.',
          ),
        ],
        activeMedications: [
          'أملوديبين 5 ملغ',
          'ميتفورمين 500 ملغ',
        ],
        latestVitals: {
          'blood_pressure': '124/78 mmHg',
        },
        approvedVaccinations: [
          'لقاح الإنفلونزا الرباعي',
        ],
        downloadUrl: '/api/homecare/health-passport/download?mrn=MRN-2026-9021',
      ),
    );
  }

  @override
  Future<Either<Failure, String>> downloadHealthPassportDocument({
    String? mrn,
  }) async {
    return const Right('ENAYA-HP-MRN-2026-9021-2026');
  }
}

void main() {
  Widget buildTestWidget(HealthPassportCubit cubit) {
    return MaterialApp(
      home: HealthPassportScreen(
        patientId: 101,
        patientName: 'عبدالرحمن الشهري',
        patientMrn: 'MRN-2026-9021',
        cubitOverride: cubit,
      ),
    );
  }

  testWidgets('displays patient header, digital passport card, and allergies',
      (WidgetTester tester) async {
    final cubit =
        HealthPassportCubit(repository: FakeHealthPassportRepository());
    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    expect(find.text('عبدالرحمن الشهري'), findsOneWidget);
    expect(find.text('MRN-2026-9021'), findsOneWidget);
    expect(find.text('A+'), findsOneWidget);
    expect(find.text('بطاقة الجواز الصحي الرقمية'), findsOneWidget);
    expect(find.text('البنسلين (Penicillin)'), findsOneWidget);
  });

  testWidgets('displays drug allergy details and clinical warnings',
      (WidgetTester tester) async {
    final cubit =
        HealthPassportCubit(repository: FakeHealthPassportRepository());
    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    expect(find.text('شديدة وخطيرة'), findsOneWidget);
    expect(find.textContaining('ضيق تنفس وطفح جلدي'), findsOneWidget);
    expect(find.text('يمنع صرف جميع مشتقات البنسلين.'), findsOneWidget);
    expect(find.text('أملوديبين 5 ملغ'), findsOneWidget);
  });

  testWidgets('opens official report preview dialog with QR verification',
      (WidgetTester tester) async {
    final cubit =
        HealthPassportCubit(repository: FakeHealthPassportRepository());
    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    final exportBtn = find.byKey(const Key('export_health_passport_button'));
    await tester.ensureVisible(exportBtn);
    await tester.tap(exportBtn);
    await tester.pumpAndSettle();

    expect(find.text('معاينة الجواز الصحي المعتمد'), findsOneWidget);
    expect(find.text('ENAYA-HP-MRN-2026-9021-2026'), findsWidgets);
    expect(find.text('مشاركة'), findsOneWidget);
    expect(find.text('طباعة'), findsOneWidget);
  });

  testWidgets('zero overflow on 320x640 screen with 1.5x text scale',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final cubit =
        HealthPassportCubit(repository: FakeHealthPassportRepository());
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(320, 640),
          textScaler: TextScaler.linear(1.5),
        ),
        child: buildTestWidget(cubit),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('عبدالرحمن الشهري'), findsOneWidget);
  });
}

