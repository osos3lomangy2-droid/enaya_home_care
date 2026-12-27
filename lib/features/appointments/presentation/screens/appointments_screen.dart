import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../../core/design_system/widgets/vital_badge.dart';
import '../../../../core/design_system/widgets/enaya_card.dart';
import '../../../../core/design_system/widgets/enaya_empty_state.dart';
import '../../../../core/di/injection_container.dart';
import '../../../auth/domain/entities/patient_entity.dart';
import '../../domain/entities/appointment_entity.dart';
import '../cubit/appointments_cubit.dart';
import '../cubit/appointments_state.dart';
import '../../../home_care/domain/models/home_care_service_model.dart';
import '../../../home_care/presentation/views/home_care_booking_screen.dart';
import '../../../home_care/presentation/views/home_care_catalog_screen.dart';

class AppointmentsScreen extends StatelessWidget {
  final PatientEntity patient;
  final bool isEmbedded;

  const AppointmentsScreen({
    super.key,
    required this.patient,
    this.isEmbedded = false,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AppointmentsCubit>()..fetchAppointments(patient.id),
      child: _AppointmentsView(patient: patient, isEmbedded: isEmbedded),
    );
  }
}

class _AppointmentsView extends StatefulWidget {
  final PatientEntity patient;
  final bool isEmbedded;

  const _AppointmentsView({
    required this.patient,
    this.isEmbedded = false,
  });

  @override
  State<_AppointmentsView> createState() => _AppointmentsViewState();
}

class _AppointmentsViewState extends State<_AppointmentsView> {
  String _filter = 'all'; // 'all', 'upcoming', 'past'

  String _formatArabicDateTime(String raw) {
    final cleaned = raw.trim().replaceAll('T', ' ');
    final parsed = DateTime.tryParse(cleaned);
    if (parsed == null) return cleaned;

    const weekdays = [
      'الإثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
      'السبت',
      'الأحد',
    ];
    const months = [
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ];
    final dayName = weekdays[parsed.weekday - 1];
    final monthName = months[parsed.month - 1];
    final hour12 = parsed.hour == 0
        ? 12
        : (parsed.hour > 12 ? parsed.hour - 12 : parsed.hour);
    final period = parsed.hour < 12 ? 'صباحاً' : 'مساءً';
    final min = parsed.minute.toString().padLeft(2, '0');
    return '$dayName، ${parsed.day} $monthName ${parsed.year} • $hour12:$min\u00A0$period';
  }

  void _navigateToBooking(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HomeCareCatalogScreen(
          patientId: widget.patient.id,
          patientName: widget.patient.name,
          patientPhone: widget.patient.phone,
          patientMrn: widget.patient.mrn,
        ),
      ),
    );
    if (context.mounted) {
      context.read<AppointmentsCubit>().fetchAppointments(widget.patient.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      appBar: widget.isEmbedded
          ? null
          : AppBar(title: const Text('مواعيدي والروشتات الطبية')),
      body: BlocBuilder<AppointmentsCubit, AppointmentsState>(
        builder: (context, state) {
          if (state is AppointmentsLoading) {
            return Center(
              child: SizedBox(
                width: 96,
                height: 96,
                child: Lottie.asset(
                  'assets/lottie/loading_ecg.json',
                  repeat: !Platform.environment.containsKey('FLUTTER_TEST'),
                ),
              ),
            );
          }

          List<AppointmentEntity> list = [];
          if (state is AppointmentsLoaded) {
            list = state.appointments;
          } else if (state is AppointmentsError) {
            return EnayaEmptyState.networkError(
              title: 'تعذر تحميل مواعيدك حالياً',
              message: state.message.isNotEmpty
                  ? state.message
                  : 'يرجى التحقق من اتصالك بالإنترنت ثم إعادة المحاولة.',
              onRetry: () => context.read<AppointmentsCubit>().fetchAppointments(widget.patient.id),
            );
          }
          if (list.isEmpty) {
            return EnayaEmptyState(
              icon: Icons.calendar_month_outlined,
              title: 'لا توجد مواعيد مسجلة بعد',
              message: 'يمكنك حجز زيارة منزلية أو متابعة طبية جديدة الآن.',
              actionLabel: 'حجز موعد جديد',
              actionIcon: Icons.add_rounded,
              onAction: () => _navigateToBooking(context),
            );
          }

          final filteredList = list.where((apt) {
            if (_filter == 'upcoming') {
              return apt.state == 'confirmed' || apt.state == 'pending' || apt.state == 'scheduled';
            }
            if (_filter == 'past') {
              return apt.state == 'done' || apt.state == 'completed' || apt.state == 'cancelled';
            }
            return true;
          }).toList();

          return RefreshIndicator(
            onRefresh: () async => context
                .read<AppointmentsCubit>()
                .fetchAppointments(widget.patient.id),
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.xxl + 48,
              ),
              itemCount: filteredList.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: Row(
                      children: [
                        _buildFilterChip('الكل', 'all'),
                        const SizedBox(width: 8),
                        _buildFilterChip('القادمة', 'upcoming'),
                        const SizedBox(width: 8),
                        _buildFilterChip('السابقة', 'past'),
                      ],
                    ),
                  );
                }

                final apt = filteredList[index - 1];

                  return EnayaCard(
                    margin: const EdgeInsets.only(bottom: AppSpacing.md),
                    padding: EdgeInsets.zero,
                    child: ExpansionTile(
                      tilePadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      title: Text(
                        apt.doctorName,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.getHeading(context),
                        ),
                        maxLines: 2,
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            '${apt.specialization} • ${apt.fee.toInt()}\u00A0ر.س',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.getTextSecondary(context),
                              height: 1.35,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                            maxLines: 2,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                Icons.calendar_today_rounded,
                                size: 13,
                                color: AppColors.getPrimary(context),
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  _formatArabicDateTime(apt.appointmentDate),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.getPrimary(context),
                                    fontWeight: FontWeight.bold,
                                    fontFeatures: const [FontFeature.tabularFigures()],
                                  ),
                                  maxLines: 2,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      trailing: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: VitalBadge(
                          status: apt.state,
                          customLabel:
                              apt.stateLabel.isNotEmpty ? apt.stateLabel : null,
                        ),
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (apt.diagnosis.isNotEmpty) ...[
                                Text('التشخيص الطبي:',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.getHeading(context),
                                    )),
                                const SizedBox(height: AppSpacing.xs),
                                Text(apt.diagnosis,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: AppColors.getTextPrimary(context),
                                      height: 1.4,
                                    )),
                                const SizedBox(height: AppSpacing.md),
                              ],
                              Text('الوصفة الطبية (الروشتة):',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.getHeading(context),
                                  )),
                              const SizedBox(height: AppSpacing.xs),
                              if (apt.prescriptions.isEmpty)
                                Text('لم يتم إرفاق علاج بعد.',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: AppColors.getTextSecondary(context),
                                    ))
                              else
                                ...apt.prescriptions.map(
                                  (p) => Container(
                                    margin: const EdgeInsets.only(
                                        bottom: AppSpacing.xs),
                                    padding: const EdgeInsets.all(AppSpacing.sm),
                                    decoration: BoxDecoration(
                                      color: AppColors.getSurface(context),
                                      borderRadius: BorderRadius.circular(
                                          AppSpacing.radiusSm),
                                      border: Border.all(
                                          color: AppColors.getBorder(context)),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.medication_rounded,
                                            color: AppColors.primaryTeal),
                                        const SizedBox(width: AppSpacing.sm),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                '${p.medicine} (${p.dosage})',
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.bold),
                                              ),
                                              Text(
                                                '${p.frequency} لمدة ${p.duration} – ${p.instructions}',
                                                style: AppTypography.caption,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              const SizedBox(height: AppSpacing.md),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.getPrimary(context),
                                    side: BorderSide(color: AppColors.getPrimary(context)),
                                    padding: const EdgeInsets.symmetric(vertical: 11),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                                    ),
                                  ),
                                  icon: const Icon(Icons.replay_rounded, size: 18),
                                  label: const Text(
                                    'أعد حجز نفس الخدمة',
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                                  ),
                                  onPressed: () {
                                    HapticFeedback.selectionClick();
                                    final dept = apt.specialization.trim();
                                    final isPhysio = dept.contains('طبيعي') || dept.contains('تأهيل');
                                    final isLab = dept.contains('تحاليل') || dept.contains('مختبر');
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => HomeCareBookingScreen(
                                          initialService: HomeCareService(
                                            id: 'rebook-${apt.id}',
                                            title: dept.isNotEmpty ? dept : 'زيارة رعاية منزلية',
                                            description: 'إعادة حجز بناءً على زيارتك السابقة مع ${apt.doctorName}',
                                            price: apt.fee > 0 ? apt.fee : 200,
                                            category: isPhysio
                                                ? HomeCareCategory.physiotherapy
                                                : (isLab ? HomeCareCategory.labSampling : HomeCareCategory.nursing),
                                            durationText: '45 دقيقة',
                                            icon: Icons.medical_services_rounded,
                                            includedFeatures: const [
                                              'تنفيذ بواسطة ممارس مرخّص (SCFHS)',
                                              'الدفع مسبقاً بالبطاقة أو نقداً قبل بدء الخدمة',
                                            ],
                                          ),
                                          patientId: widget.patient.id,
                                          patientName: widget.patient.name,
                                          patientPhone: widget.patient.phone,
                                          patientMrn: widget.patient.mrn,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
        },
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _filter == value;
    final primary = AppColors.getPrimary(context);
    return ChoiceChip(
      checkmarkColor: primary,
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          color: isSelected ? primary : AppColors.getTextSecondary(context),
        ),
      ),
      selected: isSelected,
      selectedColor: primary.withValues(alpha: 0.12),
      backgroundColor: AppColors.getSurface(context),
      side: BorderSide(
        color: isSelected ? primary : AppColors.getBorder(context),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
      ),
      onSelected: (_) {
        HapticFeedback.selectionClick();
        setState(() => _filter = value);
      },
    );
  }
}
