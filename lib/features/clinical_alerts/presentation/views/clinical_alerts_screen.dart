import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/entities/clinical_alert_entity.dart';
import '../cubit/clinical_alerts_cubit.dart';
import '../cubit/clinical_alerts_state.dart';

class ClinicalAlertsScreen extends StatelessWidget {
  final int patientId;
  final String patientName;
  final String patientMrn;
  final String patientPhone;
  final ClinicalAlertsCubit? cubitOverride;

  const ClinicalAlertsScreen({
    super.key,
    required this.patientId,
    this.patientName = '',
    this.patientMrn = '',
    this.patientPhone = '',
    this.cubitOverride,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveName = patientName.trim();
    final effectiveMrn = patientMrn.trim();
    final effectivePhone = patientPhone.trim();

    if (cubitOverride != null) {
      return BlocProvider.value(
        value: cubitOverride!
          ..loadClinicalAlerts(
            mrn: effectiveMrn,
            phone: effectivePhone,
            patientId: patientId,
          ),
        child: _ClinicalAlertsBody(
          patientName: effectiveName,
          patientMrn: effectiveMrn,
        ),
      );
    }

    return BlocProvider(
      create: (_) => sl<ClinicalAlertsCubit>()
        ..loadClinicalAlerts(
          mrn: effectiveMrn,
          phone: effectivePhone,
          patientId: patientId,
        ),
      child: _ClinicalAlertsBody(
        patientName: effectiveName,
        patientMrn: effectiveMrn,
      ),
    );
  }
}

class _ClinicalAlertsBody extends StatelessWidget {
  final String patientName;
  final String patientMrn;

  const _ClinicalAlertsBody({
    required this.patientName,
    required this.patientMrn,
  });

  void _showAcknowledgeConfirmationDialog(
    BuildContext context,
    ClinicalAlertsLoaded state,
  ) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Icon(
                  Icons.verified_rounded,
                  color: AppColors.successGreen,
                  size: 26,
                ),
                Text(
                  'تم تأكيد استلام التنبيه',
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyTajawal,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: AppColors.getHeading(context),
                  ),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Text(
                state.confirmationMessage ??
                    'تم تأكيد استلام التنبيه السريري وتوثيق التدخل بنجاح.',
                style: TextStyle(
                  fontFamily: AppTypography.fontFamilyCairo,
                  fontSize: 13,
                  color: AppColors.getTextSecondary(context),
                ),
              ),
            ),
            actions: [
              ElevatedButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryTeal,
                  foregroundColor: Colors.white,
                ),
                child: const Text(
                  'حسناً',
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyTajawal,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Color _levelColor(String level) {
    switch (level) {
      case 'critical':
        return AppColors.primaryTeal;
      case 'urgent':
        return AppColors.headingPetrol;
      default:
        return AppColors.headingPetrol;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'التنبيهات الطبية والمتابعة العاجلة',
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyTajawal,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: AppColors.primaryTeal,
          foregroundColor: Colors.white,
        ),
        body: BlocConsumer<ClinicalAlertsCubit, ClinicalAlertsState>(
          listener: (context, state) {
            if (state is ClinicalAlertsLoaded) {
              if (state.errorMessage != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      state.errorMessage!,
                      style: const TextStyle(
                        fontFamily: AppTypography.fontFamilyCairo,
                      ),
                    ),
                    backgroundColor: AppColors.primaryTeal,
                  ),
                );
                context.read<ClinicalAlertsCubit>().clearFeedback();
              } else if (state.confirmationMessage != null) {
                _showAcknowledgeConfirmationDialog(context, state);
                context.read<ClinicalAlertsCubit>().clearFeedback();
              }
            }
          },
          builder: (context, state) {
            if (state is ClinicalAlertsLoading ||
                state is ClinicalAlertsInitial) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is ClinicalAlertsError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Text(
                    state.message,
                    style: const TextStyle(
                      fontFamily: AppTypography.fontFamilyCairo,
                      color: AppColors.primaryTeal,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }

            final loaded = state as ClinicalAlertsLoaded;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildPatientHeader(context),
                  const SizedBox(height: AppSpacing.md),
                  _buildEarlyWarningBanner(context, loaded.alerts),
                  const SizedBox(height: AppSpacing.md),
                  if (loaded.alerts.isEmpty)
                    _buildEmptyState(context)
                  else
                    ...loaded.alerts.map(
                      (alert) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: _buildAlertCard(
                          context,
                          alert,
                          loaded.isSubmitting,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPatientHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.primaryTeal.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(
          color: AppColors.primaryTeal.withValues(alpha: 0.25),
        ),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Icon(
                Icons.monitor_heart_rounded,
                color: AppColors.primaryTeal,
                size: 28,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    patientName,
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamilyTajawal,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: AppColors.getHeading(context),
                    ),
                  ),
                  Text(
                    'مؤشر الإنذار المبكر والتدخل السريع',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamilyCairo,
                      fontSize: 12,
                      color: AppColors.getTextSecondary(context),
                    ),
                  ),
                ],
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.getSurface(context),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.getBorder(context)),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                patientMrn,
                style: const TextStyle(
                  fontFamily: AppTypography.fontFamilyTajawal,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: AppColors.primaryTeal,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEarlyWarningBanner(
    BuildContext context,
    List<ClinicalAlertEntity> alerts,
  ) {
    final activeAlerts =
        alerts.where((a) => a.state != 'resolved').toList();
    final hasActive = activeAlerts.isNotEmpty;
    final bannerColor =
        hasActive ? AppColors.primaryTeal : AppColors.successGreen;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: bannerColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: bannerColor.withValues(alpha: 0.35)),
      ),
      child: Wrap(
        spacing: 10,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Icon(
            hasActive
                ? Icons.warning_amber_rounded
                : Icons.verified_user_rounded,
            color: bannerColor,
            size: 24,
          ),
          Text(
            hasActive
                ? 'نظام الإنذار المبكر: يوجد ${activeAlerts.length} تنبيه سريري نشط يتطلب المتابعة'
                : 'جميع المؤشرات الحيوية مستقرة ولا توجد تنبيهات طارئة نشطة',
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              fontWeight: FontWeight.w700,
              fontSize: 13,
              color: bannerColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      key: const Key('clinical_alerts_empty_state'),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.getBorder(context)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.monitor_heart_outlined,
            size: 40,
            color: AppColors.getTextSecondary(context),
          ),
          const SizedBox(height: 10),
          Text(
            'لا توجد تنبيهات طبية نشطة حالياً',
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyTajawal,
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: AppColors.getHeading(context),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            'سيتم إشعار الفريق الطبي والمريض فوراً عند رصد أي تغير في المؤشرات الحيوية.',
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              fontSize: 13,
              color: AppColors.getTextSecondary(context),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAlertCard(
    BuildContext context,
    ClinicalAlertEntity alert,
    bool isSubmitting,
  ) {
    final severityColor = _levelColor(alert.alertLevel);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(
          color: severityColor.withValues(alpha: 0.45),
          width: 1.3,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: severityColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  alert.alertLevelName,
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyTajawal,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: severityColor,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.primaryTeal.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  alert.stateName,
                  style: const TextStyle(
                    fontFamily: AppTypography.fontFamilyTajawal,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: AppColors.primaryTeal,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            alert.triggerParameterName,
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyTajawal,
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: AppColors.getHeading(context),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              _metricBox(
                context,
                label: 'القيمة المسجلة',
                value: alert.triggerValue,
                color: severityColor,
              ),
              _metricBox(
                context,
                label: 'القيمة المرجعية الآمنة',
                value: alert.thresholdValue,
                color: AppColors.successGreen,
              ),
              _metricBox(
                context,
                label: 'زمن الاستجابة',
                value: '${alert.responseTimeMinutes} دقيقة',
                color: AppColors.primaryTeal,
              ),
            ],
          ),
          const SizedBox(height: 10),
          _infoLine(context, 'الطبيب المشرف: ', alert.attendingDoctorName),
          const SizedBox(height: 4),
          _infoLine(context, 'الممرضة المستجيبة: ', alert.assignedNurseName),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.getPrimaryLight(context),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'الإجراء الطبي المتخذ',
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyTajawal,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: AppColors.getHeading(context),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  alert.clinicalActionTaken.isNotEmpty
                      ? alert.clinicalActionTaken
                      : 'جاري المتابعة والتقييم الطبي.',
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyCairo,
                    fontSize: 13,
                    color: AppColors.getTextSecondary(context),
                  ),
                ),
              ],
            ),
          ),
          if (alert.state != 'acknowledged' && alert.state != 'resolved') ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                key: Key('acknowledge_alert_btn_${alert.id}'),
                onPressed: isSubmitting
                    ? null
                    : () => context
                        .read<ClinicalAlertsCubit>()
                        .acknowledgeAlert(
                          alertId: alert.id,
                          actionNotes:
                              'تم استلام التنبيه وتوثيق التدخل الفوري من تطبيق المريض',
                        ),
                icon: isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.check_circle_outline_rounded),
                label: const Text(
                  'تأكيد استلام التنبيه وتوثيق التدخل',
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyTajawal,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryTeal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _metricBox(
    BuildContext context, {
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              fontSize: 12,
              color: AppColors.getTextSecondary(context),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyTajawal,
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoLine(
    BuildContext context,
    String label,
    String value,
  ) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: label,
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              fontSize: 13,
              color: AppColors.getTextSecondary(context),
            ),
          ),
          TextSpan(
            text: value,
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              fontWeight: FontWeight.w700,
              fontSize: 13,
              color: AppColors.getHeading(context),
            ),
          ),
        ],
      ),
    );
  }
}

