import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:enaya_home_care/features/live_tracking/domain/entities/ambulance_tracking_entity.dart';
import 'package:enaya_home_care/features/live_tracking/domain/repositories/live_tracking_repository.dart';
import 'package:enaya_home_care/features/live_tracking/presentation/cubit/live_tracking_cubit.dart';
import 'package:enaya_home_care/features/live_tracking/presentation/screens/live_tracking_screen.dart';

class FakeLiveTrackingRepository implements LiveTrackingRepository {
  final AmbulanceTrackingEntity? trackingToReturn;

  FakeLiveTrackingRepository({this.trackingToReturn});

  @override
  Future<AmbulanceTrackingEntity?> getActiveTracking({
    String? mrn,
    String? phone,
    int? patientId,
  }) async {
    return trackingToReturn;
  }
}

void main() {
  const tTracking = AmbulanceTrackingEntity(
    id: 101,
    name: 'TRK/2026/00101',
    patientId: 101,
    patientName: 'عبدالرحمن الشهري',
    patientMrn: 'MRN-2026-9021',
    serviceType: 'home_visit',
    serviceTypeName: 'زيارة رعاية منزلية',
    driverName: 'الكابتن محمد العمري',
    driverPhone: '+966501234567',
    vehiclePlate: 'أ ب ج 9021',
    currentLatitude: 24.7136,
    currentLongitude: 46.6753,
    destinationAddress: 'حي النرجس، شارع أنس بن مالك، الرياض',
    estimatedArrivalMinutes: 14,
    state: 'en_route',
    notes: 'الفريق الطبي في الطريق لإجراء جلسة الرعاية الميدانية.',
  );

  Widget buildTestWidget(LiveTrackingCubit cubit) {
    return MaterialApp(
      home: LiveTrackingScreen(
        cubitOverride: cubit,
      ),
    );
  }

  testWidgets('renders active tracking details and driver info correctly',
      (tester) async {
    final repo = FakeLiveTrackingRepository(trackingToReturn: tTracking);
    final cubit = LiveTrackingCubit(repository: repo);

    await tester.pumpWidget(buildTestWidget(cubit));
    cubit.loadActiveTracking();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('التتبع الميداني المباشر'), findsWidgets);
    expect(find.text('عبدالرحمن الشهري'), findsOneWidget);
    expect(find.text('MRN-2026-9021'), findsOneWidget);
    expect(find.text('الكابتن محمد العمري'), findsOneWidget);
    expect(find.text('لوحة: أ ب ج 9021'), findsOneWidget);
    expect(find.text('14'), findsOneWidget);
    expect(find.text('دقيقة'), findsOneWidget);
    expect(find.text('حي النرجس، شارع أنس بن مالك، الرياض'), findsOneWidget);
    expect(find.text('تم التعيين'), findsOneWidget);
    expect(find.text('في الطريق'), findsOneWidget);
    expect(find.text('وصل الموقع'), findsOneWidget);
    expect(find.text('اكتملت الزيارة'), findsOneWidget);
  });

  testWidgets('call driver button triggers snackbar confirmation',
      (tester) async {
    final repo = FakeLiveTrackingRepository(trackingToReturn: tTracking);
    final cubit = LiveTrackingCubit(repository: repo);

    await tester.pumpWidget(buildTestWidget(cubit));
    cubit.loadActiveTracking();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    final callBtn = find.text('اتصال بالطاقم الميداني (+966501234567)');
    expect(callBtn, findsOneWidget);

    await tester.scrollUntilVisible(callBtn, 100);
    await tester.pumpAndSettle();

    await tester.tap(callBtn);
    await tester.pump();

    expect(find.textContaining('جاري الاتصال بالسائق الميداني'), findsOneWidget);
  });

  testWidgets('renders correctly without overflow on small screens with high text scale',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final repo = FakeLiveTrackingRepository(trackingToReturn: tTracking);
    final cubit = LiveTrackingCubit(repository: repo);

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(320, 640),
            textScaler: TextScaler.linear(1.5),
          ),
          child: LiveTrackingScreen(cubitOverride: cubit),
        ),
      ),
    );
    cubit.loadActiveTracking();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
    expect(find.text('عبدالرحمن الشهري'), findsOneWidget);
  });

  testWidgets('shows empty state message when no active tracking is found',
      (tester) async {
    final repo = FakeLiveTrackingRepository(trackingToReturn: null);
    final cubit = LiveTrackingCubit(repository: repo);

    await tester.pumpWidget(buildTestWidget(cubit));
    cubit.loadActiveTracking();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('لا توجد رحلات تتبع نشطة حالياً'), findsOneWidget);
  });
}
