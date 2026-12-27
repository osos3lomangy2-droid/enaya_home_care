import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:enaya_home_care/core/error/failures.dart';
import 'package:enaya_home_care/features/caregivers/domain/entities/caregiver_request_entity.dart';
import 'package:enaya_home_care/features/caregivers/domain/repositories/caregivers_repository.dart';
import 'package:enaya_home_care/features/caregivers/presentation/cubit/caregivers_cubit.dart';
import 'package:enaya_home_care/features/caregivers/presentation/views/caregiver_requests_screen.dart';

class FakeCaregiversRepository implements CaregiversRepository {
  final List<CaregiverRequestEntity> initialRequests;

  FakeCaregiversRepository({required this.initialRequests});

  @override
  Future<Either<Failure, List<CaregiverRequestEntity>>> getCaregiverRequests({
    String? mrn,
    String? phone,
    int? patientId,
  }) async {
    return Right(initialRequests);
  }

  @override
  Future<Either<Failure, CaregiverRequestEntity>> bookCaregiver({
    required int patientId,
    required String serviceType,
    required String shiftType,
    required String startDate,
    required String endDate,
    required String genderPreference,
    required String requirements,
  }) async {
    return Right(
      CaregiverRequestEntity(
        id: 1502,
        name: 'CG/2026/01502',
        patientId: patientId,
        patientName: 'عبدالرحمن الشهري',
        patientMrn: 'MRN-2026-9021',
        serviceType: serviceType,
        serviceTypeName: 'مساعد تمريضي معتمد',
        shiftType: shiftType,
        shiftTypeName: 'نوبة ليلية (12 ساعة)',
        startDate: startDate,
        endDate: endDate,
        genderPreference: genderPreference,
        genderPreferenceName: 'لا يوجد تفضيل',
        assignedCaregiverName: 'أ. نورة القحطاني',
        assignedCaregiverPhone: '+966509876543',
        specialRequirements: requirements,
        totalCost: 380.0,
        state: 'confirmed',
        stateName: 'تم تأكيد وحجز المرافق',
        notes: '',
      ),
    );
  }
}

const _sampleRequest = CaregiverRequestEntity(
  id: 1501,
  name: 'CG/2026/01501',
  patientId: 101,
  patientName: 'عبدالرحمن الشهري',
  patientMrn: 'MRN-2026-9021',
  serviceType: 'companion',
  serviceTypeName: 'جليس ومرافق شخصي للمسن',
  shiftType: 'day_12h',
  shiftTypeName: 'نوبة نهارية (12 ساعة)',
  startDate: '2026-11-29',
  endDate: '2026-11-29',
  genderPreference: 'female',
  genderPreferenceName: 'أنثى',
  assignedCaregiverName: 'أ. نورة القحطاني',
  assignedCaregiverPhone: '+966509876543',
  specialRequirements: 'مساعدة في الحركة وتناول الوجبات.',
  totalCost: 350.0,
  state: 'confirmed',
  stateName: 'تم تأكيد وحجز المرافق',
  notes: '',
);

void main() {
  Widget buildTestWidget(CaregiversCubit cubit) {
    return MaterialApp(
      home: CaregiverRequestsScreen(
        patientId: 101,
        patientName: 'عبدالرحمن الشهري',
        patientMrn: 'MRN-2026-9021',
        cubitOverride: cubit,
      ),
    );
  }

  testWidgets('displays existing caregiver requests and shift details',
      (WidgetTester tester) async {
    final cubit = CaregiversCubit(
      repository: FakeCaregiversRepository(initialRequests: [_sampleRequest]),
    );
    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    expect(find.text('عبدالرحمن الشهري'), findsOneWidget);
    expect(find.text('MRN-2026-9021'), findsOneWidget);
    expect(find.text('جليس ومرافق شخصي للمسن'), findsOneWidget);
    expect(find.textContaining('نوبة نهارية (12 ساعة)'), findsOneWidget);
    expect(find.textContaining('أ. نورة القحطاني'), findsOneWidget);
  });

  testWidgets('opens book caregiver bottom sheet and enters details',
      (WidgetTester tester) async {
    final cubit = CaregiversCubit(
      repository: FakeCaregiversRepository(initialRequests: [_sampleRequest]),
    );
    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('open_book_caregiver_button')));
    await tester.pumpAndSettle();

    expect(find.text('حجز مرافق شخصي جديد'), findsOneWidget);
    await tester.tap(find.byKey(const Key('service_certified_aide')));
    await tester.tap(find.byKey(const Key('shift_night_12h')));
    await tester.enterText(
      find.byKey(const Key('caregiver_requirements_field')),
      'متابعة جرعات الدواء ليلاً',
    );
    await tester.pumpAndSettle();

    expect(find.text('380 ر.س'), findsOneWidget);
  });

  testWidgets('submits new caregiver booking and shows success message',
      (WidgetTester tester) async {
    final cubit = CaregiversCubit(
      repository: FakeCaregiversRepository(initialRequests: [_sampleRequest]),
    );
    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('open_book_caregiver_button')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('service_certified_aide')));
    await tester.tap(find.byKey(const Key('shift_night_12h')));
    await tester.pumpAndSettle();

    final confirmBtn =
        find.byKey(const Key('confirm_caregiver_booking_button'));
    await tester.ensureVisible(confirmBtn);
    await tester.tap(confirmBtn);
    await tester.pumpAndSettle();

    expect(find.text('مساعد تمريضي معتمد'), findsOneWidget);
    expect(find.textContaining('CG/2026/01502'), findsWidgets);
  });

  testWidgets('displays empty state when no caregiver requests exist',
      (WidgetTester tester) async {
    final cubit = CaregiversCubit(
      repository: FakeCaregiversRepository(initialRequests: const []),
    );
    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('caregivers_empty_state')), findsOneWidget);
    expect(find.text('لا توجد طلبات مرافقين حالياً'), findsOneWidget);
  });

  testWidgets('zero overflow on 320x640 screen with 1.5x text scale',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final cubit = CaregiversCubit(
      repository: FakeCaregiversRepository(initialRequests: [_sampleRequest]),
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

