import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/entities/care_plan_entity.dart';
import '../cubit/care_plans_cubit.dart';
import '../cubit/care_plans_state.dart';

class CarePlanScreen extends StatelessWidget {
  final int patientId;
  final String patientName;
  final String patientMrn;
  final String patientPhone;
  final CarePlansCubit? cubitOverride;

  const CarePlanScreen({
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
          ..loadActiveCarePlan(
            mrn: effectiveMrn,
            phone: effectivePhone,
            patientId: patientId,
          ),
        child: _CarePlanBody(
          patientName: effectiveName,
          patientMrn: effectiveMrn,
        ),
      );
    }

    return BlocProvider(
      create: (_) => sl<CarePlansCubit>()
        ..loadActiveCarePlan(
          mrn: effectiveMrn,
          phone: effectivePhone,
          patientId: patientId,
        ),
      child: _CarePlanBody(
        patientName: effectiveName,
        patientMrn: effectiveMrn,
      ),
    );
  }
}

class _CarePlanBody extends StatefulWidget {
  final String patientName;
  final String patientMrn;

  const _CarePlanBody({
    required this.patientName,
    required this.patientMrn,
  });

  @override
  State<_CarePlanBody> createState() => _CarePlanBodyState();
}

class _CarePlanBodyState extends State<_CarePlanBody> {
  final Set<int> _completedExercises = {};

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'خطة الرعاية والتأهيل',
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyTajawal,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: AppColors.primaryTeal,
          foregroundColor: Colors.white,
        ),
        body: BlocBuilder<CarePlansCubit, CarePlansState>(
          builder: (context, state) {
            if (state is CarePlansLoading || state is CarePlansInitial) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is CarePlansError) {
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

            final loaded = state as CarePlansLoaded;
            final plan = loaded.carePlan;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildPatientHeader(context),
                  const SizedBox(height: AppSpacing.md),
                  if (plan == null)
                    _buildEmptyState(context)
                  else ...[
                    _buildProgressCard(context, plan),
                    const SizedBox(height: AppSpacing.md),
                    _buildDiagnosisAndTeamCard(context, plan),
                    const SizedBox(height: AppSpacing.md),
                    _buildGoalsCard(context, plan),
                    const SizedBox(height: AppSpacing.md),
                    _buildDailyExercisesCard(context, plan),
                    const SizedBox(height: AppSpacing.md),
                    _buildNutritionCard(context, plan),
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
                Icons.assignment_ind_rounded,
                color: AppColors.primaryTeal,
                size: 28,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.patientName,
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamilyTajawal,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: AppColors.getHeading(context),
                    ),
                  ),
                  Text(
                    'خطة الرعاية المنزلية الفردية',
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
                widget.patientMrn,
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
      key: const Key('care_plan_empty_state'),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.getBorder(context)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.assignment_late_outlined,
            size: 40,
            color: AppColors.getTextSecondary(context),
          ),
          const SizedBox(height: 10),
          Text(
            'لا توجد خطة رعاية نشطة حالياً',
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
            'سيتم عرض خطة التأهيل والتمارين المنزلية هنا فور اعتمادها من الطبيب المشرف.',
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

  Widget _buildProgressCard(BuildContext context, CarePlanEntity plan) {
    final progress = plan.progressPercentage.clamp(0, 100);
    final primary = AppColors.getPrimary(context);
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
            spacing: 10,
            runSpacing: 6,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'نسبة الإنجاز والتعافي',
                style: TextStyle(
                  fontFamily: AppTypography.fontFamilyTajawal,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: AppColors.getHeading(context),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$progress%',
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyTajawal,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress / 100.0,
              minHeight: 10,
              backgroundColor: AppColors.getSurfaceHigh(context),
              valueColor: AlwaysStoppedAnimation<Color>(primary),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              Text(
                'رقم الخطة: ${plan.name}',
                style: TextStyle(
                  fontFamily: AppTypography.fontFamilyTajawal,
                  fontSize: 12,
                  color: AppColors.getTextSecondary(context),
                ),
              ),
              Text(
                'البدء: ${plan.startDate}',
                style: TextStyle(
                  fontFamily: AppTypography.fontFamilyTajawal,
                  fontSize: 12,
                  color: AppColors.getTextSecondary(context),
                ),
              ),
              Text(
                'المستهدف: ${plan.targetDate}',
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
    );
  }

  Widget _buildDiagnosisAndTeamCard(
    BuildContext context,
    CarePlanEntity plan,
  ) {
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
          Text(
            'التشخيص الطبي والفريق المشرف',
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyTajawal,
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: AppColors.getHeading(context),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            plan.primaryDiagnosis,
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyCairo,
              fontWeight: FontWeight.w700,
              fontSize: 14,
              color: AppColors.primaryTeal,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              _teamBadge(context, 'الطبيب المشرف: ', plan.doctorName),
              _teamBadge(context, 'أخصائي التأهيل: ', plan.therapistName),
            ],
          ),
        ],
      ),
    );
  }

  Widget _teamBadge(BuildContext context, String label, String value) {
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
              fontWeight: FontWeight.bold,
              fontSize: 13,
              color: AppColors.getHeading(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalsCard(BuildContext context, CarePlanEntity plan) {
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
          Text(
            'الأهداف التأهيلية المعتمدة',
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyTajawal,
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: AppColors.getHeading(context),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            plan.rehabGoals,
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

  Widget _buildDailyExercisesCard(
    BuildContext context,
    CarePlanEntity plan,
  ) {
    final exercises = plan.exerciseList;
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
            runSpacing: 4,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'التمارين المنزلية اليومية',
                style: TextStyle(
                  fontFamily: AppTypography.fontFamilyTajawal,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: AppColors.getHeading(context),
                ),
              ),
              Text(
                '${_completedExercises.length} / ${exercises.length}',
                key: const Key('exercises_completed_counter'),
                style: const TextStyle(
                  fontFamily: AppTypography.fontFamilyTajawal,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: AppColors.primaryTeal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...List.generate(exercises.length, (index) {
            final isDone = _completedExercises.contains(index);
            return Material(
              color: Colors.transparent,
              child: CheckboxListTile(
                key: Key('exercise_checkbox_$index'),
                value: isDone,
                onChanged: (val) {
                  setState(() {
                    if (val == true) {
                      _completedExercises.add(index);
                    } else {
                      _completedExercises.remove(index);
                    }
                  });
                },
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: AppColors.primaryTeal,
                title: Text(
                  exercises[index],
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyCairo,
                    fontSize: 13,
                    decoration: isDone ? TextDecoration.lineThrough : null,
                    color: isDone
                        ? AppColors.getTextSecondary(context)
                        : AppColors.getHeading(context),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildNutritionCard(BuildContext context, CarePlanEntity plan) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.successGreen.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(
          color: AppColors.successGreen.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Icon(
                Icons.restaurant_menu_rounded,
                color: AppColors.successGreen,
                size: 20,
              ),
              Text(
                'التوصيات الغذائية ونظام الحمية',
                style: TextStyle(
                  fontFamily: AppTypography.fontFamilyTajawal,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: AppColors.getHeading(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            plan.nutritionInstructions,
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
}

