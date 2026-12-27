import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/entities/equipment_loan_entity.dart';
import '../cubit/equipment_loans_cubit.dart';
import '../cubit/equipment_loans_state.dart';

class EquipmentLoansScreen extends StatelessWidget {
  final int patientId;
  final String patientName;
  final String patientMrn;
  final String patientPhone;
  final EquipmentLoansCubit? cubitOverride;

  const EquipmentLoansScreen({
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
          ..loadActiveEquipmentLoans(
            mrn: effectiveMrn,
            phone: effectivePhone,
            patientId: patientId,
          ),
        child: _EquipmentLoansBody(
          patientName: effectiveName,
          patientMrn: effectiveMrn,
        ),
      );
    }

    return BlocProvider(
      create: (_) => sl<EquipmentLoansCubit>()
        ..loadActiveEquipmentLoans(
          mrn: effectiveMrn,
          phone: effectivePhone,
          patientId: patientId,
        ),
      child: _EquipmentLoansBody(
        patientName: effectiveName,
        patientMrn: effectiveMrn,
      ),
    );
  }
}

class _EquipmentLoansBody extends StatelessWidget {
  final String patientName;
  final String patientMrn;

  const _EquipmentLoansBody({
    required this.patientName,
    required this.patientMrn,
  });

  void _showInstructionsDialog(
    BuildContext context,
    EquipmentLoanEntity item,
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
                  Icons.menu_book_rounded,
                  color: AppColors.primaryTeal,
                  size: 24,
                ),
                Text(
                  'إرشادات التشغيل الآمن',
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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.equipmentName,
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamilyTajawal,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: AppColors.primaryTeal,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    item.operatingInstructions.isNotEmpty
                        ? item.operatingInstructions
                        : 'يرجى اتباع إرشادات السلامة القياسية وتوصيات الفريق الطبي.',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamilyCairo,
                      fontSize: 13,
                      color: AppColors.getTextSecondary(context),
                    ),
                  ),
                ],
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
                  'إغلاق',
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

  void _showMaintenanceConfirmationDialog(
    BuildContext context,
    EquipmentLoansLoaded state,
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
                  Icons.build_circle_rounded,
                  color: AppColors.successGreen,
                  size: 26,
                ),
                Text(
                  'تم تسجيل طلب الصيانة',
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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    state.confirmationMessage ??
                        'تم تسجيل طلب الصيانة الفنية بنجاح.',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamilyCairo,
                      fontSize: 13,
                      color: AppColors.getTextSecondary(context),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.successGreen.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.successGreen.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: 'رقم بلاغ الصيانة: ',
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamilyCairo,
                              fontSize: 12,
                              color: AppColors.getTextSecondary(context),
                            ),
                          ),
                          TextSpan(
                            text: state.ticketNumber ?? 'MNT-2026-1401',
                            style: const TextStyle(
                              fontFamily: AppTypography.fontFamilyTajawal,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: AppColors.successGreen,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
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

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'الأجهزة والمستلزمات الطبية',
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyTajawal,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: AppColors.primaryTeal,
          foregroundColor: Colors.white,
        ),
        body: BlocConsumer<EquipmentLoansCubit, EquipmentLoansState>(
          listener: (context, state) {
            if (state is EquipmentLoansLoaded) {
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
                context.read<EquipmentLoansCubit>().clearFeedback();
              } else if (state.confirmationMessage != null) {
                _showMaintenanceConfirmationDialog(context, state);
                context.read<EquipmentLoansCubit>().clearFeedback();
              }
            }
          },
          builder: (context, state) {
            if (state is EquipmentLoansLoading ||
                state is EquipmentLoansInitial) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is EquipmentLoansError) {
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

            final loaded = state as EquipmentLoansLoaded;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildPatientHeader(context),
                  const SizedBox(height: AppSpacing.md),
                  if (loaded.equipments.isEmpty)
                    _buildEmptyState(context)
                  else ...[
                    _buildStatsCard(context, loaded),
                    const SizedBox(height: AppSpacing.md),
                    ...loaded.equipments.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: _buildEquipmentCard(
                          context,
                          item,
                          loaded.isSubmitting,
                        ),
                      ),
                    ),
                  ],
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
                Icons.medical_information_rounded,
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
                    'عهدة الأجهزة الطبية المنزلية',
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

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      key: const Key('equipment_loans_empty_state'),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.getBorder(context)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.devices_other_rounded,
            size: 40,
            color: AppColors.getTextSecondary(context),
          ),
          const SizedBox(height: 10),
          Text(
            'لا توجد أجهزة طبية معارة حالياً',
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
            'ستظهر هنا جميع الأجهزة والمستلزمات الطبية المسلمة لمنزل المريض.',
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

  Widget _buildStatsCard(
    BuildContext context,
    EquipmentLoansLoaded loaded,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.getBorder(context)),
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 12,
        alignment: WrapAlignment.spaceAround,
        children: [
          _statItem(
            context,
            label: 'إجمالي الأجهزة',
            value: '${loaded.equipments.length}',
            color: AppColors.primaryTeal,
          ),
          _statItem(
            context,
            label: 'أجهزة فعالة',
            value: '${loaded.activeCount}',
            color: AppColors.successGreen,
          ),
          _statItem(
            context,
            label: 'كفاءة تشغيلية',
            value: '${loaded.operationalCount}',
            color: AppColors.headingPetrol,
          ),
        ],
      ),
    );
  }

  Widget _statItem(
    BuildContext context, {
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: TextStyle(
            fontFamily: AppTypography.fontFamilyTajawal,
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontFamily: AppTypography.fontFamilyCairo,
            fontSize: 12,
            color: AppColors.getTextSecondary(context),
          ),
        ),
      ],
    );
  }

  Widget _buildEquipmentCard(
    BuildContext context,
    EquipmentLoanEntity item,
    bool isSubmitting,
  ) {
    final isOperational = item.maintenanceStatus == 'operational';
    final statusColor =
        isOperational ? AppColors.successGreen : AppColors.headingPetrol;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.getBorder(context)),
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
              Text(
                item.equipmentName,
                style: TextStyle(
                  fontFamily: AppTypography.fontFamilyTajawal,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: AppColors.getHeading(context),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  item.maintenanceStatusName,
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyTajawal,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _infoLine(context, 'التصنيف: ', item.equipmentTypeName),
          const SizedBox(height: 4),
          _infoLine(
            context,
            'الرقم التسلسلي: ',
            item.serialNumber,
            isNumber: true,
          ),
          const SizedBox(height: 4),
          _infoLine(
            context,
            'تاريخ التسليم: ',
            item.deliveryDate,
            isNumber: true,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                key: Key('instructions_btn_${item.id}'),
                onPressed: () => _showInstructionsDialog(context, item),
                icon: const Icon(Icons.menu_book_rounded, size: 17),
                label: const Text(
                  'إرشادات التشغيل',
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyTajawal,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primaryTeal,
                  side: const BorderSide(color: AppColors.primaryTeal),
                ),
              ),
              ElevatedButton.icon(
                key: Key('maintenance_btn_${item.id}'),
                onPressed: isSubmitting
                    ? null
                    : () => context
                        .read<EquipmentLoansCubit>()
                        .requestMaintenance(
                          equipmentId: item.id,
                          notes: 'طلب فحص فني من تطبيق المريض',
                        ),
                icon: const Icon(Icons.build_rounded, size: 17),
                label: const Text(
                  'طلب صيانة طارئة',
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyTajawal,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryTeal,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoLine(
    BuildContext context,
    String label,
    String value, {
    bool isNumber = false,
  }) {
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
              fontFamily: isNumber
                  ? AppTypography.fontFamilyTajawal
                  : AppTypography.fontFamilyCairo,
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

