import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/entities/patient_notification_entity.dart';
import '../cubit/notifications_cubit.dart';
import '../cubit/notifications_state.dart';

class NotificationsScreen extends StatelessWidget {
  final int patientId;
  final String patientName;
  final String patientMrn;
  final String patientPhone;
  final NotificationsCubit? cubitOverride;

  const NotificationsScreen({
    super.key,
    required this.patientId,
    this.patientName = 'عبدالرحمن الشهري',
    this.patientMrn = 'MRN-2026-9021',
    this.patientPhone = '',
    this.cubitOverride,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveName =
        patientName.trim().isEmpty ? 'عبدالرحمن الشهري' : patientName.trim();
    final effectiveMrn =
        patientMrn.trim().isEmpty ? 'MRN-2026-9021' : patientMrn.trim();

    if (cubitOverride != null) {
      return BlocProvider.value(
        value: cubitOverride!
          ..loadNotifications(mrn: effectiveMrn, phone: patientPhone),
        child: _NotificationsBody(
          patientName: effectiveName,
          patientMrn: effectiveMrn,
        ),
      );
    }

    return BlocProvider(
      create: (_) => sl<NotificationsCubit>()
        ..loadNotifications(mrn: effectiveMrn, phone: patientPhone),
      child: _NotificationsBody(
        patientName: effectiveName,
        patientMrn: effectiveMrn,
      ),
    );
  }
}

class _NotificationsBody extends StatelessWidget {
  final String patientName;
  final String patientMrn;

  const _NotificationsBody({
    required this.patientName,
    required this.patientMrn,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'مركز الإشعارات والتنبيهات',
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyTajawal,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: AppColors.primaryTeal,
          foregroundColor: Colors.white,
        ),
        body: BlocConsumer<NotificationsCubit, NotificationsState>(
          listener: (context, state) {
            if (state is NotificationsLoaded && state.feedbackMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    state.feedbackMessage!,
                    style: const TextStyle(
                      fontFamily: AppTypography.fontFamilyCairo,
                    ),
                  ),
                  backgroundColor: AppColors.primaryTeal,
                ),
              );
              context.read<NotificationsCubit>().clearFeedback();
            }
          },
          builder: (context, state) {
            if (state is NotificationsLoading || state is NotificationsInitial) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is NotificationsError) {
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

            final loaded = state as NotificationsLoaded;
            final items = loaded.filteredNotifications;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildPatientHeader(context),
                  const SizedBox(height: AppSpacing.md),
                  _buildUnreadSummaryCard(context, loaded),
                  const SizedBox(height: AppSpacing.md),
                  _buildFilterBar(context, loaded),
                  const SizedBox(height: AppSpacing.md),
                  if (items.isEmpty)
                    _buildEmptyState(context)
                  else
                    ...items.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: _buildNotificationCard(context, item),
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
                Icons.notifications_active_rounded,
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
                    'سجل التنبيهات المباشرة',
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

  Widget _buildUnreadSummaryCard(
    BuildContext context,
    NotificationsLoaded loaded,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.getBorder(context)),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 10,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: (loaded.unreadCount > 0
                          ? AppColors.primaryTeal
                          : AppColors.successGreen)
                      .withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${loaded.unreadCount}',
                  key: const Key('unread_notifications_count'),
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyTajawal,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: loaded.unreadCount > 0
                        ? AppColors.primaryTeal
                        : AppColors.successGreen,
                  ),
                ),
              ),
              Text(
                'تنبيهات غير مقروءة',
                style: TextStyle(
                  fontFamily: AppTypography.fontFamilyCairo,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: AppColors.getHeading(context),
                ),
              ),
            ],
          ),
          ElevatedButton.icon(
            key: const Key('mark_all_read_button'),
            onPressed: loaded.isUpdating || loaded.unreadCount == 0
                ? null
                : () => context
                    .read<NotificationsCubit>()
                    .markAllAsRead(mrn: patientMrn),
            icon: const Icon(Icons.done_all_rounded, size: 18),
            label: const Text(
              'تحديد الكل كمقروء',
              style: TextStyle(
                fontFamily: AppTypography.fontFamilyTajawal,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryTeal,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar(
    BuildContext context,
    NotificationsLoaded loaded,
  ) {
    final filters = [
      (NotificationsFilter.all, 'الكل'),
      (NotificationsFilter.unread, 'غير مقروءة'),
      (NotificationsFilter.appointmentsAndHomeCare, 'مواعيد وزيارات'),
      (NotificationsFilter.reportsAndPrescriptions, 'تقارير وأدوية'),
      (NotificationsFilter.invoices, 'فواتير'),
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: filters.map((entry) {
        final filter = entry.$1;
        final label = entry.$2;
        final isSelected = loaded.activeFilter == filter;
        return ChoiceChip(
          key: Key('filter_${filter.name}'),
          label: Text(
            label,
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyTajawal,
              fontWeight: FontWeight.bold,
              fontSize: 12,
              color: isSelected ? Colors.white : AppColors.getHeading(context),
            ),
          ),
          selected: isSelected,
          selectedColor: AppColors.primaryTeal,
          backgroundColor: AppColors.getSurface(context),
          onSelected: (_) =>
              context.read<NotificationsCubit>().setFilter(filter),
        );
      }).toList(),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.getBorder(context)),
      ),
      child: const Text(
        'لا توجد إشعارات ضمن هذا التصنيف حالياً.',
        style: TextStyle(
          fontFamily: AppTypography.fontFamilyCairo,
          fontSize: 14,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildNotificationCard(
    BuildContext context,
    PatientNotificationEntity item,
  ) {
    final typeMeta = _typeMeta(item.type);

    return InkWell(
      key: Key('notification_card_${item.id}'),
      onTap: () => context
          .read<NotificationsCubit>()
          .markNotificationAsRead(item.id),
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: item.isRead
              ? AppColors.getSurface(context)
              : typeMeta.color.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(
            color: item.isRead
                ? AppColors.getBorder(context)
                : typeMeta.color.withValues(alpha: 0.4),
            width: item.isRead ? 1.0 : 1.3,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: typeMeta.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(typeMeta.icon, color: typeMeta.color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        item.title,
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamilyTajawal,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: AppColors.getHeading(context),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: typeMeta.color.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          typeMeta.label,
                          style: TextStyle(
                            fontFamily: AppTypography.fontFamilyTajawal,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: typeMeta.color,
                          ),
                        ),
                      ),
                      if (!item.isRead)
                        Container(
                          key: Key('unread_dot_${item.id}'),
                          width: 9,
                          height: 9,
                          decoration: const BoxDecoration(
                            color: AppColors.primaryTeal,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.body,
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamilyCairo,
                      fontSize: 13,
                      color: AppColors.getTextSecondary(context),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        item.timeAgo,
                        style: const TextStyle(
                          fontFamily: AppTypography.fontFamilyTajawal,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: AppColors.primaryTeal,
                        ),
                      ),
                      Text(
                        item.date,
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
            ),
          ],
        ),
      ),
    );
  }

  _NotificationTypeMeta _typeMeta(PatientNotificationType type) {
    switch (type) {
      case PatientNotificationType.report:
        return const _NotificationTypeMeta(
          label: 'تقرير فحص',
          icon: Icons.science_rounded,
          color: AppColors.primaryTeal,
        );
      case PatientNotificationType.homeCare:
        return const _NotificationTypeMeta(
          label: 'زيارة منزلية',
          icon: Icons.medical_services_rounded,
          color: AppColors.headingPetrol,
        );
      case PatientNotificationType.prescription:
        return const _NotificationTypeMeta(
          label: 'وصفة دواء',
          icon: Icons.medication_rounded,
          color: AppColors.headingPetrol,
        );
      case PatientNotificationType.invoice:
        return const _NotificationTypeMeta(
          label: 'فاتورة وسداد',
          icon: Icons.receipt_long_rounded,
          color: AppColors.successGreen,
        );
      case PatientNotificationType.appointment:
        return const _NotificationTypeMeta(
          label: 'موعد طبي',
          icon: Icons.calendar_today_rounded,
          color: AppColors.primaryTeal,
        );
      case PatientNotificationType.vaccination:
        return const _NotificationTypeMeta(
          label: 'تطعيم',
          icon: Icons.vaccines_rounded,
          color: AppColors.headingPetrol,
        );
      case PatientNotificationType.general:
        return const _NotificationTypeMeta(
          label: 'تنبيه عام',
          icon: Icons.notifications_rounded,
          color: AppColors.primaryTeal,
        );
    }
  }
}

class _NotificationTypeMeta {
  final String label;
  final IconData icon;
  final Color color;

  const _NotificationTypeMeta({
    required this.label,
    required this.icon,
    required this.color,
  });
}
