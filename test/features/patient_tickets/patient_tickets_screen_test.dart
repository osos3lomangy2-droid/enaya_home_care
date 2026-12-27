import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:enaya_home_care/core/error/failures.dart';
import 'package:enaya_home_care/features/patient_tickets/domain/entities/patient_ticket_entity.dart';
import 'package:enaya_home_care/features/patient_tickets/domain/repositories/patient_tickets_repository.dart';
import 'package:enaya_home_care/features/patient_tickets/presentation/cubit/patient_tickets_cubit.dart';
import 'package:enaya_home_care/features/patient_tickets/presentation/screens/patient_tickets_screen.dart';

class FakePatientTicketsRepository implements PatientTicketsRepository {
  final List<PatientTicketEntity> tickets;
  String? createdSubject;
  String? createdDescription;

  FakePatientTicketsRepository({required this.tickets});

  @override
  Future<Either<Failure, List<PatientTicketEntity>>> getTickets({
    int? patientId,
    String? mrn,
  }) async {
    return Right(tickets);
  }

  @override
  Future<Either<Failure, PatientTicketEntity>> createTicket({
    required int patientId,
    required String ticketCategory,
    required String priority,
    required String subject,
    required String description,
  }) async {
    createdSubject = subject;
    createdDescription = description;
    return Right(
      PatientTicketEntity(
        id: 2803,
        name: 'TKT/2026/02803',
        patientMrn: 'MRN-2026-9021',
        ticketCategory: ticketCategory,
        priority: priority,
        subject: subject,
        description: description,
        slaHours: 4,
        assignedOfficer: 'أ. سارة القحطاني - إدارة علاقات المرضى',
        resolutionNotes: '',
        createdDate: '2026-11-30',
        state: 'open',
      ),
    );
  }
}

const _sampleTickets = [
  PatientTicketEntity(
    id: 2802,
    name: 'TKT/2026/02802',
    patientMrn: 'MRN-2026-9021',
    ticketCategory: 'billing_insurance',
    priority: 'urgent',
    subject: 'استفسار عن تحديث الموافقة التأمينية لباقة التأهيل',
    description:
        'متابعة حالة الموافقة المسبقة لدى شركة بوبا العربية لتمديد الجلسات.',
    slaHours: 4,
    assignedOfficer: 'أ. سارة القحطاني - إدارة علاقات المرضى',
    resolutionNotes: '',
    createdDate: '2026-11-30',
    state: 'investigating',
  ),
  PatientTicketEntity(
    id: 2801,
    name: 'TKT/2026/02801',
    patientMrn: 'MRN-2026-9021',
    ticketCategory: 'facility_equipment',
    priority: 'urgent',
    subject: 'توصيل جهاز شفط إفرازات إضافي للمنزل',
    description: 'تم طلب جهاز شفط احتياطي للرعاية التنفسية المنزلية.',
    slaHours: 4,
    assignedOfficer: 'أ. سارة القحطاني - إدارة علاقات المرضى',
    resolutionNotes:
        'تم تسليم جهاز الشفط المعاير وتركيبه بنجاح بواسطة فريق الإمداد الطبي.',
    createdDate: '2026-11-28',
    state: 'resolved',
  ),
];

void main() {
  Widget buildTestWidget(PatientTicketsCubit cubit) {
    return MaterialApp(
      home: PatientTicketsScreen(cubitOverride: cubit),
    );
  }

  testWidgets('displays patient header and tickets list', (tester) async {
    final repo = FakePatientTicketsRepository(tickets: _sampleTickets);
    final cubit = PatientTicketsCubit(repository: repo);
    await cubit.loadTickets(patientId: 101, mrn: 'MRN-2026-9021');

    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    expect(find.text('عبدالرحمن الشهري'), findsOneWidget);
    expect(find.text('MRN-2026-9021'), findsOneWidget);
    expect(find.text('TKT/2026/02802'), findsOneWidget);
    expect(find.text('TKT/2026/02801'), findsOneWidget);
    await cubit.close();
  });

  testWidgets('opens create ticket bottom sheet and enters details',
      (tester) async {
    final repo = FakePatientTicketsRepository(tickets: _sampleTickets);
    final cubit = PatientTicketsCubit(repository: repo);
    await cubit.loadTickets(patientId: 101, mrn: 'MRN-2026-9021');

    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, -350));
    await tester.pumpAndSettle();
    await tester.tap(find.text('رفع بلاغ أو شكوى متابعة'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'عنوان البلاغ'),
      'تأخر زيارة التمريض المسائية',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'تفاصيل البلاغ والملاحظات'),
      'يرجى تأكيد موعد الزيارة المسائية',
    );
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -250),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('إرسال البلاغ'));
    await tester.pumpAndSettle();

    expect(repo.createdSubject, 'تأخر زيارة التمريض المسائية');
    expect(repo.createdDescription, 'يرجى تأكيد موعد الزيارة المسائية');
    expect(find.text('TKT/2026/02803'), findsOneWidget);
    await cubit.close();
  });

  testWidgets('displays resolution notes and SLA duration', (tester) async {
    final repo = FakePatientTicketsRepository(tickets: _sampleTickets);
    final cubit = PatientTicketsCubit(repository: repo);
    await cubit.loadTickets(patientId: 101, mrn: 'MRN-2026-9021');

    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    expect(find.text('4 ساعات'), findsWidgets);
    expect(
      find.textContaining('تم تسليم جهاز الشفط المعاير وتركيبه بنجاح'),
      findsOneWidget,
    );
    await cubit.close();
  });

  testWidgets('shows empty state when no tickets exist', (tester) async {
    final repo = FakePatientTicketsRepository(tickets: const []);
    final cubit = PatientTicketsCubit(repository: repo);
    await cubit.loadTickets(patientId: 101, mrn: 'MRN-2026-9021');

    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    expect(
      find.text('لا توجد بلاغات أو شكاوى مسجلة حالياً'),
      findsOneWidget,
    );
    await cubit.close();
  });

  testWidgets('zero overflow on small screen (320x640) with 1.5x text scale',
      (tester) async {
    final repo = FakePatientTicketsRepository(tickets: _sampleTickets);
    final cubit = PatientTicketsCubit(repository: repo);
    await cubit.loadTickets(patientId: 101, mrn: 'MRN-2026-9021');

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
        home: PatientTicketsScreen(cubitOverride: cubit),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    await cubit.close();
  });
}

