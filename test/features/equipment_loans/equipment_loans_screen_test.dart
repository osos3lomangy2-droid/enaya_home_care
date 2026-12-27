import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:enaya_home_care/core/error/failures.dart';
import 'package:enaya_home_care/features/equipment_loans/domain/entities/equipment_loan_entity.dart';
import 'package:enaya_home_care/features/equipment_loans/domain/repositories/equipment_loans_repository.dart';
import 'package:enaya_home_care/features/equipment_loans/presentation/cubit/equipment_loans_cubit.dart';
import 'package:enaya_home_care/features/equipment_loans/presentation/views/equipment_loans_screen.dart';

class FakeEquipmentLoansRepository implements EquipmentLoansRepository {
  final List<EquipmentLoanEntity> items;

  FakeEquipmentLoansRepository({required this.items});

  @override
  Future<Either<Failure, List<EquipmentLoanEntity>>> getActiveEquipmentLoans({
    String? mrn,
    String? phone,
    int? patientId,
  }) async {
    return Right(items);
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> requestMaintenance({
    required int equipmentId,
    required String notes,
  }) async {
    return Right({
      'status': 'success',
      'message':
          'تم تسجيل طلب الصيانة الفنية بنجاح وسيتواصل معكم الفريق الهندسي قريباً.',
      'ticket_number': 'MNT-2026-$equipmentId',
      'equipment_id': equipmentId,
      'maintenance_status': 'needs_service',
      'maintenance_status_name': 'يحتاج لفحص فني فوري',
    });
  }
}

const _sampleEquipments = [
  EquipmentLoanEntity(
    id: 1401,
    name: 'EQP/2026/01401',
    patientId: 101,
    patientName: 'عبدالرحمن الشهري',
    patientMrn: 'MRN-2026-9021',
    equipmentName: 'جهاز مكثف الأكسجين الطبي المنزلي',
    equipmentType: 'oxygen',
    equipmentTypeName: 'أجهزة الأكسجين والتنفس',
    serialNumber: 'SN-OXY-2026-88',
    deliveryDate: '2026-11-10',
    expectedReturnDate: '2027-02-10',
    monthlyRentalPrice: 0.0,
    conditionOnDelivery: 'excellent',
    operatingInstructions: 'ضع الجهاز في مكان جيد التهوية واستخدم الماء المقطر.',
    maintenanceStatus: 'operational',
    maintenanceStatusName: 'يعمل بكفاءة عالية',
    state: 'active',
    stateName: 'الجهاز بحوزة المريض',
    notes: 'تم التسليم بنجاح.',
  ),
  EquipmentLoanEntity(
    id: 1402,
    name: 'EQP/2026/01402',
    patientId: 101,
    patientName: 'عبدالرحمن الشهري',
    patientMrn: 'MRN-2026-9021',
    equipmentName: 'سرير تمريضي كهربائي ثلاثي الحركات مع مرتبة هوائية طبية',
    equipmentType: 'hospital_bed',
    equipmentTypeName: 'أسِرّة طبية ومفارش هوائية',
    serialNumber: 'SN-BED-2026-14',
    deliveryDate: '2026-11-05',
    expectedReturnDate: '2027-03-05',
    monthlyRentalPrice: 0.0,
    conditionOnDelivery: 'new',
    operatingInstructions: 'تأكد من قفل عجلات السرير قبل نقل المريض.',
    maintenanceStatus: 'operational',
    maintenanceStatusName: 'يعمل بكفاءة عالية',
    state: 'active',
    stateName: 'الجهاز بحوزة المريض',
    notes: 'مشمول ضمن باقة الرعاية.',
  ),
];

void main() {
  Widget buildTestWidget(EquipmentLoansCubit cubit) {
    return MaterialApp(
      home: EquipmentLoansScreen(
        patientId: 101,
        patientName: 'عبدالرحمن الشهري',
        patientMrn: 'MRN-2026-9021',
        cubitOverride: cubit,
      ),
    );
  }

  testWidgets('displays loaned equipment and serial numbers',
      (WidgetTester tester) async {
    final cubit = EquipmentLoansCubit(
      repository: FakeEquipmentLoansRepository(items: _sampleEquipments),
    );
    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    expect(find.text('عبدالرحمن الشهري'), findsOneWidget);
    expect(find.text('MRN-2026-9021'), findsOneWidget);
    expect(find.text('جهاز مكثف الأكسجين الطبي المنزلي'), findsOneWidget);
    expect(find.textContaining('SN-OXY-2026-88'), findsOneWidget);
    expect(find.textContaining('SN-BED-2026-14'), findsOneWidget);
  });

  testWidgets('opens operating instructions dialog',
      (WidgetTester tester) async {
    final cubit = EquipmentLoansCubit(
      repository: FakeEquipmentLoansRepository(items: _sampleEquipments),
    );
    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('instructions_btn_1401')));
    await tester.pumpAndSettle();

    expect(find.text('إرشادات التشغيل الآمن'), findsOneWidget);
    expect(
      find.text('ضع الجهاز في مكان جيد التهوية واستخدم الماء المقطر.'),
      findsOneWidget,
    );
  });

  testWidgets('submits maintenance request and shows confirmation dialog',
      (WidgetTester tester) async {
    final cubit = EquipmentLoansCubit(
      repository: FakeEquipmentLoansRepository(items: _sampleEquipments),
    );
    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('maintenance_btn_1401')));
    await tester.pumpAndSettle();

    expect(find.text('تم تسجيل طلب الصيانة'), findsOneWidget);
    expect(find.textContaining('MNT-2026-1401'), findsOneWidget);
  });

  testWidgets('displays empty state when no active equipment loans exist',
      (WidgetTester tester) async {
    final cubit = EquipmentLoansCubit(
      repository: FakeEquipmentLoansRepository(items: const []),
    );
    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('equipment_loans_empty_state')),
      findsOneWidget,
    );
    expect(find.text('لا توجد أجهزة طبية معارة حالياً'), findsOneWidget);
  });

  testWidgets('zero overflow on 320x640 screen with 1.5x text scale',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final cubit = EquipmentLoansCubit(
      repository: FakeEquipmentLoansRepository(items: _sampleEquipments),
    );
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

