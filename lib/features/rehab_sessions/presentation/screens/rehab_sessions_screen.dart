import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../../core/di/injection_container.dart' as di;
import '../../domain/entities/rehab_session_entity.dart';
import '../cubit/rehab_sessions_cubit.dart';
import '../cubit/rehab_sessions_state.dart';

class RehabSessionsScreen extends StatefulWidget {
  final int patientId;
  final String patientName;
  final String patientMrn;
  final RehabSessionsCubit? cubitOverride;

  const RehabSessionsScreen({
    super.key,
    this.patientId = 101,
    this.patientName = 'عبدالرحمن الشهري',
    this.patientMrn = 'MRN-2026-9021',
    this.cubitOverride,
  });

  @override
  State<RehabSessionsScreen> createState() => _RehabSessionsScreenState();
}

class _RehabSessionsScreenState extends State<RehabSessionsScreen> {
  late final RehabSessionsCubit _cubit;
  late final bool _ownsCubit;

  @override
  void initState() {
    super.initState();
    if (widget.cubitOverride != null) {
      _cubit = widget.cubitOverride!;
      _ownsCubit = false;
    } else {
      _cubit = di.sl<RehabSessionsCubit>();
      _ownsCubit = true;
      _cubit.loadRehabSessions(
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

  String _therapyTypeLabel(String type) {
    switch (type) {
      case 'physical_therapy':
        return 'علاج طبيعي حركي';
      case 'occupational_therapy':
        return 'علاج وظيفي';
      case 'speech_therapy':
        return 'علاج نطق وتخاطب';
      case 'respiratory_rehab':
        return 'تأهيل تنفسي';
      case 'neuro_rehab':
        return 'تأهيل عصبي';
      default:
        return type;
    }
  }

  String _mobilityLevelLabel(String level) {
    switch (level) {
      case 'bed_bound':
        return 'طريح الفراش';
      case 'wheelchair':
        return 'كرسي متحرك';
      case 'walker_assisted':
        return 'مشي بمساعدة المشاية';
      case 'cane_assisted':
        return 'مشي بمساعدة العكاز';
      case 'independent':
        return 'مشي مستقل';
      default:
        return level;
    }
  }

  String _stateLabel(String state) {
    switch (state) {
      case 'scheduled':
        return 'مجدولة';
      case 'in_progress':
        return 'قيد التنفيذ';
      case 'completed':
        return 'مكتملة';
      case 'cancelled':
        return 'ملغاة';
      default:
        return state;
    }
  }

  Color _stateColor(String state) {
    switch (state) {
      case 'completed':
        return AppColors.successGreen;
      case 'in_progress':
        return AppColors.headingPetrol;
      case 'cancelled':
        return AppColors.primaryTeal;
      case 'scheduled':
      default:
        return AppColors.primaryTeal;
    }
  }

  void _openBookSessionSheet() {
    String selectedType = 'physical_therapy';
    final dateController = TextEditingController(text: '2026-12-01 10:00');
    final durationController = TextEditingController(text: '45');
    final notesController = TextEditingController();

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
                      'حجز جلسة تأهيل جديدة',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamilyCairo,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.getHeading(ctx),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    DropdownButtonFormField<String>(
                      initialValue: selectedType,
                      decoration: InputDecoration(
                        labelText: 'نوع الجلسة التأهيلية',
                        labelStyle: const TextStyle(
                          fontFamily: AppTypography.fontFamilyCairo,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'physical_therapy',
                          child: Text(
                            'علاج طبيعي حركي',
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamilyCairo,
                            ),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'occupational_therapy',
                          child: Text(
                            'علاج وظيفي',
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamilyCairo,
                            ),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'speech_therapy',
                          child: Text(
                            'علاج نطق وتخاطب',
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamilyCairo,
                            ),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'respiratory_rehab',
                          child: Text(
                            'تأهيل تنفسي',
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamilyCairo,
                            ),
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'neuro_rehab',
                          child: Text(
                            'تأهيل عصبي',
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamilyCairo,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setSheetState(() => selectedType = val);
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextField(
                      controller: dateController,
                      style: const TextStyle(
                        fontFamily: AppTypography.fontFamilyTajawal,
                      ),
                      decoration: InputDecoration(
                        labelText: 'تاريخ ووقت الجلسة',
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
                      controller: durationController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(
                        fontFamily: AppTypography.fontFamilyTajawal,
                      ),
                      decoration: InputDecoration(
                        labelText: 'المدة بالدقائق',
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
                      controller: notesController,
                      maxLines: 2,
                      style: const TextStyle(
                        fontFamily: AppTypography.fontFamilyCairo,
                      ),
                      decoration: InputDecoration(
                        labelText: 'ملاحظات وأهداف الجلسة',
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
                        final duration =
                            int.tryParse(durationController.text.trim()) ?? 45;
                        _cubit.bookRehabSession(
                          therapyType: selectedType,
                          sessionDate: dateController.text.trim(),
                          durationMinutes: duration,
                          notes: notesController.text.trim(),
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
                        'تأكيد الحجز',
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
            'العلاج الطبيعي والتأهيل الحركي',
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _openBookSessionSheet,
          backgroundColor: AppColors.primaryTeal,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add_rounded),
          label: const Text(
            'حجز جلسة تأهيل جديدة',
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        body: BlocConsumer<RehabSessionsCubit, RehabSessionsState>(
          bloc: _cubit,
          listener: (context, state) {
            if (state is RehabSessionBookedSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'تم حجز جلسة التأهيل الطبي بنجاح',
                    style: TextStyle(fontFamily: AppTypography.fontFamilyCairo),
                  ),
                ),
              );
            }
          },
          builder: (context, state) {
            if (state is RehabSessionsLoading || state is RehabSessionsInitial) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is RehabSessionsError) {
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
                        onPressed: () => _cubit.loadRehabSessions(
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

            final sessions = state is RehabSessionsLoaded
                ? state.sessions
                : state is RehabSessionBookedSuccess
                    ? state.sessions
                    : const <RehabSessionEntity>[];

            return ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                96,
              ),
              children: [
                _buildPatientHeaderCard(context),
                const SizedBox(height: AppSpacing.md),
                if (sessions.isEmpty)
                  _buildEmptyState(context)
                else ...[
                  _buildFimSummaryCard(context, sessions.first),
                  const SizedBox(height: AppSpacing.md),
                  if (sessions.first.homeExerciseRecommendations.isNotEmpty) ...[
                    _buildHomeExercisesCard(
                      context,
                      sessions.first.homeExerciseRecommendations,
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  Text(
                    'سجل جلسات التأهيل',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamilyCairo,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.getHeading(context),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ...sessions.map(
                    (session) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: _buildSessionCard(context, session),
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

  Widget _buildFimSummaryCard(
    BuildContext context,
    RehabSessionEntity latest,
  ) {
    final progress = (latest.fimScore / 126.0).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primaryTeal.withValues(alpha: 0.3)),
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
                'مقياس الاستقلالية الوظيفية (FIM)',
                style: TextStyle(
                  fontFamily: AppTypography.fontFamilyCairo,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.getHeading(context),
                ),
              ),
              Text(
                '${latest.fimScore} / 126',
                style: const TextStyle(
                  fontFamily: AppTypography.fontFamilyTajawal,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryTeal,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: AppColors.getBorder(context),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.primaryTeal),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              _buildMetricChip(
                context,
                label: 'الحركة',
                value: _mobilityLevelLabel(latest.mobilityLevel),
                valueFontFamily: AppTypography.fontFamilyCairo,
              ),
              _buildMetricChip(
                context,
                label: 'مستوى الألم',
                value: '${latest.painScore} / 10',
                valueFontFamily: AppTypography.fontFamilyTajawal,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricChip(
    BuildContext context, {
    required String label,
    required String value,
    required String valueFontFamily,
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
        crossAxisAlignment: WrapCrossAlignment.center,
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
              fontFamily: valueFontFamily,
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.getHeading(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHomeExercisesCard(
    BuildContext context,
    String recommendations,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.getBorder(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'توصيات التمارين المنزلية اليومية',
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.getHeading(context),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            recommendations,
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              fontSize: 13,
              color: AppColors.getTextSecondary(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionCard(BuildContext context, RehabSessionEntity session) {
    final statusColor = _stateColor(session.state);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.getBorder(context)),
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
                _therapyTypeLabel(session.therapyType),
                style: TextStyle(
                  fontFamily: AppTypography.fontFamilyCairo,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.getHeading(context),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _stateLabel(session.state),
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
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(
                session.name,
                style: const TextStyle(
                  fontFamily: AppTypography.fontFamilyTajawal,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryTeal,
                ),
              ),
              Text(
                session.sessionDate,
                style: TextStyle(
                  fontFamily: AppTypography.fontFamilyTajawal,
                  fontSize: 12,
                  color: AppColors.getTextSecondary(context),
                ),
              ),
              Text(
                '${session.durationMinutes} دقيقة',
                style: TextStyle(
                  fontFamily: AppTypography.fontFamilyTajawal,
                  fontSize: 12,
                  color: AppColors.getTextSecondary(context),
                ),
              ),
            ],
          ),
          if (session.therapistName.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              'المعالج: ${session.therapistName}',
              style: TextStyle(
                fontFamily: AppTypography.fontFamilyCairo,
                fontSize: 13,
                color: AppColors.getHeading(context),
              ),
            ),
          ],
          if (session.targetedGoals.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              'الأهداف: ${session.targetedGoals}',
              style: TextStyle(
                fontFamily: AppTypography.fontFamilyCairo,
                fontSize: 12,
                color: AppColors.getTextSecondary(context),
              ),
            ),
          ],
          if (session.exercisesCompleted.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              'التمارين المنجزة: ${session.exercisesCompleted}',
              style: TextStyle(
                fontFamily: AppTypography.fontFamilyCairo,
                fontSize: 12,
                color: AppColors.getTextSecondary(context),
              ),
            ),
          ],
          if (session.nextSessionDate.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: 6,
              runSpacing: 2,
              children: [
                Text(
                  'الجلسة القادمة:',
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyCairo,
                    fontSize: 12,
                    color: AppColors.getTextSecondary(context),
                  ),
                ),
                Text(
                  session.nextSessionDate,
                  style: const TextStyle(
                    fontFamily: AppTypography.fontFamilyTajawal,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryTeal,
                  ),
                ),
              ],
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
            Icons.accessibility_new_rounded,
            size: 40,
            color: AppColors.primaryTeal,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'لا توجد جلسات تأهيل مسجلة حالياً',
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

