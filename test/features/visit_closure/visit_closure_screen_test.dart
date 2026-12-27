import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:enaya_home_care/core/error/failures.dart';
import 'package:enaya_home_care/features/visit_closure/domain/entities/visit_closure_entity.dart';
import 'package:enaya_home_care/features/visit_closure/domain/repositories/visit_closure_repository.dart';
import 'package:enaya_home_care/features/visit_closure/presentation/cubit/visit_closure_cubit.dart';
import 'package:enaya_home_care/features/visit_closure/presentation/views/visit_closure_screen.dart';

class FakeVisitClosureRepository implements VisitClosureRepository {
  @override
  Future<Either<Failure, List<VisitClosureEntity>>> getPendingClosures({
    String? mrn,
    String? phone,
  }) async {
    return const Right([
      VisitClosureEntity(
        id: 801,
        name: 'HCV/2026/00801',
        patientId: 101,
        patientName: 'عبدالرحمن الشهري',
        patientMrn: 'MRN-2026-9021',
        practitionerName: 'أ. سارة المنصور',
        serviceType: 'غيار جراحي وعناية بالجروح',
        visitDate: '2026-11-28 10:30',
        consumablesUsed: 'شاش معقم، مطهر بيتادين، وضماد طبي لاصق',
        clinicalNotes: 'تم تنظيف الجرح وتغيير الضماد بنجاح.',
        signedByName: '',
        signatureDate: '',
        satisfactionRating: 5,
        patientFeedback: '',
        state: VisitClosureState.pendingSignature,
        receiptCode: '',
      ),
    ]);
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> closeAndSignVisit({
    required int visitId,
    required String signatureBase64,
    required String signedByName,
    required int satisfactionRating,
    required String patientFeedback,
    required String consumablesUsed,
    String sessionOutcome = 'completed_ok',
    String outcomeReason = '',
    String paymentMethod = 'cash',
    String posRrn = '',
    String clinicalNotes = '',
  }) async {
    return Right({
      'status': 'success',
      'message': 'تم توثيق التوقيع وإغلاق الزيارة الميدانية بنجاح',
      'visit_id': visitId,
      'name': 'HCV/2026/00801',
      'state': 'completed_signed',
      'signature_date': '2026-11-28 17:05',
      'receipt_code': 'RCP-HCV-2026-801',
    });
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> scheduleNextSession({
    required int visitId,
    required String scheduledAt,
    String notes = '',
  }) async {
    return Right({
      'ok': true,
      'next_visit_id': visitId + 1,
      'next_visit_ref': 'HC/2026/00802',
      'scheduled_at': scheduledAt,
      'remaining_sessions': 5,
    });
  }
}

void main() {
  Widget buildTestWidget(VisitClosureCubit cubit) {
    return MaterialApp(
      home: VisitClosureScreen(
        patientId: 101,
        patientName: 'عبدالرحمن الشهري',
        patientMrn: 'MRN-2026-9021',
        cubitOverride: cubit,
      ),
    );
  }

  testWidgets('renders patient header, visit details card, and signature pad',
      (WidgetTester tester) async {
    final cubit = VisitClosureCubit(repository: FakeVisitClosureRepository());
    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    expect(find.text('عبدالرحمن الشهري'), findsOneWidget);
    expect(find.text('MRN-2026-9021'), findsOneWidget);
    expect(find.text('غيار جراحي وعناية بالجروح'), findsOneWidget);
    expect(find.textContaining('أ. سارة المنصور'), findsOneWidget);
    expect(find.byKey(const Key('signature_pad_canvas')), findsOneWidget);
    expect(find.byKey(const Key('clear_signature_button')), findsOneWidget);
  });

  testWidgets('draws signature, enters signer name, and selects star rating',
      (WidgetTester tester) async {
    final cubit = VisitClosureCubit(repository: FakeVisitClosureRepository());
    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    final canvas = find.byKey(const Key('signature_pad_canvas'));
    await tester.ensureVisible(canvas);
    await tester.drag(canvas, const Offset(60, 25));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('signer_name_field')),
      'عبدالرحمن الشهري (المريض نفسه)',
    );
    await tester.ensureVisible(find.byKey(const Key('rating_star_4')));
    await tester.tap(find.byKey(const Key('rating_star_4')));
    await tester.pumpAndSettle();

    expect(find.text('4 / 5'), findsOneWidget);
    expect(find.text('عبدالرحمن الشهري (المريض نفسه)'), findsOneWidget);
  });

  testWidgets('submits signature and displays verified receipt dialog',
      (WidgetTester tester) async {
    final cubit = VisitClosureCubit(repository: FakeVisitClosureRepository());
    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('signature_pad_canvas')));
    await tester.drag(
      find.byKey(const Key('signature_pad_canvas')),
      const Offset(80, 30),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('signer_name_field')),
      'عبدالرحمن الشهري (المريض نفسه)',
    );

    final submitBtn = find.byKey(const Key('submit_visit_closure_button'));
    await tester.ensureVisible(submitBtn);
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    expect(find.text('إيصال إتمام الخدمة المعتمد'), findsOneWidget);
    expect(find.text('RCP-HCV-2026-801'), findsOneWidget);
  });

  testWidgets('zero overflow on 320x640 screen with 1.5x text scale',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final cubit = VisitClosureCubit(repository: FakeVisitClosureRepository());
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

  testWidgets('Sprint 2: displays confirmation status, outcome/payment chips, and schedule next session after close',
      (WidgetTester tester) async {
    final cubit = VisitClosureCubit(repository: FakeVisitClosureRepository());
    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('visit_confirmation_status_label')), findsOneWidget);
    expect(find.byKey(const Key('outcome_chip_completed_ok')), findsOneWidget);
    expect(find.byKey(const Key('outcome_chip_no_show')), findsOneWidget);
    expect(find.byKey(const Key('payment_chip_mada')), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('payment_chip_mada')));
    await tester.tap(find.byKey(const Key('payment_chip_mada')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pos_rrn_field')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('pos_rrn_field')), 'RRN-998877');

    await tester.ensureVisible(find.byKey(const Key('signature_pad_canvas')));
    await tester.drag(find.byKey(const Key('signature_pad_canvas')), const Offset(70, 25));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('signer_name_field')), 'عبدالرحمن الشهري');

    final submitBtn = find.byKey(const Key('submit_visit_closure_button'));
    await tester.ensureVisible(submitBtn);
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    // Dismiss receipt dialog
    await tester.tap(find.text('حسناً'));
    await tester.pumpAndSettle();

    // Schedule Next Session button is shown on completed banner
    final schedBtn = find.byKey(const Key('schedule_next_session_button'));
    expect(schedBtn, findsOneWidget);
    await tester.ensureVisible(schedBtn);
    await tester.tap(schedBtn);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('next_session_datetime_field')), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirm_schedule_next_session_button')));
    await tester.pumpAndSettle();

    expect(find.textContaining('HC/2026/00802'), findsOneWidget);
  });
}

