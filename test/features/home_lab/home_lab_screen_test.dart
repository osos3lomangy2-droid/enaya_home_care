import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:enaya_home_care/core/error/failures.dart';
import 'package:enaya_home_care/features/home_lab/domain/entities/home_lab_request_entity.dart';
import 'package:enaya_home_care/features/home_lab/domain/repositories/home_lab_repository.dart';
import 'package:enaya_home_care/features/home_lab/presentation/cubit/home_lab_cubit.dart';
import 'package:enaya_home_care/features/home_lab/presentation/views/home_lab_screen.dart';

class FakeHomeLabRepository implements HomeLabRepository {
  final List<HomeLabRequestEntity> initialRequests;

  FakeHomeLabRepository({required this.initialRequests});

  @override
  Future<Either<Failure, List<HomeLabRequestEntity>>> getHomeLabRequests({
    String? mrn,
    String? phone,
    int? patientId,
  }) async {
    return Right(initialRequests);
  }

  @override
  Future<Either<Failure, HomeLabRequestEntity>> bookHomeLab({
    required int patientId,
    required String testPanel,
    required String scheduledDate,
    required int fastingHours,
    required String instructions,
  }) async {
    return Right(
      HomeLabRequestEntity(
        id: 1602,
        name: 'LAB/2026/01602',
        patientId: patientId,
        patientName: 'عبدالرحمن الشهري',
        patientMrn: 'MRN-2026-9021',
        testPanel: testPanel,
        testPanelName: 'السكر التراكمي ومستوى الدهون الثلاثية',
        phlebotomistName: 'أ. ياسر الحربي',
        scheduledDate: scheduledDate,
        sampleBarcode: 'BC-LAB-9021-$fastingHours',
        fastingHoursRequired: fastingHours,
        preparationInstructions: instructions,
        resultsSummary: '',
        totalPrice: 220.0,
        state: 'sample_scheduled',
        stateName: 'الزيارة مجدولة',
        notes: '',
      ),
    );
  }
}

const _sampleLabRequest = HomeLabRequestEntity(
  id: 1601,
  name: 'LAB/2026/01601',
  patientId: 101,
  patientName: 'عبدالرحمن الشهري',
  patientMrn: 'MRN-2026-9021',
  testPanel: 'cbc_chem',
  testPanelName: 'صورة دم كاملة ووظائف الكلى والكبد',
  phlebotomistName: 'أ. ياسر الحربي',
  scheduledDate: '2026-11-28 08:30',
  sampleBarcode: 'BC-LAB-9021-X',
  fastingHoursRequired: 8,
  preparationInstructions:
      'الصيام عن الطعام باستثناء الماء لمدة 8 ساعات قبل السحب.',
  resultsSummary: 'العينة قيد المعالجة المخبرية.',
  totalPrice: 280.0,
  state: 'sample_collected',
  stateName: 'تم سحب ونقل العينة',
  notes: '',
);

void main() {
  Widget buildTestWidget(HomeLabCubit cubit) {
    return MaterialApp(
      home: HomeLabScreen(
        patientId: 101,
        patientName: 'عبدالرحمن الشهري',
        patientMrn: 'MRN-2026-9021',
        cubitOverride: cubit,
      ),
    );
  }

  testWidgets('displays home lab requests and sample barcode',
      (WidgetTester tester) async {
    final cubit = HomeLabCubit(
      repository: FakeHomeLabRepository(initialRequests: [_sampleLabRequest]),
    );
    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    expect(find.text('عبدالرحمن الشهري'), findsOneWidget);
    expect(find.text('MRN-2026-9021'), findsOneWidget);
    expect(find.text('صورة دم كاملة ووظائف الكلى والكبد'), findsOneWidget);
    expect(find.textContaining('BC-LAB-9021-X'), findsOneWidget);
    expect(find.textContaining('أ. ياسر الحربي'), findsOneWidget);
  });

  testWidgets('opens booking bottom sheet and selects lab panel',
      (WidgetTester tester) async {
    final cubit = HomeLabCubit(
      repository: FakeHomeLabRepository(initialRequests: [_sampleLabRequest]),
    );
    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('open_book_home_lab_button')));
    await tester.pumpAndSettle();

    expect(find.text('حجز فحص مخبري منزلي'), findsWidgets);
    await tester.tap(find.byKey(const Key('panel_lipid_glucose')));
    await tester.pumpAndSettle();

    expect(find.text('220 ر.س'), findsOneWidget);
  });

  testWidgets('submits new home lab booking and updates list',
      (WidgetTester tester) async {
    final cubit = HomeLabCubit(
      repository: FakeHomeLabRepository(initialRequests: [_sampleLabRequest]),
    );
    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('open_book_home_lab_button')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('panel_lipid_glucose')));
    await tester.pumpAndSettle();

    final confirmBtn =
        find.byKey(const Key('confirm_home_lab_booking_button'));
    await tester.ensureVisible(confirmBtn);
    await tester.tap(confirmBtn);
    await tester.pumpAndSettle();

    expect(
      find.text('السكر التراكمي ومستوى الدهون الثلاثية'),
      findsOneWidget,
    );
  });

  testWidgets('opens preparation instructions dialog',
      (WidgetTester tester) async {
    final cubit = HomeLabCubit(
      repository: FakeHomeLabRepository(initialRequests: [_sampleLabRequest]),
    );
    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('lab_details_btn_1601')));
    await tester.pumpAndSettle();

    expect(find.text('إرشادات التحضير قبل السحب'), findsOneWidget);
    expect(
      find.text('الصيام عن الطعام باستثناء الماء لمدة 8 ساعات قبل السحب.'),
      findsOneWidget,
    );
  });

  testWidgets('displays empty state when no home lab requests exist',
      (WidgetTester tester) async {
    final cubit = HomeLabCubit(
      repository: FakeHomeLabRepository(initialRequests: const []),
    );
    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home_lab_empty_state')), findsOneWidget);
    expect(find.text('لا توجد طلبات مختبر منزلي حالياً'), findsOneWidget);
  });

  testWidgets('zero overflow on 320x640 screen with 1.5x text scale',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final cubit = HomeLabCubit(
      repository: FakeHomeLabRepository(initialRequests: [_sampleLabRequest]),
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

