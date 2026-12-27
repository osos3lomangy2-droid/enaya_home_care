import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:enaya_home_care/core/error/failures.dart';
import 'package:enaya_home_care/features/clinical_alerts/domain/entities/clinical_alert_entity.dart';
import 'package:enaya_home_care/features/clinical_alerts/domain/repositories/clinical_alerts_repository.dart';
import 'package:enaya_home_care/features/clinical_alerts/presentation/cubit/clinical_alerts_cubit.dart';
import 'package:enaya_home_care/features/clinical_alerts/presentation/views/clinical_alerts_screen.dart';

class FakeClinicalAlertsRepository implements ClinicalAlertsRepository {
  final List<ClinicalAlertEntity> initialAlerts;

  FakeClinicalAlertsRepository({required this.initialAlerts});

  @override
  Future<Either<Failure, List<ClinicalAlertEntity>>> getClinicalAlerts({
    String? mrn,
    String? phone,
    int? patientId,
  }) async {
    return Right(initialAlerts);
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> acknowledgeAlert({
    required int alertId,
    required String actionNotes,
  }) async {
    return Right({
      'status': 'success',
      'message': 'تم تأكيد استلام التنبيه السريري وتوثيق التدخل بنجاح.',
      'alert_id': alertId,
      'state': 'acknowledged',
      'state_name': 'تم استلام وتأكيد التنبيه',
      'clinical_action_taken': actionNotes,
    });
  }
}

const _sampleAlert = ClinicalAlertEntity(
  id: 1701,
  name: 'ALT/2026/01701',
  patientId: 101,
  patientName: 'عبدالرحمن الشهري',
  patientMrn: 'MRN-2026-9021',
  alertLevel: 'urgent',
  alertLevelName: 'عاجل - متابعة قريبة',
  triggerParameter: 'oxygen_saturation',
  triggerParameterName: 'تشبع الأكسجين في الدم (SpO2)',
  triggerValue: '88%',
  thresholdValue: '95% - 100%',
  attendingDoctorName: 'د. فهد العتيبي',
  assignedNurseName: 'سارة المنصور',
  clinicalActionTaken:
      'تشغيل مكثف الأكسجين المنزلي بمعدل 3 لتر/دقيقة وإعادة القياس كل 15 دقيقة.',
  responseTimeMinutes: 12,
  state: 'responding',
  stateName: 'جاري التدخل السريري',
  notes: '',
);

void main() {
  Widget buildTestWidget(ClinicalAlertsCubit cubit) {
    return MaterialApp(
      home: ClinicalAlertsScreen(
        patientId: 101,
        patientName: 'عبدالرحمن الشهري',
        patientMrn: 'MRN-2026-9021',
        cubitOverride: cubit,
      ),
    );
  }

  testWidgets('displays clinical alert data, measured value, and threshold',
      (WidgetTester tester) async {
    final cubit = ClinicalAlertsCubit(
      repository: FakeClinicalAlertsRepository(initialAlerts: [_sampleAlert]),
    );
    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    expect(find.text('عبدالرحمن الشهري'), findsOneWidget);
    expect(find.text('MRN-2026-9021'), findsOneWidget);
    expect(find.text('تشبع الأكسجين في الدم (SpO2)'), findsOneWidget);
    expect(find.text('88%'), findsOneWidget);
    expect(find.text('95% - 100%'), findsOneWidget);
  });

  testWidgets('displays alert severity level and responding medical staff',
      (WidgetTester tester) async {
    final cubit = ClinicalAlertsCubit(
      repository: FakeClinicalAlertsRepository(initialAlerts: [_sampleAlert]),
    );
    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    expect(find.text('عاجل - متابعة قريبة'), findsOneWidget);
    expect(find.textContaining('د. فهد العتيبي'), findsOneWidget);
    expect(find.textContaining('سارة المنصور'), findsOneWidget);
    expect(find.text('12 دقيقة'), findsOneWidget);
  });

  testWidgets('acknowledges alert and updates state',
      (WidgetTester tester) async {
    final cubit = ClinicalAlertsCubit(
      repository: FakeClinicalAlertsRepository(initialAlerts: [_sampleAlert]),
    );
    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    final ackBtn = find.byKey(const Key('acknowledge_alert_btn_1701'));
    await tester.ensureVisible(ackBtn);
    await tester.tap(ackBtn);
    await tester.pumpAndSettle();

    expect(find.text('تم تأكيد استلام التنبيه'), findsOneWidget);
    expect(find.text('تم استلام وتأكيد التنبيه'), findsOneWidget);
  });

  testWidgets('displays empty state when no active clinical alerts exist',
      (WidgetTester tester) async {
    final cubit = ClinicalAlertsCubit(
      repository: FakeClinicalAlertsRepository(initialAlerts: const []),
    );
    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('clinical_alerts_empty_state')),
      findsOneWidget,
    );
    expect(
      find.text('لا توجد تنبيهات طبية نشطة حالياً'),
      findsOneWidget,
    );
  });

  testWidgets('zero overflow on 320x640 screen with 1.5x text scale',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final cubit = ClinicalAlertsCubit(
      repository: FakeClinicalAlertsRepository(initialAlerts: [_sampleAlert]),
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

