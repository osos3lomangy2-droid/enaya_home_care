import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:enaya_home_care/core/error/failures.dart';
import 'package:enaya_home_care/features/patient_feedback/domain/entities/patient_feedback_entity.dart';
import 'package:enaya_home_care/features/patient_feedback/domain/repositories/patient_feedback_repository.dart';
import 'package:enaya_home_care/features/patient_feedback/presentation/cubit/patient_feedback_cubit.dart';
import 'package:enaya_home_care/features/patient_feedback/presentation/views/patient_feedback_screen.dart';

class FakePatientFeedbackRepository implements PatientFeedbackRepository {
  @override
  Future<Either<Failure, List<PatientFeedbackEntity>>> getPendingFeedbacks({
    String? mrn,
    String? phone,
  }) async {
    return const Right([
      PatientFeedbackEntity(
        id: 1101,
        patientId: 101,
        patientName: 'عبدالرحمن الشهري',
        patientMrn: 'MRN-2026-9021',
        feedbackTarget: 'home_care',
        serviceTitle: 'زيارة الرعاية المنزلية للعناية بالجروح',
        targetName: 'أ. سارة المنصور',
        visitDate: '2026-11-28 10:30',
      ),
    ]);
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> submitFeedback({
    required int patientId,
    required String feedbackTarget,
    required String targetName,
    required int rating,
    required int punctualityRating,
    required int clinicalCareRating,
    required int communicationRating,
    required String comments,
  }) async {
    return const Right({
      'status': 'success',
      'message':
          'شكراً لك، تم استلام تقييمك بنجاح وإرساله إلى إدارة الجودة في العالمية للرعاية المنزلية.',
      'feedback_id': 1201,
      'name': 'FDB/2026/01201',
    });
  }
}

void main() {
  Widget buildTestWidget(PatientFeedbackCubit cubit) {
    return MaterialApp(
      home: PatientFeedbackScreen(
        patientId: 101,
        patientName: 'عبدالرحمن الشهري',
        patientMrn: 'MRN-2026-9021',
        cubitOverride: cubit,
      ),
    );
  }

  testWidgets('displays patient header, service card, and star criteria',
      (WidgetTester tester) async {
    final cubit =
        PatientFeedbackCubit(repository: FakePatientFeedbackRepository());
    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    expect(find.text('عبدالرحمن الشهري'), findsOneWidget);
    expect(find.text('MRN-2026-9021'), findsOneWidget);
    expect(
      find.text('زيارة الرعاية المنزلية للعناية بالجروح'),
      findsOneWidget,
    );
    expect(find.text('التقييم العام للخدمة'), findsOneWidget);
    expect(find.text('دقة المواعيد والالتزام بالوقت'), findsOneWidget);
  });

  testWidgets('selects star ratings and enters feedback comments',
      (WidgetTester tester) async {
    final cubit =
        PatientFeedbackCubit(repository: FakePatientFeedbackRepository());
    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('overall_star_4')));
    await tester.pumpAndSettle();
    expect(find.text('4 / 5'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('feedback_comments_field')),
      'خدمة ممتازة واهتمام واضح من الممارس الصحي',
    );
    await tester.pumpAndSettle();

    expect(
      find.text('خدمة ممتازة واهتمام واضح من الممارس الصحي'),
      findsOneWidget,
    );
  });

  testWidgets('submits feedback and shows thank-you confirmation dialog',
      (WidgetTester tester) async {
    final cubit =
        PatientFeedbackCubit(repository: FakePatientFeedbackRepository());
    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    final submitBtn = find.byKey(const Key('submit_feedback_button'));
    await tester.ensureVisible(submitBtn);
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    expect(find.text('شكراً لتقييمك'), findsOneWidget);
    expect(find.textContaining('FDB/2026/01201'), findsOneWidget);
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
        PatientFeedbackCubit(repository: FakePatientFeedbackRepository());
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

