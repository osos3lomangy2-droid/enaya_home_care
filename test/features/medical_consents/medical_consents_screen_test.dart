import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:enaya_home_care/core/error/failures.dart';
import 'package:enaya_home_care/features/medical_consents/domain/entities/medical_consent_entity.dart';
import 'package:enaya_home_care/features/medical_consents/domain/repositories/medical_consents_repository.dart';
import 'package:enaya_home_care/features/medical_consents/presentation/cubit/medical_consents_cubit.dart';
import 'package:enaya_home_care/features/medical_consents/presentation/screens/medical_consents_screen.dart';

class FakeMedicalConsentsRepository implements MedicalConsentsRepository {
  final List<MedicalConsentEntity> consents;
  String? signedGuardianName;
  String? signedNationalId;

  FakeMedicalConsentsRepository({required this.consents});

  @override
  Future<Either<Failure, List<MedicalConsentEntity>>> getConsents({
    int? patientId,
    String? mrn,
  }) async {
    return Right(consents);
  }

  @override
  Future<Either<Failure, MedicalConsentEntity>> signConsent({
    required int consentId,
    required String guardianName,
    required String guardianNationalId,
    required String guardianRelation,
  }) async {
    signedGuardianName = guardianName;
    signedNationalId = guardianNationalId;
    return Right(
      MedicalConsentEntity(
        id: consentId,
        name: 'CNS/2026/02702',
        patientMrn: 'MRN-2026-9021',
        consentType: 'invasive_procedure',
        consentTitle: 'موافقة طبية مستنيرة لاستبدال أنبوب التغذية والرعاية المنزلية',
        consentBody:
            'أوافق بصفتي الوكيل الشرعي على إجراء الاستبدال الدوري لأنبوب التغذية الأنفي/المعدي.',
        explainingDoctorName: 'د. طارق المنصور - استشاري الرعاية الممتدة',
        guardianName: guardianName,
        guardianNationalId: guardianNationalId,
        guardianRelation: guardianRelation,
        signedAt: '2026-11-30 17:15',
        signatureRef: 'SIG-CNS-2026-9022',
        state: 'signed',
      ),
    );
  }
}

const _sampleConsents = [
  MedicalConsentEntity(
    id: 2702,
    name: 'CNS/2026/02702',
    patientMrn: 'MRN-2026-9021',
    consentType: 'invasive_procedure',
    consentTitle: 'موافقة طبية مستنيرة لاستبدال أنبوب التغذية والرعاية المنزلية',
    consentBody:
        'أوافق بصفتي الوكيل الشرعي على إجراء الاستبدال الدوري لأنبوب التغذية الأنفي/المعدي والمتابعة السريرية المنزلية.',
    explainingDoctorName: 'د. طارق المنصور - استشاري الرعاية الممتدة',
    guardianName: 'خالد عبدالرحمن الشهري',
    guardianNationalId: '1098765432',
    guardianRelation: 'الابن - الوكيل الشرعي',
    signedAt: '',
    signatureRef: '',
    state: 'pending_signature',
  ),
  MedicalConsentEntity(
    id: 2701,
    name: 'CNS/2026/02701',
    patientMrn: 'MRN-2026-9021',
    consentType: 'pdpl_privacy',
    consentTitle: 'تفويض ولي الأمر وإقرار حماية البيانات الشخصية PDPL',
    consentBody:
        'أقر بالموافقة على معالجة البيانات الصحية وحفظ السجل الطبي الإلكتروني وفق نظام حماية البيانات الشخصية (PDPL).',
    explainingDoctorName: 'د. طارق المنصور - استشاري الرعاية الممتدة',
    guardianName: 'خالد عبدالرحمن الشهري',
    guardianNationalId: '1098765432',
    guardianRelation: 'الابن - الوكيل الشرعي',
    signedAt: '2026-11-28 11:20',
    signatureRef: 'SIG-CNS-2026-9021',
    state: 'signed',
  ),
];

void main() {
  Widget buildTestWidget(MedicalConsentsCubit cubit) {
    return MaterialApp(
      home: MedicalConsentsScreen(cubitOverride: cubit),
    );
  }

  testWidgets('displays patient header and consents list', (tester) async {
    final repo = FakeMedicalConsentsRepository(consents: _sampleConsents);
    final cubit = MedicalConsentsCubit(repository: repo);
    await cubit.loadConsents(patientId: 101, mrn: 'MRN-2026-9021');

    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    expect(find.text('عبدالرحمن الشهري'), findsOneWidget);
    expect(find.text('MRN-2026-9021'), findsOneWidget);
    expect(
      find.text('موافقة طبية مستنيرة لاستبدال أنبوب التغذية والرعاية المنزلية'),
      findsOneWidget,
    );
    expect(
      find.text('تفويض ولي الأمر وإقرار حماية البيانات الشخصية PDPL'),
      findsOneWidget,
    );
    await cubit.close();
  });

  testWidgets('opens sign consent bottom sheet and enters details',
      (tester) async {
    final repo = FakeMedicalConsentsRepository(consents: _sampleConsents);
    final cubit = MedicalConsentsCubit(repository: repo);
    await cubit.loadConsents(patientId: 101, mrn: 'MRN-2026-9021');

    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    await tester.tap(find.text('توقيع الإقرار إلكترونياً'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'اسم المفوض أو ولي الأمر'),
      'فيصل عبدالرحمن الشهري',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'رقم الهوية الوطنية للمفوض'),
      '1087654321',
    );
    await tester.tap(find.text('اعتماد التوقيع الرقمي'));
    await tester.pumpAndSettle();

    expect(repo.signedGuardianName, 'فيصل عبدالرحمن الشهري');
    expect(repo.signedNationalId, '1087654321');
    expect(find.text('SIG-CNS-2026-9022'), findsOneWidget);
    await cubit.close();
  });

  testWidgets('displays delegation details and consent body', (tester) async {
    final repo = FakeMedicalConsentsRepository(consents: _sampleConsents);
    final cubit = MedicalConsentsCubit(repository: repo);
    await cubit.loadConsents(patientId: 101, mrn: 'MRN-2026-9021');

    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    expect(find.text('خالد عبدالرحمن الشهري'), findsWidgets);
    expect(find.text('1098765432'), findsWidgets);
    expect(
      find.textContaining('الموافقة على معالجة البيانات الصحية'),
      findsOneWidget,
    );
    await cubit.close();
  });

  testWidgets('shows empty state when no consents exist', (tester) async {
    final repo = FakeMedicalConsentsRepository(consents: const []);
    final cubit = MedicalConsentsCubit(repository: repo);
    await cubit.loadConsents(patientId: 101, mrn: 'MRN-2026-9021');

    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    expect(
      find.text('لا توجد موافقات أو إقرارات طبية مسجلة حالياً'),
      findsOneWidget,
    );
    await cubit.close();
  });

  testWidgets('zero overflow on small screen (320x640) with 1.5x text scale',
      (tester) async {
    final repo = FakeMedicalConsentsRepository(consents: _sampleConsents);
    final cubit = MedicalConsentsCubit(repository: repo);
    await cubit.loadConsents(patientId: 101, mrn: 'MRN-2026-9021');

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
        home: MedicalConsentsScreen(cubitOverride: cubit),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    await cubit.close();
  });
}

