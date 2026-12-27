import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/entities/patient_feedback_entity.dart';
import '../cubit/patient_feedback_cubit.dart';
import '../cubit/patient_feedback_state.dart';

class PatientFeedbackScreen extends StatelessWidget {
  final int patientId;
  final String patientName;
  final String patientMrn;
  final String patientPhone;
  final PatientFeedbackCubit? cubitOverride;

  const PatientFeedbackScreen({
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
          ..loadPendingFeedbacks(mrn: effectiveMrn, phone: patientPhone),
        child: _PatientFeedbackBody(
          patientId: patientId,
          patientName: effectiveName,
          patientMrn: effectiveMrn,
        ),
      );
    }

    return BlocProvider(
      create: (_) => sl<PatientFeedbackCubit>()
        ..loadPendingFeedbacks(mrn: effectiveMrn, phone: patientPhone),
      child: _PatientFeedbackBody(
        patientId: patientId,
        patientName: effectiveName,
        patientMrn: effectiveMrn,
      ),
    );
  }
}

class _PatientFeedbackBody extends StatefulWidget {
  final int patientId;
  final String patientName;
  final String patientMrn;

  const _PatientFeedbackBody({
    required this.patientId,
    required this.patientName,
    required this.patientMrn,
  });

  @override
  State<_PatientFeedbackBody> createState() => _PatientFeedbackBodyState();
}

class _PatientFeedbackBodyState extends State<_PatientFeedbackBody> {
  int _overallRating = 5;
  int _punctualityRating = 5;
  int _clinicalCareRating = 5;
  int _communicationRating = 5;
  final TextEditingController _commentsController = TextEditingController();

  @override
  void dispose() {
    _commentsController.dispose();
    super.dispose();
  }

  void _showConfirmationDialog(PatientFeedbackLoaded state) {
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
                  'شكراً لتقييمك',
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
                    state.successMessage ??
                        'شكراً لك، تم استلام تقييمك بنجاح وإرساله إلى إدارة الجودة في العالمية للرعاية المنزلية.',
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
                            text: 'الرقم المرجعي: ',
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamilyCairo,
                              fontSize: 12,
                              color: AppColors.getTextSecondary(context),
                            ),
                          ),
                          TextSpan(
                            text: state.referenceCode ?? 'FDB/2026/01201',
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
            'تقييم تجربة المريض',
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyTajawal,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: AppColors.primaryTeal,
          foregroundColor: Colors.white,
        ),
        body: BlocConsumer<PatientFeedbackCubit, PatientFeedbackState>(
          listener: (context, state) {
            if (state is PatientFeedbackLoaded) {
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
                context.read<PatientFeedbackCubit>().clearFeedback();
              } else if (state.successMessage != null) {
                _showConfirmationDialog(state);
                context.read<PatientFeedbackCubit>().clearFeedback();
              }
            }
          },
          builder: (context, state) {
            if (state is PatientFeedbackLoading ||
                state is PatientFeedbackInitial) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is PatientFeedbackError) {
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

            final loaded = state as PatientFeedbackLoaded;
            final service = loaded.pendingServices.isNotEmpty
                ? loaded.pendingServices.first
                : PatientFeedbackEntity(
                    id: 1101,
                    patientId: widget.patientId,
                    patientName: widget.patientName,
                    patientMrn: widget.patientMrn,
                    feedbackTarget: 'home_care',
                    serviceTitle: 'زيارة الرعاية المنزلية للعناية بالجروح',
                    targetName: 'أ. سارة المنصور',
                    visitDate: '2026-11-28 10:30',
                  );

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildPatientHeader(context),
                  const SizedBox(height: AppSpacing.md),
                  _buildServiceCard(context, service),
                  const SizedBox(height: AppSpacing.md),
                  _buildRatingsCard(context),
                  const SizedBox(height: AppSpacing.md),
                  _buildCommentsCard(context),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      key: const Key('submit_feedback_button'),
                      onPressed: loaded.isSubmitting
                          ? null
                          : () {
                              context
                                  .read<PatientFeedbackCubit>()
                                  .submitFeedback(
                                    patientId: widget.patientId,
                                    feedbackTarget: service.feedbackTarget,
                                    targetName: service.targetName,
                                    rating: _overallRating,
                                    punctualityRating: _punctualityRating,
                                    clinicalCareRating: _clinicalCareRating,
                                    communicationRating: _communicationRating,
                                    comments: _commentsController.text.trim(),
                                  );
                            },
                      icon: loaded.isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.send_rounded),
                      label: const Text(
                        'إرسال التقييم لإدارة الجودة',
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamilyTajawal,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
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
                          borderRadius: BorderRadius.circular(12),
                        ),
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
                Icons.rate_review_rounded,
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
                    'استبيان رضا المريض',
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

  Widget _buildServiceCard(
    BuildContext context,
    PatientFeedbackEntity service,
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
            service.serviceTitle,
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyTajawal,
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: AppColors.getHeading(context),
            ),
          ),
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'مقدم الخدمة: ',
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyCairo,
                    fontSize: 13,
                    color: AppColors.getTextSecondary(context),
                  ),
                ),
                TextSpan(
                  text: service.targetName,
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyCairo,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: AppColors.getHeading(context),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'تاريخ الزيارة: ',
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyCairo,
                    fontSize: 13,
                    color: AppColors.getTextSecondary(context),
                  ),
                ),
                TextSpan(
                  text: service.visitDate,
                  style: TextStyle(
                    fontFamily: AppTypography.fontFamilyTajawal,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: AppColors.getHeading(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingsCard(BuildContext context) {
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
          _buildRatingRow(
            context,
            keyPrefix: 'overall',
            label: 'التقييم العام للخدمة',
            value: _overallRating,
            onChanged: (v) => setState(() => _overallRating = v),
          ),
          const Divider(height: 20),
          _buildRatingRow(
            context,
            keyPrefix: 'punctuality',
            label: 'دقة المواعيد والالتزام بالوقت',
            value: _punctualityRating,
            onChanged: (v) => setState(() => _punctualityRating = v),
          ),
          const Divider(height: 20),
          _buildRatingRow(
            context,
            keyPrefix: 'clinical',
            label: 'مستوى الرعاية والاهتمام الطبي',
            value: _clinicalCareRating,
            onChanged: (v) => setState(() => _clinicalCareRating = v),
          ),
          const Divider(height: 20),
          _buildRatingRow(
            context,
            keyPrefix: 'communication',
            label: 'وضوح الإرشادات وحسن التعامل',
            value: _communicationRating,
            onChanged: (v) => setState(() => _communicationRating = v),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingRow(
    BuildContext context, {
    required String keyPrefix,
    required String label,
    required int value,
    required ValueChanged<int> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                fontFamily: AppTypography.fontFamilyCairo,
                fontWeight: FontWeight.w700,
                fontSize: 13,
                color: AppColors.getHeading(context),
              ),
            ),
            Text(
              '$value / 5',
              style: const TextStyle(
                fontFamily: AppTypography.fontFamilyTajawal,
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: AppColors.primaryTeal,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 2,
          runSpacing: 2,
          children: List.generate(5, (index) {
            final star = index + 1;
            final isSelected = star <= value;
            return IconButton(
              key: Key('${keyPrefix}_star_$star'),
              onPressed: () => onChanged(star),
              padding: const EdgeInsets.all(4),
              constraints: const BoxConstraints(),
              icon: Icon(
                isSelected ? Icons.star_rounded : Icons.star_border_rounded,
                color: isSelected
                    ? AppColors.headingPetrol
                    : AppColors.getTextSecondary(context),
                size: 28,
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildCommentsCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.getBorder(context)),
      ),
      child: TextField(
        key: const Key('feedback_comments_field'),
        controller: _commentsController,
        maxLines: 3,
        style: const TextStyle(
          fontFamily: AppTypography.fontFamilyCairo,
          fontSize: 14,
        ),
        decoration: InputDecoration(
          labelText: 'مقترحات وملاحظات لإدارة العالمية للرعاية المنزلية',
          labelStyle: const TextStyle(
            fontFamily: AppTypography.fontFamilyCairo,
            fontSize: 13,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }
}

