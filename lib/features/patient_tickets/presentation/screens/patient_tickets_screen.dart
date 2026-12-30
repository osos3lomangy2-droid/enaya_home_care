import 'package:enaya_home_care/core/design_system/widgets/enaya_loaders.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../../core/di/injection_container.dart' as di;
import '../../domain/entities/patient_ticket_entity.dart';
import '../cubit/patient_tickets_cubit.dart';
import '../cubit/patient_tickets_state.dart';

class PatientTicketsScreen extends StatefulWidget {
  final int patientId;
  final String patientName;
  final String patientMrn;
  final PatientTicketsCubit? cubitOverride;

  const PatientTicketsScreen({
    super.key,
    this.patientId = 101,
    this.patientName = '',
    this.patientMrn = 'MRN-2026-9021',
    this.cubitOverride,
  });

  @override
  State<PatientTicketsScreen> createState() => _PatientTicketsScreenState();
}

class _PatientTicketsScreenState extends State<PatientTicketsScreen> {
  late final PatientTicketsCubit _cubit;
  late final bool _ownsCubit;

  @override
  void initState() {
    super.initState();
    if (widget.cubitOverride != null) {
      _cubit = widget.cubitOverride!;
      _ownsCubit = false;
    } else {
      _cubit = di.sl<PatientTicketsCubit>();
      _ownsCubit = true;
      _cubit.loadTickets(
        patientId: widget.patientId,
        mrn: widget.patientMrn,
      );
    }
  }

  @override
  void dispose() {
    if (_ownsCubit) {
      _cubit.close();
    }
    super.dispose();
  }

  String _categoryLabel(String cat) {
    switch (cat) {
      case 'clinical_delay':
        return 'تأخر إجراء أو زيارة طبية';
      case 'medication_issue':
        return 'ملاحظة دوائية أو صيدلية';
      case 'staff_conduct':
        return 'تعامل الكادر الميداني';
      case 'billing_insurance':
        return 'مطالبة مالية أو تأمينية';
      case 'facility_equipment':
        return 'صيانة غرفة أو جهاز طبي';
      default:
        return cat;
    }
  }

  String _priorityLabel(String p) {
    switch (p) {
      case 'normal':
        return 'اعتيادية';
      case 'urgent':
        return 'عاجلة';
      case 'critical_937':
        return 'حرجة - تصعيد 937';
      default:
        return p;
    }
  }

  Color _priorityColor(String p) {
    switch (p) {
      case 'critical_937':
        return AppColors.primaryTeal;
      case 'urgent':
        return AppColors.headingPetrol;
      case 'normal':
      default:
        return AppColors.primaryTeal;
    }
  }

  String _stateLabel(String state) {
    switch (state) {
      case 'open':
        return 'مفتوح وبانتظار المعالجة';
      case 'investigating':
        return 'قيد التحقيق والمعالجة';
      case 'resolved':
        return 'تمت المعالجة والإغلاق';
      case 'escalated_937':
        return 'مصعد لإدارة الجودة 937';
      default:
        return state;
    }
  }

  Color _stateColor(String state) {
    switch (state) {
      case 'resolved':
        return AppColors.successGreen;
      case 'escalated_937':
        return AppColors.primaryTeal;
      case 'investigating':
      case 'open':
      default:
        return AppColors.headingPetrol;
    }
  }

  void _openCreateTicketSheet() {
    var selectedCategory = 'clinical_delay';
    var selectedPriority = 'urgent';
    final subjectController = TextEditingController();
    final descriptionController = TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.getSurface(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsetsDirectional.only(
                start: AppSpacing.md,
                end: AppSpacing.md,
                top: AppSpacing.md,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.md,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'رفع بلاغ أو شكوى متابعة',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamilyCairo,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.getHeading(ctx),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    DropdownButtonFormField<String>(
                      initialValue: selectedCategory,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: 'تصنيف البلاغ',
                        labelStyle: const TextStyle(
                          fontFamily: AppTypography.fontFamilyCairo,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'clinical_delay',
                          child: Text(
                            'تأخر إجراء أو زيارة طبية',
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamilyCairo,
                            ),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'medication_issue',
                          child: Text(
                            'ملاحظة دوائية أو صيدلية',
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamilyCairo,
                            ),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'staff_conduct',
                          child: Text(
                            'تعامل الكادر الميداني',
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamilyCairo,
                            ),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'billing_insurance',
                          child: Text(
                            'مطالبة مالية أو تأمينية',
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamilyCairo,
                            ),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'facility_equipment',
                          child: Text(
                            'صيانة غرفة أو جهاز طبي',
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamilyCairo,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) {
                          setSheetState(() => selectedCategory = v);
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    DropdownButtonFormField<String>(
                      initialValue: selectedPriority,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: 'درجة الأولوية',
                        labelStyle: const TextStyle(
                          fontFamily: AppTypography.fontFamilyCairo,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'normal',
                          child: Text(
                            'اعتيادية',
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamilyCairo,
                            ),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'urgent',
                          child: Text(
                            'عاجلة',
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamilyCairo,
                            ),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'critical_937',
                          child: Text(
                            'حرجة - تصعيد 937',
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamilyCairo,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) {
                          setSheetState(() => selectedPriority = v);
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextField(
                      controller: subjectController,
                      style: const TextStyle(
                        fontFamily: AppTypography.fontFamilyCairo,
                      ),
                      decoration: InputDecoration(
                        labelText: 'عنوان البلاغ',
                        labelStyle: const TextStyle(
                          fontFamily: AppTypography.fontFamilyCairo,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextField(
                      controller: descriptionController,
                      maxLines: 2,
                      style: const TextStyle(
                        fontFamily: AppTypography.fontFamilyCairo,
                      ),
                      decoration: InputDecoration(
                        labelText: 'تفاصيل البلاغ والملاحظات',
                        labelStyle: const TextStyle(
                          fontFamily: AppTypography.fontFamilyCairo,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ElevatedButton(
                      onPressed: () {
                        _cubit.createTicket(
                          patientId: widget.patientId,
                          ticketCategory: selectedCategory,
                          priority: selectedPriority,
                          subject: subjectController.text.trim().isNotEmpty
                              ? subjectController.text.trim()
                              : 'بلاغ متابعة خدمة',
                          description: descriptionController.text.trim(),
                        );
                        Navigator.of(sheetContext).pop();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryTeal,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'إرسال البلاغ',
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamilyCairo,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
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

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: const Text(
            'علاقات المرضى والبلاغات (937)',
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        body: BlocConsumer<PatientTicketsCubit, PatientTicketsState>(
          bloc: _cubit,
          listener: (context, state) {
            if (state is PatientTicketCreatedSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'تم رفع البلاغ وإحالته لإدارة علاقات المرضى بنجاح',
                    style: TextStyle(fontFamily: AppTypography.fontFamilyCairo),
                  ),
                ),
              );
            }
          },
          builder: (context, state) {
            if (state is PatientTicketsLoading ||
                state is PatientTicketsInitial) {
              return const EnayaSkeletonList(itemCount: 4);
            }

            if (state is PatientTicketsError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        state.message,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamilyCairo,
                          color: AppColors.getHeading(context),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ElevatedButton(
                        onPressed: () => _cubit.loadTickets(
                          patientId: widget.patientId,
                          mrn: widget.patientMrn,
                        ),
                        child: const Text(
                          'إعادة المحاولة',
                          style: TextStyle(
                            fontFamily: AppTypography.fontFamilyCairo,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            final tickets = state is PatientTicketsLoaded
                ? state.tickets
                : state is PatientTicketCreatedSuccess
                    ? state.tickets
                    : const <PatientTicketEntity>[];

            final activeCount =
                tickets.where((t) => t.state != 'resolved').length;
            final resolvedCount =
                tickets.where((t) => t.state == 'resolved').length;

            return ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                32,
              ),
              children: [
                _buildPatientHeaderCard(context),
                const SizedBox(height: AppSpacing.md),
                if (tickets.isEmpty)
                  _buildEmptyState(context)
                else ...[
                  _buildSummaryStrip(context, activeCount, resolvedCount),
                  const SizedBox(height: AppSpacing.md),
                  ...tickets.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: _buildTicketCard(context, item),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _openCreateTicketSheet,
                    icon: const Icon(Icons.support_agent_rounded),
                    label: const Text(
                      'رفع بلاغ أو شكوى متابعة',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamilyCairo,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryTeal,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildPatientHeaderCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.getBorder(context)),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryTeal.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.person_outline_rounded,
                  color: AppColors.primaryTeal,
                  size: 22,
                ),
              ),
              Text(
                widget.patientName,
                style: TextStyle(
                  fontFamily: AppTypography.fontFamilyCairo,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.getHeading(context),
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.getPrimaryLight(context),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              widget.patientMrn,
              style: const TextStyle(
                fontFamily: AppTypography.fontFamilyTajawal,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryTeal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryStrip(
    BuildContext context,
    int activeCount,
    int resolvedCount,
  ) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        _buildMetricChip(
          context,
          label: 'قيد المعالجة',
          value: '$activeCount',
        ),
        _buildMetricChip(
          context,
          label: 'تمت المعالجة',
          value: '$resolvedCount',
        ),
      ],
    );
  }

  Widget _buildMetricChip(
    BuildContext context, {
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.getPrimaryLight(context),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Wrap(
        spacing: 6,
        runSpacing: 2,
        children: [
          Text(
            '$label:',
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
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.getHeading(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTicketCard(BuildContext context, PatientTicketEntity item) {
    final statusColor = _stateColor(item.state);
    final priorityColor = _priorityColor(item.priority);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: statusColor.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                _categoryLabel(item.ticketCategory),
                style: const TextStyle(
                  fontFamily: AppTypography.fontFamilyCairo,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryTeal,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _stateLabel(item.state),
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyCairo,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            item.subject,
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.getHeading(context),
            ),
          ),
          if (item.description.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              item.description,
              style: TextStyle(
                fontFamily: AppTypography.fontFamilyCairo,
                fontSize: 13,
                color: AppColors.getTextSecondary(context),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              _buildMetricChip(
                context,
                label: 'الرقم',
                value: item.name,
              ),
              _buildMetricChip(
                context,
                label: 'زمن الاستجابة SLA',
                value: '${item.slaHours} ساعات',
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: priorityColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _priorityLabel(item.priority),
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyCairo,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: priorityColor,
                  ),
                ),
              ),
            ],
          ),
          if (item.assignedOfficer.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              'المسؤول: ${item.assignedOfficer}',
              style: TextStyle(
                fontFamily: AppTypography.fontFamilyCairo,
                fontSize: 12,
                color: AppColors.getTextSecondary(context),
              ),
            ),
          ],
          if (item.resolutionNotes.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              'الإجراء التصحيحي: ${item.resolutionNotes}',
              style: const TextStyle(
                fontFamily: AppTypography.fontFamilyCairo,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.successGreen,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.getBorder(context)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.support_agent_rounded,
            size: 40,
            color: AppColors.primaryTeal,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'لا توجد بلاغات أو شكاوى مسجلة حالياً',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.getHeading(context),
            ),
          ),
        ],
      ),
    );
  }
}

