import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../../core/design_system/widgets/enaya_card.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/entities/vaccination_entity.dart';
import '../cubit/vaccinations_cubit.dart';
import '../cubit/vaccinations_state.dart';

class VaccinationsScreen extends StatelessWidget {
  final int patientId;
  final String patientName;
  final String patientMrn;
  final bool isEmbedded;

  const VaccinationsScreen({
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
      create: (_) => sl<VaccinationsCubit>()
        ..fetchVaccinations(
          patientId: patientId,
          mrn: resolvedMrn,
        ),
      child: _VaccinationsView(
        patientId: patientId,
        patientName: resolvedName,
        patientMrn: resolvedMrn,
        isEmbedded: isEmbedded,
      ),
    );
  }
}

class _VaccinationsView extends StatelessWidget {
  final int patientId;
  final String patientName;
  final String patientMrn;
  final bool isEmbedded;

  const _VaccinationsView({
    required this.patientId,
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
        title: const FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            'سجل التطعيمات واللقاحات',
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyTajawal,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColors.getSurface(context),
        foregroundColor: AppColors.getHeading(context),
      ),
      body: BlocConsumer<VaccinationsCubit, VaccinationsState>(
        listener: (context, state) {
          if (state is VaccinationsLoaded && state.feedbackMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  state.feedbackMessage!,
                  style: const TextStyle(fontFamily: AppTypography.fontFamilyCairo),
                ),
                backgroundColor: AppColors.primaryTeal,
              ),
            );
            context.read<VaccinationsCubit>().clearFeedback();
          }
        },
        builder: (context, state) {
          if (state is VaccinationsLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is VaccinationsError) {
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
                          .read<VaccinationsCubit>()
                          .fetchVaccinations(mrn: patientMrn),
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

          if (state is VaccinationsLoaded) {
            final upcoming = state.nextUpcomingVaccination;

            return RefreshIndicator(
              onRefresh: () async {
                await context
                    .read<VaccinationsCubit>()
                    .fetchVaccinations(mrn: patientMrn);
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildPatientHeader(context),
                    if (upcoming != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      _buildUpcomingAlertCard(context, upcoming, isScheduling: state.isScheduling),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    _buildFilterChips(context, state.activeFilter),
                    const SizedBox(height: AppSpacing.md),
                    if (state.filteredVaccinations.isEmpty)
                      _buildEmptyState(context)
                    else
                      ...state.filteredVaccinations.map(
                        (vac) => _buildVaccinationCard(context, vac),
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
              Icons.vaccines_rounded,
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

  Widget _buildUpcomingAlertCard(
    BuildContext context,
    VaccinationEntity upcoming, {
    required bool isScheduling,
  }) {
    final primary = AppColors.getPrimary(context);
    final heading = AppColors.getHeading(context);
    final secondary = AppColors.getTextSecondary(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: primary.withValues(alpha: 0.28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.notifications_active_rounded, color: primary, size: 18),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'جرعة وقائية قادمة ومستحقة',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamilyTajawal,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: primary,
                      ),
                    ),
                  ),
                ],
              ),
              if (upcoming.nextDoseDate.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    upcoming.nextDoseDate,
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamilyTajawal,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: primary,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            upcoming.vaccineName,
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyTajawal,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: heading,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            upcoming.notes,
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              fontSize: 12,
              color: secondary,
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryTeal,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            ),
            onPressed: isScheduling ? null : () => _openScheduleSheet(context, upcoming),
            icon: const Icon(Icons.event_available_rounded, size: 18),
            label: const FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'حجز موعد التطعيم',
                style: TextStyle(
                  fontFamily: AppTypography.fontFamilyTajawal,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips(BuildContext context, VaccinationFilter activeFilter) {
    final filters = <(VaccinationFilter, String)>[
      (VaccinationFilter.all, 'الكل'),
      (VaccinationFilter.completed, 'مكتملة ومأخوذة'),
      (VaccinationFilter.upcoming, 'قادمة ومستحقة'),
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
          onSelected: (_) => context.read<VaccinationsCubit>().setFilter(filter),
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
            Icons.vaccines_outlined,
            size: 44,
            color: AppColors.getTextSecondary(context),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'لا توجد سجلات تطعيمات ضمن هذا التصنيف حالياً',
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

  Widget _buildVaccinationCard(BuildContext context, VaccinationEntity vac) {
    final badgeColor = switch (vac.state) {
      VaccinationState.completed => AppColors.vitalNormal,
      VaccinationState.scheduled => AppColors.primaryTeal,
      VaccinationState.overdue => AppColors.vitalCritical,
      VaccinationState.cancelled => Colors.grey,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: EnayaCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                Text(
                  vac.name,
                  style: const TextStyle(
                    fontFamily: AppTypography.fontFamilyTajawal,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryTeal,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    vac.stateLabel,
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamilyTajawal,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: badgeColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              vac.vaccineName,
              style: TextStyle(
                fontFamily: AppTypography.fontFamilyTajawal,
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppColors.getHeading(context),
              ),
            ),
            if (vac.targetDisease.isNotEmpty) ...[
              const SizedBox(height: 3),
              Text(
                'الوقاية من: ${vac.targetDisease}',
                style: TextStyle(
                  fontFamily: AppTypography.fontFamilyCairo,
                  fontSize: 13,
                  color: AppColors.getTextSecondary(context),
                ),
              ),
            ],
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 6,
              children: [
                _buildDetailPill(
                  context,
                  Icons.medication_liquid_outlined,
                  vac.doseLabel,
                ),
                if (vac.dateAdministered.isNotEmpty)
                  _buildDetailPill(
                    context,
                    Icons.event_available_rounded,
                    'تاريخ الإعطاء: ${vac.dateAdministered}',
                  ),
                if (vac.nextDoseDate.isNotEmpty)
                  _buildDetailPill(
                    context,
                    Icons.schedule_rounded,
                    'الجرعة القادمة: ${vac.nextDoseDate}',
                  ),
                if (vac.batchNumber.isNotEmpty)
                  _buildDetailPill(
                    context,
                    Icons.qr_code_rounded,
                    'التشغيلة: ${vac.batchNumber}',
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.local_hospital_outlined,
                  size: 14,
                  color: AppColors.getTextSecondary(context),
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    vac.administeredBy,
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamilyCairo,
                      fontSize: 12,
                      color: AppColors.getTextSecondary(context),
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              children: [
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryTeal,
                    side: BorderSide(color: AppColors.primaryTeal.withValues(alpha: 0.4)),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  ),
                  onPressed: () => _showCertificateSheet(context, vac),
                  icon: const Icon(Icons.verified_user_outlined, size: 16),
                  label: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'الشهادة الرقمية والإرشادات',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamilyTajawal,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                if (vac.isUpcoming)
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryTeal,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    ),
                    onPressed: () => _openScheduleSheet(context, vac),
                    icon: const Icon(Icons.calendar_month_rounded, size: 16),
                    label: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'تأكيد الموعد',
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamilyTajawal,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailPill(BuildContext context, IconData icon, String text) {
    return Text.rich(
      TextSpan(
        children: [
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 4),
              child: Icon(icon, size: 14, color: AppColors.primaryTeal),
            ),
          ),
          TextSpan(
            text: text,
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyTajawal,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.getTextPrimary(context),
            ),
          ),
        ],
      ),
    );
  }

  void _showCertificateSheet(BuildContext context, VaccinationEntity vac) {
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
                    const Expanded(
                      child: Text(
                        'شهادة التطعيم الرقمية المعتمدة',
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamilyTajawal,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(sheetCtx),
                    ),
                  ],
                ),
                const Divider(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.getPrimaryLight(context),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.primaryTeal.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _certRow('اسم المستفيد', patientName),
                      _certRow('رقم الملف الطبي', patientMrn),
                      _certRow('اللقاح المعتمد', vac.vaccineName),
                      _certRow('الجرعة', vac.doseLabel),
                      if (vac.batchNumber.isNotEmpty)
                        _certRow('رقم التشغيلة', vac.batchNumber),
                      _certRow(
                        'رمز التحقق الرقمي',
                        'ENAYA-VAC-${vac.id}-VERIFIED',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'إرشادات ما بعد التطعيم:',
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyTajawal,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryTeal,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  vac.notes.isNotEmpty
                      ? vac.notes
                      : 'يرجى شرب كمية كافية من الماء والراحة في حال الشعور بإجهاد بسيط.',
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyCairo,
                    fontSize: 13,
                    height: 1.5,
                    color: AppColors.getTextPrimary(context),
                  ),
                ),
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

  Widget _certRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Wrap(
        spacing: 8,
        runSpacing: 2,
        children: [
          Text(
            '$label:',
            style: const TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontFamily: AppTypography.fontFamilyTajawal,
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryTeal,
            ),
          ),
        ],
      ),
    );
  }

  void _openScheduleSheet(BuildContext context, VaccinationEntity vac) {
    final cubit = context.read<VaccinationsCubit>();
    String selectedLocation = 'home_care';
    final dateText = vac.nextDoseDate.isNotEmpty ? vac.nextDoseDate : '2026-12-15';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (modalCtx, setModalState) {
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
                        const Expanded(
                          child: Text(
                            'حجز موعد تلقي اللقاح',
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamilyTajawal,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => Navigator.pop(sheetCtx),
                        ),
                      ],
                    ),
                    const Divider(height: 16),
                    Text(
                      vac.vaccineName,
                      style: const TextStyle(
                        fontFamily: AppTypography.fontFamilyTajawal,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryTeal,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'الموعد المقترح: $dateText',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamilyTajawal,
                        fontSize: 13,
                        color: AppColors.getTextSecondary(context),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'طريقة تلقي اللقاح:',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamilyTajawal,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildLocationOption(
                      context: context,
                      value: 'home_care',
                      selectedValue: 'home_care',
                      title: 'زيارة ممرض منزلي لإعطاء اللقاح',
                      subtitle: 'خدمة التطعيم المنزلي المبرد والمؤمن حتى باب منزلك',
                      icon: Icons.home_work_rounded,
                      onTap: () => setModalState(() => selectedLocation = 'home_care'),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryTeal,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () {
                        Navigator.pop(sheetCtx);
                        cubit.scheduleVaccination(
                          patientId: patientId,
                          vaccineName: vac.vaccineName,
                          preferredDate: dateText,
                          serviceLocation: selectedLocation,
                        );
                      },
                      icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
                      label: const Text(
                        'تأكيد حجز موعد اللقاح',
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamilyTajawal,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildLocationOption({
    required BuildContext context,
    required String value,
    required String selectedValue,
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final isSelected = value == selectedValue;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primaryTeal.withValues(alpha: 0.08)
                : AppColors.getBackground(context),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? AppColors.primaryTeal : AppColors.getBorder(context),
              width: isSelected ? 1.5 : 1.0,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 22,
                color: isSelected ? AppColors.primaryTeal : AppColors.getTextSecondary(context),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamilyCairo,
                        fontSize: 13,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w700,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamilyCairo,
                        fontSize: 12,
                        color: AppColors.getTextSecondary(context),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                size: 20,
                color: isSelected ? AppColors.primaryTeal : AppColors.getTextSecondary(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

