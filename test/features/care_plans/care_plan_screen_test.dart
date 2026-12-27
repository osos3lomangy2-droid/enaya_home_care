import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:enaya_home_care/core/error/failures.dart';
import 'package:enaya_home_care/features/care_plans/domain/entities/care_plan_entity.dart';
import 'package:enaya_home_care/features/care_plans/domain/repositories/care_plans_repository.dart';
import 'package:enaya_home_care/features/care_plans/presentation/cubit/care_plans_cubit.dart';
import 'package:enaya_home_care/features/care_plans/presentation/views/care_plan_screen.dart';

class FakeCarePlansRepository implements CarePlansRepository {
  final CarePlanEntity? plan;

  FakeCarePlansRepository({this.plan});

  @override
  Future<Either<Failure, CarePlanEntity?>> getActiveCarePlan({
    String? mrn,
    String? phone,
    int? patientId,
  }) async {
    return Right(plan);
  }
}

const _samplePlan = CarePlanEntity(
  id: 1301,
  name: 'CP/2026/01301',
  patientId: 101,
  patientName: 'عبدالرحمن الشهري',
  patientMrn: 'MRN-2026-9021',
  doctorName: 'د. فهد العتيبي',
  therapistName: 'أ. سارة المنصور',
  primaryDiagnosis: 'تأهيل حركي وعصبي بعد جلطة دماغية',
  rehabGoals: 'استعادة التوازن أثناء المشي لمسافة 50 متراً.',
  dailyExercises:
      '1. تمرين رفع الساق المستقيم\n2. تمرين التوازن الوقوفي',
  nutritionInstructions: 'تقليل الصوديوم وشرب 8 أكواب ماء يومياً.',
  startDate: '2026-11-01',
  targetDate: '2027-01-15',
  progressPercentage: 65,
  state: 'active',
  notes: 'استجابة ممتازة.',
);

void main() {
  Widget buildTestWidget(CarePlansCubit cubit) {
    return MaterialApp(
      home: CarePlanScreen(
        patientId: 101,
        patientName: 'عبدالرحمن الشهري',
        patientMrn: 'MRN-2026-9021',
        cubitOverride: cubit,
      ),
    );
  }

  testWidgets('displays care plan diagnosis, team, and progress percentage',
      (WidgetTester tester) async {
    final cubit = CarePlansCubit(
      repository: FakeCarePlansRepository(plan: _samplePlan),
    );
    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    expect(find.text('عبدالرحمن الشهري'), findsOneWidget);
    expect(find.text('MRN-2026-9021'), findsOneWidget);
    expect(find.text('65%'), findsOneWidget);
    expect(
      find.text('تأهيل حركي وعصبي بعد جلطة دماغية'),
      findsOneWidget,
    );
    expect(find.textContaining('د. فهد العتيبي'), findsOneWidget);
  });

  testWidgets('toggles daily exercise checkboxes and updates completed counter',
      (WidgetTester tester) async {
    final cubit = CarePlansCubit(
      repository: FakeCarePlansRepository(plan: _samplePlan),
    );
    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    expect(find.text('0 / 2'), findsOneWidget);

    final checkbox = find.byKey(const Key('exercise_checkbox_0'));
    await tester.ensureVisible(checkbox);
    await tester.tap(checkbox);
    await tester.pumpAndSettle();

    expect(find.text('1 / 2'), findsOneWidget);
  });

  testWidgets('displays empty state when no active care plan exists',
      (WidgetTester tester) async {
    final cubit = CarePlansCubit(
      repository: FakeCarePlansRepository(plan: null),
    );
    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('care_plan_empty_state')), findsOneWidget);
    expect(find.text('لا توجد خطة رعاية نشطة حالياً'), findsOneWidget);
  });

  testWidgets('zero overflow on 320x640 screen with 1.5x text scale',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final cubit = CarePlansCubit(
      repository: FakeCarePlansRepository(plan: _samplePlan),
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

