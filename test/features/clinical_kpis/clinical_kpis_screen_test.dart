import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:enaya_home_care/core/error/failures.dart';
import 'package:enaya_home_care/features/clinical_kpis/domain/entities/clinical_kpi_entity.dart';
import 'package:enaya_home_care/features/clinical_kpis/domain/repositories/clinical_kpis_repository.dart';
import 'package:enaya_home_care/features/clinical_kpis/presentation/cubit/clinical_kpis_cubit.dart';
import 'package:enaya_home_care/features/clinical_kpis/presentation/screens/clinical_kpis_screen.dart';

class FakeClinicalKpisRepository implements ClinicalKpisRepository {
  final List<ClinicalKpiEntity> kpis;
  String? publishedPeriod;
  double? publishedOccupancy;

  FakeClinicalKpisRepository({required this.kpis});

  @override
  Future<Either<Failure, List<ClinicalKpiEntity>>> getClinicalKpis() async {
    return Right(kpis);
  }

  @override
  Future<Either<Failure, ClinicalKpiEntity>> publishClinicalKpi({
    required String reportPeriod,
    required double bedOccupancyRate,
    required String notes,
  }) async {
    publishedPeriod = reportPeriod;
    publishedOccupancy = bedOccupancyRate;
    return Right(
      ClinicalKpiEntity(
        id: 2902,
        name: 'KPI/2026/02902',
        reportPeriod: reportPeriod,
        bedOccupancyRate: bedOccupancyRate,
        avgBradenScore: 14.2,
        highFallRiskCount: 6,
        dischargeReadinessAvg: 84.0,
        avgTicketSlaHours: 2.4,
        activeHomeVisits: 24,
        preauthApprovalRate: 94.5,
        patientSatisfactionScore: 4.8,
        notes: notes,
        state: 'published',
      ),
    );
  }
}

const _sampleKpi = ClinicalKpiEntity(
  id: 2901,
  name: 'KPI/2026/02901',
  reportPeriod: 'الربع الرابع 2026 - عناية للرعاية المنزلية',
  bedOccupancyRate: 88.5,
  avgBradenScore: 14.2,
  highFallRiskCount: 6,
  dischargeReadinessAvg: 84.0,
  avgTicketSlaHours: 2.4,
  activeHomeVisits: 24,
  preauthApprovalRate: 94.5,
  patientSatisfactionScore: 4.8,
  notes:
      'التزام تام بمعايير الجودة CBAHI، استمرار خفض زمن استجابة 937 دون 3 ساعات، وتعزيز جاهزية التحويل المنزلي الآمن.',
  state: 'published',
);

void main() {
  Widget buildTestWidget(ClinicalKpisCubit cubit) {
    return MaterialApp(
      home: ClinicalKpisScreen(
        patientName: 'مريض اختبار',
        cubitOverride: cubit,
      ),
    );
  }

  testWidgets('displays clinical KPIs and executive header', (tester) async {
    final repo = FakeClinicalKpisRepository(kpis: const [_sampleKpi]);
    final cubit = ClinicalKpisCubit(repository: repo);
    await cubit.loadClinicalKpis();

    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    expect(find.text('مريض اختبار'), findsOneWidget);
    expect(find.text('MRN-2026-9021'), findsOneWidget);
    expect(find.text('88.5%'), findsOneWidget);
    expect(find.text('14.2'), findsOneWidget);
    expect(find.text('84.0%'), findsOneWidget);
    await cubit.close();
  });

  testWidgets('opens publish KPI bottom sheet and enters details',
      (tester) async {
    final repo = FakeClinicalKpisRepository(kpis: const [_sampleKpi]);
    final cubit = ClinicalKpisCubit(repository: repo);
    await cubit.loadClinicalKpis();

    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اعتماد تقرير مؤشرات جديد'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'فترة التقرير'),
      'يناير 2027 - عناية للرعاية المنزلية',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'نسبة إشغال الأسرة (%)'),
      '92.0',
    );
    await tester.tap(find.text('اعتماد ونشر التقرير'));
    await tester.pumpAndSettle();

    expect(repo.publishedPeriod, 'يناير 2027 - عناية للرعاية المنزلية');
    expect(repo.publishedOccupancy, 92.0);
    expect(find.text('92.0%'), findsOneWidget);
    await cubit.close();
  });

  testWidgets('displays quality recommendations and visit punctuality rate',
      (tester) async {
    final repo = FakeClinicalKpisRepository(kpis: const [_sampleKpi]);
    final cubit = ClinicalKpisCubit(repository: repo);
    await cubit.loadClinicalKpis();

    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    expect(find.text('94.5%'), findsOneWidget);
    expect(find.text('4.8 / 5'), findsOneWidget);
    expect(
      find.textContaining('التزام تام بمعايير الجودة CBAHI'),
      findsOneWidget,
    );
    await cubit.close();
  });

  testWidgets('shows empty state when no KPIs exist', (tester) async {
    final repo = FakeClinicalKpisRepository(kpis: const []);
    final cubit = ClinicalKpisCubit(repository: repo);
    await cubit.loadClinicalKpis();

    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    expect(
      find.text('لا توجد تقارير مؤشرات أداء مسجلة حالياً'),
      findsOneWidget,
    );
    await cubit.close();
  });

  testWidgets('zero overflow on small screen (320x640) with 1.5x text scale',
      (tester) async {
    final repo = FakeClinicalKpisRepository(kpis: const [_sampleKpi]);
    final cubit = ClinicalKpisCubit(repository: repo);
    await cubit.loadClinicalKpis();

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
        home: ClinicalKpisScreen(cubitOverride: cubit),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    await cubit.close();
  });
}

