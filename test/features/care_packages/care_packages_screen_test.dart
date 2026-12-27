import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:enaya_home_care/core/error/failures.dart';
import 'package:enaya_home_care/features/care_packages/domain/entities/care_package_entity.dart';
import 'package:enaya_home_care/features/care_packages/domain/entities/patient_package_entity.dart';
import 'package:enaya_home_care/features/care_packages/domain/repositories/care_packages_repository.dart';
import 'package:enaya_home_care/features/care_packages/presentation/cubit/care_packages_cubit.dart';
import 'package:enaya_home_care/features/care_packages/presentation/views/care_packages_screen.dart';

class FakeCarePackagesRepository implements CarePackagesRepository {
  final List<PatientPackageEntity> _patientPackages = [
    const PatientPackageEntity(
      id: 401,
      name: 'PKG/2026/00401',
      patientId: 1,
      patientName: 'عبدالرحمن الشهري',
      patientMrn: 'MRN-2026-9021',
      packageId: 101,
      packageName: 'باقة العلاج الطبيعي المنزلي - 10 جلسات',
      category: 'physio',
      categoryLabel: 'علاج طبيعي',
      totalSessions: 10,
      consumedSessions: 4,
      remainingSessions: 6,
      startDate: '2026-10-01',
      expiryDate: '2026-12-30',
      state: PatientPackageState.active,
      stateLabel: 'سارية ونشطة',
    ),
    const PatientPackageEntity(
      id: 315,
      name: 'PKG/2026/00315',
      patientId: 1,
      patientName: 'عبدالرحمن الشهري',
      patientMrn: 'MRN-2026-9021',
      packageId: 102,
      packageName: 'باقة التمريض المنزلي الشاملة - 5 جلسات',
      category: 'nursing',
      categoryLabel: 'تمريض منزلي',
      totalSessions: 5,
      consumedSessions: 5,
      remainingSessions: 0,
      startDate: '2026-07-01',
      expiryDate: '2026-08-30',
      state: PatientPackageState.completed,
      stateLabel: 'مكتملة ومستنفذة',
    ),
  ];

  final List<CarePackageEntity> _catalog = const [
    CarePackageEntity(
      id: 101,
      name: 'باقة العلاج الطبيعي المنزلي - 10 جلسات',
      category: 'physio',
      categoryLabel: 'علاج طبيعي',
      totalSessions: 10,
      price: 2200.0,
      discountPercentage: 15.0,
      validityDays: 90,
      description: 'برنامج تأهيلي متكامل بالمنزل بإشراف أخصائي علاج طبيعي.',
    ),
    CarePackageEntity(
      id: 103,
      name: 'باقة رعاية ما بعد العمليات - 8 جلسات',
      category: 'post_op',
      categoryLabel: 'رعاية ما بعد العمليات',
      totalSessions: 8,
      price: 1850.0,
      discountPercentage: 10.0,
      validityDays: 60,
      description: 'متابعة سريرية وتمريضية شاملة للتعافي بعد الجراحة.',
    ),
  ];

  @override
  Future<Either<Failure, ({List<PatientPackageEntity> patientPackages, List<CarePackageEntity> catalog})>>
      getCarePackages({
    int? patientId,
    String? phone,
    String? mrn,
  }) async {
    return Right((
      patientPackages: List.unmodifiable(_patientPackages),
      catalog: _catalog,
    ));
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> bookSession({
    required int patientPackageId,
    required String sessionDate,
    required String notes,
    required int currentConsumed,
    required int totalSessions,
  }) async {
    final nextConsumed = currentConsumed + 1;
    final nextRemaining = (totalSessions - nextConsumed).clamp(0, totalSessions);
    return Right({
      'patient_package_id': patientPackageId,
      'consumed_sessions': nextConsumed,
      'remaining_sessions': nextRemaining,
      'message': 'تم تأكيد حجز الجلسة من رصيد الباقة بنجاح',
    });
  }
}

void main() {
  Widget buildTestApp(CarePackagesCubit cubit, {double textScale = 1.0}) {
    return MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(
          size: const Size(320, 640),
          textScaler: TextScaler.linear(textScale),
        ),
        child: CarePackagesScreen(
          patientName: 'عبدالرحمن الشهري',
          patientMrn: 'MRN-2026-9021',
          cubit: cubit,
        ),
      ),
    );
  }

  testWidgets(
    'displays unified patient header, active care package and progress indicator',
    (tester) async {
      final cubit = CarePackagesCubit(repository: FakeCarePackagesRepository());
      addTearDown(cubit.close);

      await tester.pumpWidget(buildTestApp(cubit));
      await tester.pumpAndSettle();

      expect(find.text('عبدالرحمن الشهري'), findsOneWidget);
      expect(find.text('رقم الملف الطبي: MRN-2026-9021'), findsOneWidget);
      expect(
        find.text('باقة العلاج الطبيعي المنزلي - 10 جلسات'),
        findsOneWidget,
      );
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.text('4 من 10 مستهلكة، 6 متبقية'), findsOneWidget);
      expect(find.text('حجز جلسة من الرصيد المتبقي'), findsOneWidget);
    },
  );

  testWidgets(
    'filters between active packages, previous packages, and catalog',
    (tester) async {
      final cubit = CarePackagesCubit(repository: FakeCarePackagesRepository());
      addTearDown(cubit.close);

      await tester.pumpWidget(buildTestApp(cubit));
      await tester.pumpAndSettle();

      await tester.tap(find.text('باقاتي السابقة'));
      await tester.pumpAndSettle();

      expect(
        find.text('باقة التمريض المنزلي الشاملة - 5 جلسات'),
        findsOneWidget,
      );
      expect(find.text('5 من 5 مستهلكة، 0 متبقية'), findsOneWidget);

      await tester.tap(find.text('استعراض وشراء الباقات'));
      await tester.pumpAndSettle();

      expect(
        find.text('باقة رعاية ما بعد العمليات - 8 جلسات'),
        findsOneWidget,
      );
      expect(find.text('خصم 15%'), findsOneWidget);
    },
  );

  testWidgets(
    'books a session from remaining balance and decrements remaining count',
    (tester) async {
      final cubit = CarePackagesCubit(repository: FakeCarePackagesRepository());
      addTearDown(cubit.close);

      await tester.pumpWidget(buildTestApp(cubit));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('حجز جلسة من الرصيد المتبقي'));
      await tester.tap(find.text('حجز جلسة من الرصيد المتبقي'));
      await tester.pumpAndSettle();

      expect(find.text('تأكيد حجز الجلسة'), findsOneWidget);
      await tester.tap(find.text('تأكيد حجز الجلسة'));
      await tester.pumpAndSettle();

      expect(find.text('5 من 10 مستهلكة، 5 متبقية'), findsOneWidget);
    },
  );

  testWidgets(
    'renders without overflow on 320px width with 1.5x text scale',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final cubit = CarePackagesCubit(repository: FakeCarePackagesRepository());
      addTearDown(cubit.close);

      await tester.pumpWidget(buildTestApp(cubit, textScale: 1.5));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    },
  );
}
