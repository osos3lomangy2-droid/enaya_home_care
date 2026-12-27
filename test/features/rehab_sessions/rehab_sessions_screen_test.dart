import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:enaya_home_care/core/error/failures.dart';
import 'package:enaya_home_care/features/rehab_sessions/domain/entities/rehab_session_entity.dart';
import 'package:enaya_home_care/features/rehab_sessions/domain/repositories/rehab_sessions_repository.dart';
import 'package:enaya_home_care/features/rehab_sessions/presentation/cubit/rehab_sessions_cubit.dart';
import 'package:enaya_home_care/features/rehab_sessions/presentation/screens/rehab_sessions_screen.dart';

class FakeRehabSessionsRepository implements RehabSessionsRepository {
  final List<RehabSessionEntity> sessions;
  String? bookedTherapyType;
  String? bookedSessionDate;
  int? bookedDurationMinutes;
  String? bookedNotes;

  FakeRehabSessionsRepository({required this.sessions});

  @override
  Future<Either<Failure, List<RehabSessionEntity>>> getRehabSessions({
    int? patientId,
    String? mrn,
  }) async {
    return Right(sessions);
  }

  @override
  Future<Either<Failure, RehabSessionEntity>> bookRehabSession({
    required String therapyType,
    required String sessionDate,
    required int durationMinutes,
    required String notes,
  }) async {
    bookedTherapyType = therapyType;
    bookedSessionDate = sessionDate;
    bookedDurationMinutes = durationMinutes;
    bookedNotes = notes;
    return Right(
      RehabSessionEntity(
        id: 2102,
        name: 'RHB/2026/02102',
        patientMrn: 'MRN-2026-9021',
        therapyType: therapyType,
        sessionDate: sessionDate,
        durationMinutes: durationMinutes,
        fimScore: 78,
        mobilityLevel: 'walker_assisted',
        painScore: 3,
        targetedGoals: notes,
        exercisesCompleted: '',
        homeExerciseRecommendations:
            'ممارسة تمرين رفع الساق المستقيمة 10 مرات صباحاً ومساءً',
        therapistName: 'أ. خالد العتيبي - أخصائي علاج طبيعي',
        nextSessionDate: '',
        state: 'scheduled',
      ),
    );
  }
}

const _sampleSession = RehabSessionEntity(
  id: 2101,
  name: 'RHB/2026/02101',
  patientMrn: 'MRN-2026-9021',
  therapyType: 'physical_therapy',
  sessionDate: '2026-11-29 10:00',
  durationMinutes: 45,
  fimScore: 78,
  mobilityLevel: 'walker_assisted',
  painScore: 3,
  targetedGoals: 'تحسين التوازن والوقوف بمساعدة المشاية لمسافة 20 متر',
  exercisesCompleted: 'تمارين تقوية العضلات الرباعية، المشي المتوازن',
  homeExerciseRecommendations:
      'ممارسة تمرين رفع الساق المستقيمة 10 مرات صباحاً ومساءً',
  therapistName: 'أ. خالد العتيبي - أخصائي علاج طبيعي',
  nextSessionDate: '2026-12-01 10:00',
  state: 'completed',
);

void main() {
  Widget buildTestWidget(RehabSessionsCubit cubit) {
    return MaterialApp(
      home: RehabSessionsScreen(cubitOverride: cubit),
    );
  }

  testWidgets('displays patient header and active rehab session card',
      (tester) async {
    final repo = FakeRehabSessionsRepository(sessions: const [_sampleSession]);
    final cubit = RehabSessionsCubit(repository: repo);
    await cubit.loadRehabSessions(patientId: 101, mrn: 'MRN-2026-9021');

    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    expect(find.text('عبدالرحمن الشهري'), findsOneWidget);
    expect(find.text('MRN-2026-9021'), findsOneWidget);
    expect(find.text('78 / 126'), findsOneWidget);
    expect(find.text('RHB/2026/02101'), findsOneWidget);
    await cubit.close();
  });

  testWidgets('opens book session bottom sheet and enters details',
      (tester) async {
    final repo = FakeRehabSessionsRepository(sessions: const [_sampleSession]);
    final cubit = RehabSessionsCubit(repository: repo);
    await cubit.loadRehabSessions(patientId: 101, mrn: 'MRN-2026-9021');

    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    await tester.tap(find.text('حجز جلسة تأهيل جديدة'));
    await tester.pumpAndSettle();

    expect(find.text('نوع الجلسة التأهيلية'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, 'ملاحظات وأهداف الجلسة'),
      'تحسين التوازن الحركي',
    );
    await tester.tap(find.text('تأكيد الحجز'));
    await tester.pumpAndSettle();

    expect(repo.bookedTherapyType, 'physical_therapy');
    expect(repo.bookedSessionDate, '2026-12-01 10:00');
    expect(repo.bookedDurationMinutes, 45);
    expect(repo.bookedNotes, 'تحسين التوازن الحركي');
    expect(find.text('RHB/2026/02102'), findsOneWidget);
    await cubit.close();
  });

  testWidgets('displays home exercise recommendations and mobility level',
      (tester) async {
    final repo = FakeRehabSessionsRepository(sessions: const [_sampleSession]);
    final cubit = RehabSessionsCubit(repository: repo);
    await cubit.loadRehabSessions(patientId: 101, mrn: 'MRN-2026-9021');

    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    expect(find.text('مشي بمساعدة المشاية'), findsOneWidget);
    expect(
      find.text('ممارسة تمرين رفع الساق المستقيمة 10 مرات صباحاً ومساءً'),
      findsOneWidget,
    );
    await cubit.close();
  });

  testWidgets('shows empty state when no rehab sessions exist', (tester) async {
    final repo = FakeRehabSessionsRepository(sessions: const []);
    final cubit = RehabSessionsCubit(repository: repo);
    await cubit.loadRehabSessions(patientId: 101, mrn: 'MRN-2026-9021');

    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    expect(find.text('لا توجد جلسات تأهيل مسجلة حالياً'), findsOneWidget);
    await cubit.close();
  });

  testWidgets('zero overflow on small screen (320x640) with 1.5x text scale',
      (tester) async {
    final repo = FakeRehabSessionsRepository(sessions: const [_sampleSession]);
    final cubit = RehabSessionsCubit(repository: repo);
    await cubit.loadRehabSessions(patientId: 101, mrn: 'MRN-2026-9021');

    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(1.5),
            ),
            child: child!,
          );
        },
        home: RehabSessionsScreen(cubitOverride: cubit),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    await cubit.close();
  });
}
