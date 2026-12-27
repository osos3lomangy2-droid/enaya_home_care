import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../../core/design_system/widgets/enaya_card.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/entities/medication_item_entity.dart';
import '../../domain/entities/prescription_entity.dart';
import '../cubit/prescriptions_cubit.dart';
import '../cubit/prescriptions_state.dart';

class PrescriptionsScreen extends StatelessWidget {
  final int patientId;
  final String patientName;
  final String patientMrn;
  final bool isEmbedded;

  const PrescriptionsScreen({
    super.key,
    this.patientId = 101,
    this.patientName = 'عبدالرحمن الشهري',
    this.patientMrn = 'MRN-2026-9021',
    this.isEmbedded = false,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedName = patientName.trim().isNotEmpty ? patientName : 'عبدالرحمن الشهري';
    final resolvedMrn = patientMrn.trim().isNotEmpty ? patientMrn : 'MRN-2026-9021';

    return BlocProvider(
      create: (_) => sl<PrescriptionsCubit>()
        ..fetchPrescriptions(
          patientId: patientId,
          mrn: resolvedMrn,
        ),
      child: _PrescriptionsView(
        patientName: resolvedName,
        patientMrn: resolvedMrn,
        isEmbedded: isEmbedded,
      ),
    );
  }
}

class _PrescriptionsView extends StatelessWidget {
  final String patientName;
  final String patientMrn;
  final bool isEmbedded;

  const _PrescriptionsView({
    required this.patientName,
    required this.patientMrn,
    this.isEmbedded = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      appBar: isEmbedded
          ? null
          : AppBar(
        title: const Text(
          'الوصفات الدوائية والجرعات',
          style: TextStyle(
            fontFamily: AppTypography.fontFamilyTajawal,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColors.getSurface(context),
        foregroundColor: AppColors.getHeading(context),
      ),
      body: BlocConsumer<PrescriptionsCubit, PrescriptionsState>(
        listener: (context, state) {
          if (state is PrescriptionsLoaded && state.feedbackMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  state.feedbackMessage!,
                  style: const TextStyle(fontFamily: AppTypography.fontFamilyCairo),
                ),
                backgroundColor: AppColors.primaryTeal,
              ),
            );
            context.read<PrescriptionsCubit>().clearFeedback();
          }
        },
        builder: (context, state) {
          if (state is PrescriptionsLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is PrescriptionsError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 48,
                      color: AppColors.vitalCritical,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamilyCairo,
                        color: AppColors.getTextSecondary(context),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryTeal,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => context
                          .read<PrescriptionsCubit>()
                          .fetchPrescriptions(mrn: patientMrn),
                      child: const Text(
                        'إعادة المحاولة',
                        style: TextStyle(fontFamily: AppTypography.fontFamilyCairo),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is PrescriptionsLoaded) {
            return RefreshIndicator(
              onRefresh: () async {
                await context
                    .read<PrescriptionsCubit>()
                    .fetchPrescriptions(mrn: patientMrn);
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildPatientHeader(context),
                    const SizedBox(height: AppSpacing.md),
                    _buildFilterChips(context, state.activeFilter),
                    const SizedBox(height: AppSpacing.md),
                    if (state.filteredPrescriptions.isEmpty)
                      _buildEmptyState(context)
                    else
                      ...state.filteredPrescriptions.map(
                        (rx) => _buildPrescriptionCard(
                          context,
                          rx,
                          requestingLineId: state.requestingLineId,
                        ),
                      ),
                    const SizedBox(height: AppSpacing.xl),
                  ],
                ),
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildPatientHeader(BuildContext context) {
    return EnayaCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primaryTeal.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.medication_rounded,
              color: AppColors.primaryTeal,
              size: 26,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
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
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'رقم الملف الطبي:',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamilyCairo,
                        fontSize: 12,
                        color: AppColors.getTextSecondary(context),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.getPrimaryLight(context),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        patientMrn,
                        style: const TextStyle(
                          fontFamily: AppTypography.fontFamilyTajawal,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryTeal,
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
    );
  }

  Widget _buildFilterChips(BuildContext context, PrescriptionFilter activeFilter) {
    final filters = <(PrescriptionFilter, String)>[
      (PrescriptionFilter.all, 'الكل'),
      (PrescriptionFilter.active, 'الوصفات السارية'),
      (PrescriptionFilter.dispensed, 'المصروفة'),
      (PrescriptionFilter.previous, 'السابقة'),
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: filters.map((item) {
        final filter = item.$1;
        final label = item.$2;
        final isSelected = activeFilter == filter;

        return ChoiceChip(
          label: Text(
            label,
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected ? Colors.white : AppColors.getTextPrimary(context),
            ),
          ),
          selected: isSelected,
          selectedColor: AppColors.primaryTeal,
          backgroundColor: AppColors.getSurface(context),
          side: BorderSide(
            color: isSelected ? AppColors.primaryTeal : AppColors.getBorder(context),
          ),
          onSelected: (_) => context.read<PrescriptionsCubit>().setFilter(filter),
        );
      }).toList(),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return EnayaCard(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        children: [
          Icon(
            Icons.medication_liquid_outlined,
            size: 44,
            color: AppColors.getTextSecondary(context),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'لا توجد وصفات دوائية ضمن هذا التصنيف حالياً',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              fontSize: 14,
              color: AppColors.getTextSecondary(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrescriptionCard(
    BuildContext context,
    PrescriptionEntity rx, {
    int? requestingLineId,
  }) {
    final statusColor = _statusColor(rx.state);

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: EnayaCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Prescription Header
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    const Icon(
                      Icons.description_outlined,
                      size: 18,
                      color: AppColors.primaryTeal,
                    ),
                    Text(
                      rx.name,
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamilyTajawal,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: AppColors.getHeading(context),
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    rx.stateLabel,
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamilyTajawal,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Doctor and Date
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.medical_services_outlined,
                      size: 15,
                      color: AppColors.getTextSecondary(context),
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        rx.doctorName,
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamilyCairo,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.getTextPrimary(context),
                        ),
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 14,
                      color: AppColors.getTextSecondary(context),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      rx.date,
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamilyTajawal,
                        fontSize: 12,
                        color: AppColors.getTextSecondary(context),
                      ),
                    ),
                  ],
                ),
              ],
            ),

            if (rx.diagnosis.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                'التشخيص: ${rx.diagnosis}',
                style: TextStyle(
                  fontFamily: AppTypography.fontFamilyCairo,
                  fontSize: 13,
                  color: AppColors.getTextSecondary(context),
                ),
              ),
            ],

            const Divider(height: 20),

            // Medication Lines
            ...rx.lines.map(
              (line) => _buildMedicationTile(
                context,
                rx,
                line,
                isRequesting: requestingLineId == line.id,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMedicationTile(
    BuildContext context,
    PrescriptionEntity rx,
    MedicationItemEntity line, {
    required bool isRequesting,
  }) {
    final canRefill = line.refillAllowed && line.refillsRemaining > 0;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.sm + 2),
      decoration: BoxDecoration(
        color: AppColors.getBackground(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.getBorder(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(
                line.medicationName,
                style: TextStyle(
                  fontFamily: AppTypography.fontFamilyTajawal,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: AppColors.getHeading(context),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: line.isDispensed
                      ? AppColors.vitalNormal.withValues(alpha: 0.14)
                      : AppColors.primaryTeal.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  line.isDispensed ? 'مصروف من الصيدلية' : line.routeLabel,
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyTajawal,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: line.isDispensed ? AppColors.vitalNormal : AppColors.primaryTeal,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              _buildInfoBadge(
                context,
                Icons.scale_outlined,
                'الجرعة: ${line.dosage}',
              ),
              _buildInfoBadge(
                context,
                Icons.schedule_rounded,
                line.frequency,
              ),
              _buildInfoBadge(
                context,
                Icons.timelapse_rounded,
                'المدة: ${line.durationDays} يوم',
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primaryTeal,
                  side: BorderSide(color: AppColors.primaryTeal.withValues(alpha: 0.4)),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                ),
                onPressed: () => _showMedicationDetailsSheet(context, rx, line),
                icon: const Icon(Icons.info_outline_rounded, size: 16),
                label: const Text(
                  'تفاصيل الجرعة',
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyCairo,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (canRefill)
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryTeal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  ),
                  onPressed: isRequesting
                      ? null
                      : () => context.read<PrescriptionsCubit>().requestRefill(
                            prescriptionId: rx.id,
                            lineId: line.id,
                            currentRemaining: line.refillsRemaining,
                          ),
                  icon: isRequesting
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.autorenew_rounded, size: 16),
                  label: Text(
                    'طلب إعادة الصرف (متبقي ${line.refillsRemaining})',
                    style: const TextStyle(
                      fontFamily: AppTypography.fontFamilyTajawal,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.getSurface(context),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.getBorder(context)),
                  ),
                  child: Text(
                    'لا تتوفر إعادة صرف متبقية',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamilyCairo,
                      fontSize: 12,
                      color: AppColors.getTextSecondary(context),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoBadge(BuildContext context, IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.primaryTeal),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              fontSize: 12,
              color: AppColors.getTextPrimary(context),
            ),
          ),
        ),
      ],
    );
  }

  void _showMedicationDetailsSheet(
    BuildContext context,
    PrescriptionEntity rx,
    MedicationItemEntity line,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return Container(
          padding: EdgeInsetsDirectional.only(
            start: AppSpacing.lg,
            end: AppSpacing.lg,
            top: AppSpacing.lg,
            bottom: MediaQuery.of(sheetCtx).viewInsets.bottom + AppSpacing.xl,
          ),
          decoration: BoxDecoration(
            color: AppColors.getSurface(context),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.primaryTeal.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.medication_rounded,
                              color: AppColors.primaryTeal,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              line.medicationName,
                              style: TextStyle(
                                fontFamily: AppTypography.fontFamilyTajawal,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.getHeading(context),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(sheetCtx),
                    ),
                  ],
                ),
                const Divider(height: 20),
                _buildDetailRow(context, 'الجرعة المحددة', line.dosage),
                _buildDetailRow(context, 'مواعيد التناول', line.frequency),
                _buildDetailRow(context, 'طريقة الاستخدام', line.routeLabel),
                _buildDetailRow(context, 'مدة العلاج', '${line.durationDays} يوم'),
                _buildDetailRow(context, 'الطبيب المعالج', rx.doctorName),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.getPrimaryLight(context).withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.primaryTeal.withValues(alpha: 0.25)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'إرشادات الاستخدام:',
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamilyTajawal,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: AppColors.primaryTeal,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        line.instructions.isNotEmpty
                            ? line.instructions
                            : 'يرجى اتباع تعليمات الطبيب والصيدلي بدقة.',
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamilyCairo,
                          fontSize: 13,
                          height: 1.5,
                          color: AppColors.getTextPrimary(context),
                        ),
                      ),
                    ],
                  ),
                ),
                if (rx.notes.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    'ملاحظات الوصفة: ${rx.notes}',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamilyCairo,
                      fontSize: 12,
                      color: AppColors.getTextSecondary(context),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryTeal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: () => Navigator.pop(sheetCtx),
                  child: const Text(
                    'إغلاق',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamilyTajawal,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 2,
        children: [
          Text(
            '$label:',
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppColors.getTextSecondary(context),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyTajawal,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.getTextPrimary(context),
            ),
          ),
        ],
      ),
    );
  }

  Color _statusColor(PrescriptionStatus state) {
    return switch (state) {
      PrescriptionStatus.active => AppColors.primaryTeal,
      PrescriptionStatus.dispensed => AppColors.vitalNormal,
      PrescriptionStatus.completed => AppColors.accentEmerald,
      PrescriptionStatus.cancelled => AppColors.vitalCritical,
      PrescriptionStatus.draft => AppColors.vitalWarning,
    };
  }
}

