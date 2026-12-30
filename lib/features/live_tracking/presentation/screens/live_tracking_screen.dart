import 'package:flutter/material.dart';
import 'package:enaya_home_care/core/design_system/widgets/enaya_loaders.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/entities/ambulance_tracking_entity.dart';
import '../cubit/live_tracking_cubit.dart';
import '../cubit/live_tracking_state.dart';

class LiveTrackingScreen extends StatelessWidget {
  final LiveTrackingCubit? cubitOverride;

  const LiveTrackingScreen({super.key, this.cubitOverride});

  @override
  Widget build(BuildContext context) {
    if (cubitOverride != null) {
      return BlocProvider.value(
        value: cubitOverride!,
        child: const _LiveTrackingView(),
      );
    }
    return BlocProvider(
      create: (_) => sl<LiveTrackingCubit>()..loadActiveTracking(),
      child: const _LiveTrackingView(),
    );
  }
}

class _LiveTrackingView extends StatefulWidget {
  const _LiveTrackingView();

  @override
  State<_LiveTrackingView> createState() => _LiveTrackingViewState();
}

class _LiveTrackingViewState extends State<_LiveTrackingView>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );
    final isTest = WidgetsBinding.instance is! WidgetsFlutterBinding;
    if (!isTest) {
      _animController.repeat();
    } else {
      _animController.value = 0.5;
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      appBar: AppBar(
        title: const Text(
          'التتبع الميداني المباشر',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'تحديث الموقع',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              context.read<LiveTrackingCubit>().loadActiveTracking();
            },
          ),
        ],
      ),
      body: BlocBuilder<LiveTrackingCubit, LiveTrackingState>(
        builder: (context, state) {
          if (state is LiveTrackingLoading) {
            return const EnayaBrandLoader(message: 'جاري تحديد موقع الفريق الطبي...');
          }

          if (state is LiveTrackingError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 48,
                      color: AppColors.primaryTeal,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 14,
                        color: AppColors.getTextPrimary(context),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        context.read<LiveTrackingCubit>().loadActiveTracking();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryTeal,
                        foregroundColor: Colors.white,
                      ),
                      child: const Text(
                        'إعادة المحاولة',
                        style: TextStyle(fontFamily: 'Cairo'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is LiveTrackingLoaded) {
            final tracking = state.tracking;
            if (tracking == null) {
              return const Center(
                child: Text(
                  'لا توجد رحلات تتبع نشطة حالياً',
                  style: TextStyle(fontFamily: 'Cairo', fontSize: 15),
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildPatientHeader(tracking),
                  const SizedBox(height: 12),
                  _buildEtaBanner(tracking),
                  const SizedBox(height: 14),
                  _buildMapRadarCanvas(tracking),
                  const SizedBox(height: 14),
                  _buildStepTracker(tracking),
                  const SizedBox(height: 14),
                  _buildDriverCard(context, tracking),
                  const SizedBox(height: 14),
                  _buildTripDetailsCard(tracking),
                  const SizedBox(height: 24),
                ],
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildPatientHeader(AmbulanceTrackingEntity tracking) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 6,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            runSpacing: 2,
            children: [
              const Icon(
                Icons.person_pin_rounded,
                size: 20,
                color: AppColors.primaryTeal,
              ),
              Text(
                tracking.patientName,
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.headingPetrol,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.primaryTeal.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              tracking.patientMrn,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryTeal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEtaBanner(AmbulanceTrackingEntity tracking) {
    final isArrived = tracking.state == 'arrived';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isArrived ? AppColors.accentEmerald : AppColors.headingPetrol,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 2,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryTealDark,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Text(
                      tracking.stateDisplayName,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                tracking.name,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12,
                  color: Colors.white.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            isArrived
                ? 'وصل الفريق الميداني إلى موقعك الآن'
                : 'الوقت التقديري للوصول',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 13,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: 4),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            runSpacing: 2,
            children: [
              Text(
                isArrived ? 'وصل الآن' : '${tracking.estimatedArrivalMinutes}',
                style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              if (!isArrived) ...[
                const Text(
                  'دقيقة',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMapRadarCanvas(AmbulanceTrackingEntity tracking) {
    return Container(
      height: 220,
      decoration: BoxDecoration(
        color: AppColors.headingPetrol,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.darkSurface),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            AnimatedBuilder(
              animation: _animController,
              builder: (context, child) {
                return CustomPaint(
                  size: const Size(double.infinity, 220),
                  painter: _RouteRadarPainter(
                    animationValue: _animController.value,
                    progressStep: tracking.progressStepIndex,
                  ),
                );
              },
            ),
            Positioned(
              top: 12,
              right: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.darkSurface.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.gps_fixed_rounded,
                      size: 14,
                      color: AppColors.primaryTealDark,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'تتبع مباشر عبر الأقمار الصناعية',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12,
                        color: AppColors.darkTextPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 12,
              left: 12,
              right: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.headingPetrol.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.darkBorder),
                ),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    const Text(
                      'عناية للرعاية المنزلية',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12,
                        color: AppColors.darkTextSecondary,
                      ),
                    ),
                    const Text(
                      'موقع المريض (الرياض)',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12,
                        color: AppColors.primaryTealDark,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepTracker(AmbulanceTrackingEntity tracking) {
    final steps = [
      'تم التعيين',
      'في الطريق',
      'وصل الموقع',
      'اكتملت الزيارة',
    ];
    final currentIndex = tracking.progressStepIndex;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'مراحل الرحلة الميدانية',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: AppColors.headingPetrol,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: List.generate(steps.length, (index) {
              final isPassed = index <= currentIndex;
              final isCurrent = index == currentIndex;

              return Expanded(
                child: Column(
                  children: [
                    Row(
                      children: [
                        if (index > 0)
                          Expanded(
                            child: Container(
                              height: 3,
                              color: isPassed
                                  ? AppColors.primaryTeal
                                  : Colors.grey.shade200,
                            ),
                          ),
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isPassed
                                ? AppColors.primaryTeal
                                : Colors.grey.shade100,
                            border: Border.all(
                              color: isCurrent
                                  ? AppColors.headingPetrol
                                  : (isPassed
                                      ? AppColors.primaryTeal
                                      : Colors.grey.shade300),
                              width: isCurrent ? 2.5 : 1,
                            ),
                          ),
                          child: Icon(
                            isPassed ? Icons.check_rounded : Icons.circle,
                            size: isPassed ? 14 : 6,
                            color: isPassed ? Colors.white : Colors.grey.shade400,
                          ),
                        ),
                        if (index < steps.length - 1)
                          Expanded(
                            child: Container(
                              height: 3,
                              color: index < currentIndex
                                  ? AppColors.primaryTeal
                                  : Colors.grey.shade200,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      steps[index],
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 12,
                        fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                        color: isCurrent
                            ? AppColors.primaryTeal
                            : (isPassed
                                ? AppColors.darkBorder
                                : Colors.grey.shade400),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildDriverCard(
      BuildContext context, AmbulanceTrackingEntity tracking) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.primaryTeal.withValues(alpha: 0.1),
                child: const Icon(
                  Icons.local_shipping_rounded,
                  color: AppColors.primaryTeal,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tracking.driverName,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.headingPetrol,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Text(
                          'لوحة: ${tracking.vehiclePlate}',
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textMuted,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            tracking.serviceTypeName,
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: AppColors.primaryTeal,
                    content: Text(
                      'جاري الاتصال بالسائق الميداني: ${tracking.driverPhone}',
                      style: const TextStyle(fontFamily: 'Cairo'),
                    ),
                  ),
                );
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primaryTeal,
                side: const BorderSide(color: AppColors.primaryTeal),
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  const Icon(Icons.phone_in_talk_rounded, size: 18),
                  Text(
                    'اتصال بالطاقم الميداني (${tracking.driverPhone})',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTripDetailsCard(AmbulanceTrackingEntity tracking) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'تفاصيل وجهة المريض والمسار',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: AppColors.headingPetrol,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.location_on_rounded,
                size: 20,
                color: AppColors.primaryTeal,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  tracking.destinationAddress,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          if (tracking.notes.isNotEmpty) ...[
            const SizedBox(height: 10),
            const Divider(height: 1, color: AppColors.border),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: AppColors.textMuted,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    tracking.notes,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _RouteRadarPainter extends CustomPainter {
  final double animationValue;
  final int progressStep;

  _RouteRadarPainter({
    required this.animationValue,
    required this.progressStep,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = AppColors.darkSurface.withValues(alpha: 0.6)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    const gridSize = 25.0;
    for (double x = 0; x < size.width; x += gridSize) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += gridSize) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final pStart = Offset(size.width * 0.15, size.height * 0.7);
    final pEnd = Offset(size.width * 0.85, size.height * 0.3);
    final pControl = Offset(size.width * 0.5, size.height * 0.85);

    final path = Path();
    path.moveTo(pStart.dx, pStart.dy);
    path.quadraticBezierTo(pControl.dx, pControl.dy, pEnd.dx, pEnd.dy);

    final pathPaint = Paint()
      ..color = AppColors.headingPetrol
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    canvas.drawPath(path, pathPaint);

    final dashPaint = Paint()
      ..color = AppColors.primaryTealDark
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final dashMetrics = path.computeMetrics().first;
    final totalLength = dashMetrics.length;

    double travelFraction;
    switch (progressStep) {
      case 0:
        travelFraction = 0.15;
        break;
      case 1:
        travelFraction = 0.55;
        break;
      case 2:
      case 3:
      default:
        travelFraction = 0.95;
        break;
    }

    final currentLength = totalLength * travelFraction;
    final subPath = dashMetrics.extractPath(0, currentLength);
    canvas.drawPath(subPath, dashPaint);

    final tangent = dashMetrics.getTangentForOffset(currentLength);
    if (tangent != null) {
      final pos = tangent.position;

      final radarRadius = 16.0 + (animationValue * 18.0);
      final radarPaint = Paint()
        ..color = AppColors.primaryTealDark
            .withValues(alpha: (1.0 - animationValue).clamp(0.0, 1.0) * 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawCircle(pos, radarRadius, radarPaint);

      final carBgPaint = Paint()
        ..color = AppColors.primaryTeal
        ..style = PaintingStyle.fill;
      canvas.drawCircle(pos, 10, carBgPaint);

      final carCenterPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill;
      canvas.drawCircle(pos, 4, carCenterPaint);
    }

    final startPinPaint = Paint()
      ..color = AppColors.textMuted
      ..style = PaintingStyle.fill;
    canvas.drawCircle(pStart, 6, startPinPaint);

    final endPinPaint = Paint()
      ..color = AppColors.primaryTeal
      ..style = PaintingStyle.fill;
    canvas.drawCircle(pEnd, 7, endPinPaint);
    final endInnerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(pEnd, 3, endInnerPaint);
  }

  @override
  bool shouldRepaint(covariant _RouteRadarPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue ||
        oldDelegate.progressStep != progressStep;
  }
}
