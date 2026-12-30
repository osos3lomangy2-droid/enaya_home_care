import 'package:enaya_home_care/core/design_system/widgets/enaya_loaders.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../../core/design_system/widgets/enaya_card.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/entities/care_package_entity.dart';
import '../../domain/entities/patient_package_entity.dart';
import '../cubit/care_packages_cubit.dart';
import '../cubit/care_packages_state.dart';

class CarePackagesScreen extends StatefulWidget {
  final int? patientId;
  final String? patientName;
  final String? patientMrn;
  final String? patientPhone;
  final CarePackagesCubit? cubit;

  const CarePackagesScreen({
    super.key,
    this.patientId,
    this.patientName,
    this.patientMrn,
    this.patientPhone,
    this.cubit,
  });

  @override
  State<CarePackagesScreen> createState() => _CarePackagesScreenState();
}

class _CarePackagesScreenState extends State<CarePackagesScreen> {
  late final CarePackagesCubit _cubit;
  late final bool _ownsCubit;

  String get _resolvedName {
    final raw = widget.patientName?.trim() ?? '';
    return raw.isEmpty ? '' : raw;
  }

  String get _resolvedMrn {
    final raw = widget.patientMrn?.trim() ?? '';
    return raw.isEmpty ? 'MRN-2026-9021' : raw;
  }

  @override
  void initState() {
    super.initState();
    if (widget.cubit != null) {
      _cubit = widget.cubit!;
      _ownsCubit = false;
      if (_cubit.state is CarePackagesInitial) {
        _cubit.fetchCarePackages(
          patientId: widget.patientId,
          phone: widget.patientPhone,
          mrn: _resolvedMrn,
        );
      }
    } else {
      _cubit = sl<CarePackagesCubit>()
        ..fetchCarePackages(
          patientId: widget.patientId,
          phone: widget.patientPhone,
          mrn: _resolvedMrn,
        );
      _ownsCubit = true;
    }
  }

  @override
  void dispose() {
    if (_ownsCubit) {
      _cubit.close();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CarePackagesCubit>.value(
      value: _cubit,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: AppColors.getBackground(context),
          appBar: AppBar(
            backgroundColor: AppColors.getSurface(context),
            elevation: 0,
            surfaceTintColor: Colors.transparent,
            title: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'باقات الرعاية الصحية',
                style: AppTypography.heading3.copyWith(
                  fontFamily: AppTypography.fontFamilyTajawal,
                  color: AppColors.getTextPrimary(context),
                ),
              ),
            ),
          ),
          body: BlocConsumer<CarePackagesCubit, CarePackagesState>(
            listener: (context, state) {
              if (state is CarePackagesLoaded && state.feedbackMessage != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      state.feedbackMessage!,
                      style: AppTypography.bodyMedium.copyWith(
                        fontFamily: AppTypography.fontFamilyCairo,
                        color: Colors.white,
                      ),
                    ),
                    backgroundColor: AppColors.primaryTeal,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
                _cubit.clearFeedback();
              }
            },
            builder: (context, state) {
              if (state is CarePackagesLoading || state is CarePackagesInitial) {
                return const EnayaSkeletonList(itemCount: 4, showKpiHeader: true);
              }

              if (state is CarePackagesError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          size: 48,
                          color: AppColors.primaryTeal,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          state.message,
                          textAlign: TextAlign.center,
                          style: AppTypography.bodyMedium.copyWith(
                            fontFamily: AppTypography.fontFamilyCairo,
                            color: AppColors.getTextPrimary(context),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        ElevatedButton.icon(
                          onPressed: () => _cubit.fetchCarePackages(
                            patientId: widget.patientId,
                            phone: widget.patientPhone,
                            mrn: _resolvedMrn,
                          ),
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('إعادة المحاولة'),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final loaded = state as CarePackagesLoaded;
              return RefreshIndicator(
                onRefresh: () => _cubit.fetchCarePackages(
                  patientId: widget.patientId,
                  phone: widget.patientPhone,
                  mrn: _resolvedMrn,
                ),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildPatientHeader(context, loaded),
                      const SizedBox(height: AppSpacing.md),
                      _buildFilterTabs(context, loaded.activeTab),
                      const SizedBox(height: AppSpacing.md),
                      _buildTabContent(context, loaded),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildPatientHeader(BuildContext context, CarePackagesLoaded state) {
    final activeCount = state.activePackages.length;
    final totalRemaining = state.activePackages.fold<int>(
      0,
      (sum, item) => sum + item.remainingSessions,
    );

    return EnayaCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primaryTeal.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.card_membership_rounded,
                  color: AppColors.primaryTeal,
                  size: 24,
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _resolvedName,
                    style: AppTypography.heading3.copyWith(
                      fontFamily: AppTypography.fontFamilyTajawal,
                      color: AppColors.getTextPrimary(context),
                    ),
                  ),
                  Text(
                    'رقم الملف الطبي: $_resolvedMrn',
                    style: AppTypography.caption.copyWith(
                      fontFamily: AppTypography.fontFamilyTajawal,
                      color: AppColors.getTextSecondary(context),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              _buildMetricPill(
                context,
                icon: Icons.verified_rounded,
                label: '$activeCount باقات نشطة',
                color: AppColors.primaryTeal,
              ),
              _buildMetricPill(
                context,
                icon: Icons.event_available_rounded,
                label: '$totalRemaining جلسات متبقية',
                color: AppColors.successGreen,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricPill(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: 6),
                child: Icon(icon, size: 15, color: color),
              ),
            ),
            TextSpan(
              text: label,
              style: AppTypography.caption.copyWith(
                fontFamily: AppTypography.fontFamilyTajawal,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterTabs(BuildContext context, CarePackageTab activeTab) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        _buildTabChip(
          context,
          label: 'باقاتي النشطة',
          tab: CarePackageTab.active,
          selected: activeTab == CarePackageTab.active,
        ),
        _buildTabChip(
          context,
          label: 'باقاتي السابقة',
          tab: CarePackageTab.previous,
          selected: activeTab == CarePackageTab.previous,
        ),
        _buildTabChip(
          context,
          label: 'استعراض وشراء الباقات',
          tab: CarePackageTab.catalog,
          selected: activeTab == CarePackageTab.catalog,
        ),
      ],
    );
  }

  Widget _buildTabChip(
    BuildContext context, {
    required String label,
    required CarePackageTab tab,
    required bool selected,
  }) {
    return ChoiceChip(
      label: Text(
        label,
        style: AppTypography.bodyMedium.copyWith(
          fontSize: 13,
          fontFamily: AppTypography.fontFamilyCairo,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? Colors.white : AppColors.getTextPrimary(context),
        ),
      ),
      selected: selected,
      selectedColor: AppColors.primaryTeal,
      backgroundColor: AppColors.getSurface(context),
      side: BorderSide(
        color: selected
            ? AppColors.primaryTeal
            : AppColors.getBorder(context),
      ),
      onSelected: (_) => _cubit.setTab(tab),
    );
  }

  Widget _buildTabContent(BuildContext context, CarePackagesLoaded state) {
    switch (state.activeTab) {
      case CarePackageTab.active:
        final items = state.activePackages;
        if (items.isEmpty) {
          return _buildEmptyState(
            context,
            icon: Icons.card_membership_outlined,
            title: 'لا توجد باقات نشطة حالياً',
            subtitle: 'يمكنك استعراض الباقات المتاحة للاشتراك في باقة جديدة.',
          );
        }
        return Column(
          children: items
              .map((pkg) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: _buildSubscriptionCard(context, pkg, state.isBooking),
                  ))
              .toList(),
        );
      case CarePackageTab.previous:
        final items = state.previousPackages;
        if (items.isEmpty) {
          return _buildEmptyState(
            context,
            icon: Icons.history_rounded,
            title: 'لا توجد باقات سابقة',
            subtitle: 'ستظهر هنا الباقات المكتملة أو المنتهية الصلاحية.',
          );
        }
        return Column(
          children: items
              .map((pkg) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: _buildSubscriptionCard(context, pkg, state.isBooking),
                  ))
              .toList(),
        );
      case CarePackageTab.catalog:
        final items = state.catalog;
        if (items.isEmpty) {
          return _buildEmptyState(
            context,
            icon: Icons.inventory_2_outlined,
            title: 'لا توجد باقات متاحة حالياً',
            subtitle: 'يرجى المحاولة لاحقاً للاطلاع على باقات الرعاية الجديدة.',
          );
        }
        return Column(
          children: items
              .map((pkg) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: _buildCatalogCard(context, pkg),
                  ))
              .toList(),
        );
    }
  }

  Widget _buildSubscriptionCard(
    BuildContext context,
    PatientPackageEntity pkg,
    bool isBooking,
  ) {
    final isActive = pkg.state == PatientPackageState.active;
    final statusColor = isActive ? AppColors.successGreen : AppColors.textSecondary;

    return EnayaCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                pkg.packageName,
                style: AppTypography.heading3.copyWith(
                  fontSize: 18,
                  fontFamily: AppTypography.fontFamilyTajawal,
                  color: AppColors.getTextPrimary(context),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  pkg.stateLabel,
                  style: AppTypography.caption.copyWith(
                    fontFamily: AppTypography.fontFamilyCairo,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.xs,
            children: [
              Text(
                'المرجع: ${pkg.name}',
                style: AppTypography.caption.copyWith(
                  fontFamily: AppTypography.fontFamilyTajawal,
                  color: AppColors.getTextSecondary(context),
                ),
              ),
              if (pkg.categoryLabel.isNotEmpty)
                Text(
                  'التصنيف: ${pkg.categoryLabel}',
                  style: AppTypography.caption.copyWith(
                    fontFamily: AppTypography.fontFamilyCairo,
                    color: AppColors.getTextSecondary(context),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: pkg.progressRatio,
              minHeight: 10,
              backgroundColor: AppColors.primaryTeal.withValues(alpha: 0.14),
              valueColor: AlwaysStoppedAnimation<Color>(
                isActive ? AppColors.primaryTeal : AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '${pkg.consumedSessions} من ${pkg.totalSessions} مستهلكة، ${pkg.remainingSessions} متبقية',
            style: AppTypography.bodyMedium.copyWith(
              fontFamily: AppTypography.fontFamilyTajawal,
              fontWeight: FontWeight.w700,
              color: AppColors.getTextPrimary(context),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.xs,
            children: [
              if (pkg.startDate.isNotEmpty)
                _buildMetaText(
                  context,
                  Icons.play_circle_outline_rounded,
                  'البداية: ${pkg.startDate}',
                ),
              if (pkg.expiryDate.isNotEmpty)
                _buildMetaText(
                  context,
                  Icons.event_busy_rounded,
                  'الانتهاء: ${pkg.expiryDate}',
                ),
            ],
          ),
          if (isActive && pkg.remainingSessions > 0) ...[
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: isBooking
                    ? null
                    : () => _openBookSessionSheet(context, pkg),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryTeal,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.calendar_month_rounded, size: 18),
                label: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('حجز جلسة من الرصيد المتبقي'),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCatalogCard(BuildContext context, CarePackageEntity pkg) {
    return EnayaCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                pkg.name,
                style: AppTypography.heading3.copyWith(
                  fontSize: 18,
                  fontFamily: AppTypography.fontFamilyTajawal,
                  color: AppColors.getTextPrimary(context),
                ),
              ),
              if (pkg.discountPercentage > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.successGreen.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'خصم ${pkg.discountPercentage.toStringAsFixed(0)}%',
                    style: AppTypography.caption.copyWith(
                      fontFamily: AppTypography.fontFamilyTajawal,
                      fontWeight: FontWeight.w700,
                      color: AppColors.successGreen,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            pkg.categoryLabel,
            style: AppTypography.caption.copyWith(
              fontFamily: AppTypography.fontFamilyCairo,
              color: AppColors.primaryTeal,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (pkg.description.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              pkg.description,
              style: AppTypography.bodyMedium.copyWith(
                fontSize: 13,
                fontFamily: AppTypography.fontFamilyCairo,
                color: AppColors.getTextSecondary(context),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.xs,
            children: [
              _buildMetaText(
                context,
                Icons.payments_outlined,
                '${pkg.price.toStringAsFixed(0)} ر.س',
              ),
              _buildMetaText(
                context,
                Icons.repeat_rounded,
                '${pkg.totalSessions} جلسات',
              ),
              _buildMetaText(
                context,
                Icons.timelapse_rounded,
                'صلاحية ${pkg.validityDays} يوم',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetaText(BuildContext context, IconData icon, String text) {
    return Text.rich(
      TextSpan(
        children: [
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 4),
              child: Icon(
                icon,
                size: 15,
                color: AppColors.getTextSecondary(context),
              ),
            ),
          ),
          TextSpan(
            text: text,
            style: AppTypography.caption.copyWith(
              fontFamily: AppTypography.fontFamilyTajawal,
              color: AppColors.getTextSecondary(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return EnayaCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          Icon(
            icon,
            size: 40,
            color: AppColors.getTextSecondary(context).withValues(alpha: 0.6),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTypography.heading3.copyWith(
              fontSize: 18,
              fontFamily: AppTypography.fontFamilyTajawal,
              color: AppColors.getTextPrimary(context),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 13,
              fontFamily: AppTypography.fontFamilyCairo,
              color: AppColors.getTextSecondary(context),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openBookSessionSheet(
    BuildContext context,
    PatientPackageEntity pkg,
  ) async {
    final dateController = TextEditingController(text: '2026-12-01 10:00');
    final notesController = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.getSurface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: AppSpacing.md,
              end: AppSpacing.md,
              top: AppSpacing.md,
              bottom: MediaQuery.of(sheetContext).viewInsets.bottom + AppSpacing.md,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'حجز جلسة من الرصيد المتبقي',
                    style: AppTypography.heading3.copyWith(
                      fontFamily: AppTypography.fontFamilyTajawal,
                      color: AppColors.getTextPrimary(sheetContext),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '${pkg.packageName} - المتبقي: ${pkg.remainingSessions} جلسات',
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 13,
                      fontFamily: AppTypography.fontFamilyCairo,
                      color: AppColors.getTextSecondary(sheetContext),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: dateController,
                    style: AppTypography.bodyMedium.copyWith(
                      fontFamily: AppTypography.fontFamilyTajawal,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'موعد الجلسة المقترح',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: notesController,
                    maxLines: 2,
                    style: AppTypography.bodyMedium.copyWith(
                      fontFamily: AppTypography.fontFamilyCairo,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'ملاحظات إضافية (اختياري)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      _cubit.bookSession(
                        subscription: pkg,
                        sessionDate: dateController.text.trim().isEmpty
                            ? '2026-12-01 10:00'
                            : dateController.text.trim(),
                        notes: notesController.text.trim(),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryTeal,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
                    label: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('تأكيد حجز الجلسة'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
