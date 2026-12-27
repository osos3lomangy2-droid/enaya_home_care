import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:enaya_home_care/core/error/failures.dart';
import 'package:enaya_home_care/features/notifications/domain/entities/patient_notification_entity.dart';
import 'package:enaya_home_care/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:enaya_home_care/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:enaya_home_care/features/notifications/presentation/views/notifications_screen.dart';

class FakeNotificationsRepository implements NotificationsRepository {
  @override
  Future<Either<Failure, List<PatientNotificationEntity>>> getNotifications({
    String? mrn,
    String? phone,
  }) async {
    return const Right([
      PatientNotificationEntity(
        id: 901,
        name: 'NOTIF/2026/00901',
        patientId: 101,
        patientName: 'عبدالرحمن الشهري',
        patientMrn: 'MRN-2026-9021',
        title: 'تقرير فحص معتمد',
        body: 'تم اعتماد نتيجة فحص السكر التراكمي ووظائف الكلى وجاهزة للاطلاع والتحميل الآن',
        type: PatientNotificationType.report,
        isRead: false,
        date: '2026-11-28 16:15',
        timeAgo: 'منذ ساعة',
        actionRoute: '/reports',
      ),
      PatientNotificationEntity(
        id: 902,
        name: 'NOTIF/2026/00902',
        patientId: 101,
        patientName: 'عبدالرحمن الشهري',
        patientMrn: 'MRN-2026-9021',
        title: 'موعد رعاية منزلية',
        body: 'تأكيد موعد زيارة أخصائي العلاج الطبيعي غداً الساعة 10:00 صباحاً',
        type: PatientNotificationType.homeCare,
        isRead: false,
        date: '2026-11-28 15:10',
        timeAgo: 'منذ ساعتين',
        actionRoute: '/home-care',
      ),
      PatientNotificationEntity(
        id: 903,
        name: 'NOTIF/2026/00903',
        patientId: 101,
        patientName: 'عبدالرحمن الشهري',
        patientMrn: 'MRN-2026-9021',
        title: 'وصفة دواء معتمدة',
        body: 'تمت الموافقة على إعادة صرف دواء أملوديبين 5 ملغ من صيدلية المستشفى',
        type: PatientNotificationType.prescription,
        isRead: false,
        date: '2026-11-28 13:40',
        timeAgo: 'منذ 3 ساعات',
        actionRoute: '/prescriptions',
      ),
      PatientNotificationEntity(
        id: 904,
        name: 'NOTIF/2026/00904',
        patientId: 101,
        patientName: 'عبدالرحمن الشهري',
        patientMrn: 'MRN-2026-9021',
        title: 'فاتورة وسداد إلكتروني',
        body: 'تم استلام سداد الفاتورة بنجاح وإصدار الإيصال الإلكتروني المعتمد',
        type: PatientNotificationType.invoice,
        isRead: true,
        date: '2026-11-27 18:00',
        timeAgo: 'منذ يوم',
        actionRoute: '/invoices',
      ),
    ]);
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> markRead({
    int? notificationId,
    bool markAllRead = false,
    String? mrn,
  }) async {
    return Right({
      'status': 'success',
      'message': markAllRead
          ? 'تم تحديد جميع الإشعارات كمقروءة بنجاح'
          : 'تم تمييز الإشعار كمقروء',
    });
  }
}

void main() {
  Widget buildTestWidget(NotificationsCubit cubit) {
    return MaterialApp(
      home: NotificationsScreen(
        patientId: 101,
        patientName: 'عبدالرحمن الشهري',
        patientMrn: 'MRN-2026-9021',
        cubitOverride: cubit,
      ),
    );
  }

  testWidgets('displays patient header and notification cards',
      (WidgetTester tester) async {
    final cubit = NotificationsCubit(repository: FakeNotificationsRepository());
    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    expect(find.text('عبدالرحمن الشهري'), findsOneWidget);
    expect(find.text('MRN-2026-9021'), findsOneWidget);
    expect(find.text('تقرير فحص معتمد'), findsOneWidget);
    expect(find.text('موعد رعاية منزلية'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('filters between unread and category tabs',
      (WidgetTester tester) async {
    final cubit = NotificationsCubit(repository: FakeNotificationsRepository());
    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('filter_unread')));
    await tester.pumpAndSettle();
    expect(find.text('تقرير فحص معتمد'), findsOneWidget);
    expect(find.text('فاتورة وسداد إلكتروني'), findsNothing);

    await tester.tap(find.byKey(const Key('filter_invoices')));
    await tester.pumpAndSettle();
    expect(find.text('فاتورة وسداد إلكتروني'), findsOneWidget);
    expect(find.text('تقرير فحص معتمد'), findsNothing);
  });

  testWidgets('marks all notifications as read and updates unread counter',
      (WidgetTester tester) async {
    final cubit = NotificationsCubit(repository: FakeNotificationsRepository());
    await tester.pumpWidget(buildTestWidget(cubit));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('mark_all_read_button')));
    await tester.pumpAndSettle();

    expect(find.text('0'), findsOneWidget);
    expect(find.byKey(const Key('unread_dot_901')), findsNothing);
  });

  testWidgets('zero overflow on 320x640 screen with 1.5x text scale',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final cubit = NotificationsCubit(repository: FakeNotificationsRepository());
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

