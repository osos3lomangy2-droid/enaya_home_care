import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/entities/health_passport_entity.dart';
import '../../domain/entities/patient_allergy_entity.dart';
import '../cubit/health_passport_cubit.dart';
import '../cubit/health_passport_state.dart';

class HealthPassportScreen extends StatelessWidget {
  final int patientId;
  final String patientName;
  final String patientMrn;
  final String patientPhone;
  final HealthPassportCubit? cubitOverride;

  const HealthPassportScreen({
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
          ..loadHealthPassport(mrn: effectiveMrn, phone: patientPhone),
        child: _HealthPassportBody(
          patientName: effectiveName,
          patientMrn: effectiveMrn,
        ),
      );
    }

    return BlocProvider(
      create: (_) => sl<HealthPassportCubit>()
        ..loadHealthPassport(mrn: effectiveMrn, phone: patientPhone),
      child: _HealthPassportBody(
        patientName: effectiveName,
        patientMrn: effectiveMrn,
      ),
    );
  }
}

class _HealthPassportBody extends StatelessWidget {
  final String patientName;
  final String patientMrn;

  const _HealthPassportBody({
    required this.patientName,
    required this.patientMrn,
  });

  void _showPreviewDialog(BuildContext context, HealthPassportLoaded state) {
    final passport = state.passport;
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
                  color: AppColors.primaryTeal,
                  size: 26,
                ),
                Text(
                  'معاينة الجواز الصحي المعتمد',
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
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primaryTeal.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.primaryTeal.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.qr_code_2_rounded,
                          size: 84,
                          color: AppColors.headingPetrol,
                        ),
                        const SizedBox(height: 6),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            passport.qrVerificationCode,
                            style: const TextStyle(
                              fontFamily: AppTypography.fontFamilyTajawal,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: AppColors.primaryTeal,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _dialogInfoLine(context, 'المريض: ', passport.patientName),
                  const SizedBox(height: 4),
                  _dialogInfoLine(
                    context,
                    'رقم الملف الطبي: ',
                    passport.patientMrn,
                    isNumber: true,
                  ),
                  const SizedBox(height: 4),
                  _dialogInfoLine(
                    context,
                    'فصيلة الدم: ',
                    passport.bloodGroup,
                    isNumber: true,
                  ),
                  const SizedBox(height: 4),
                  _dialogInfoLine(
                    context,
                    'التنبيه التحسسي: ',
                    passport.allergies.isNotEmpty
                        ? passport.allergies.first.name
                        : 'لا يوجد',
                  ),
                ],
              ),
            ),
            actions: [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(dialogContext).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'تم تجهيز نسخة المشاركة المشفرة للجواز الصحي',
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamilyCairo,
                            ),
                          ),
                          backgroundColor: AppColors.primaryTeal,
                        ),
                      );
                    },
                    icon: const Icon(Icons.share_rounded, size: 18),
                    label: const Text(
                      'مشاركة',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamilyTajawal,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(dialogContext).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'تم إرسال التقرير الطبي المعتمد إلى قائمة الطباعة',
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamilyCairo,
                            ),
                          ),
                          backgroundColor: AppColors.successGreen,
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryTeal,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.print_rounded, size: 18),
                    label: const Text(
                      'طباعة',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamilyTajawal,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _dialogInfoLine(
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
              fontSize: 12,
              color: AppColors.getTextSecondary(context),
            ),
          ),
          TextSpan(
            text: value,
            style: TextStyle(
              fontFamily: isNumber
                  ? AppTypography.fontFamilyTajawal
                  : AppTypography.fontFamilyCairo,
              fontWeight: FontWeight.bold,
              fontSize: 12,
              color: AppColors.getHeading(context),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'الجواز الصحي وسجل الحساسية',
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyTajawal,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: AppColors.primaryTeal,
          foregroundColor: Colors.white,
        ),
        body: BlocConsumer<HealthPassportCubit, HealthPassportState>(
          listener: (context, state) {
            if (state is HealthPassportLoaded) {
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
                context.read<HealthPassportCubit>().clearFeedback();
              } else if (state.previewDocument != null) {
                _showPreviewDialog(context, state);
                context.read<HealthPassportCubit>().clearFeedback();
              }
            }
          },
          builder: (context, state) {
            if (state is HealthPassportLoading || state is HealthPassportInitial) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is HealthPassportError) {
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

            final loaded = state as HealthPassportLoaded;
            final passport = loaded.passport;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildPatientHeader(context, passport),
                  const SizedBox(height: AppSpacing.md),
                  _buildPassportCard(context, passport),
                  const SizedBox(height: AppSpacing.md),
                  _buildAllergiesSection(context, passport.allergies),
                  const SizedBox(height: AppSpacing.md),
                  _buildConditionsAndMedicationsCard(context, passport),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      key: const Key('export_health_passport_button'),
                      onPressed: loaded.isDownloading
                          ? null
                          : () => context
                              .read<HealthPassportCubit>()
                              .exportHealthPassportPdf(mrn: passport.patientMrn),
                      icon: loaded.isDownloading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.picture_as_pdf_rounded),
                      label: const Text(
                        'استعراض وتحميل التقرير الطبي المعتمد (PDF)',
                        style: TextStyle(
                          fontFamily: AppTypography.fontFamilyTajawal,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryTeal,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                          horizontal: 14,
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

  Widget _buildPatientHeader(
    BuildContext context,
    HealthPassportEntity passport,
  ) {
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
                Icons.badge_rounded,
                color: AppColors.primaryTeal,
                size: 28,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    passport.patientName.isNotEmpty
                        ? passport.patientName
                        : patientName,
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamilyTajawal,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: AppColors.getHeading(context),
                    ),
                  ),
                  Text(
                    'الجواز الصحي الموحد',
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
                passport.patientMrn.isNotEmpty
                    ? passport.patientMrn
                    : patientMrn,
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

  Widget _buildPassportCard(
    BuildContext context,
    HealthPassportEntity passport,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.headingPetrol,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'بطاقة الجواز الصحي الرقمية',
                    style: TextStyle(
                      fontFamily: AppTypography.fontFamilyTajawal,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'الهوية الوطنية: ${passport.nationalId}',
                    style: const TextStyle(
                      fontFamily: AppTypography.fontFamilyTajawal,
                      fontSize: 13,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    const Text(
                      'فصيلة الدم',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamilyCairo,
                        fontSize: 12,
                        color: AppColors.headingPetrol,
                      ),
                    ),
                    Text(
                      passport.bloodGroup,
                      style: const TextStyle(
                        fontFamily: AppTypography.fontFamilyTajawal,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: AppColors.primaryTeal,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Icon(
                  Icons.qr_code_2_rounded,
                  color: Colors.white,
                  size: 40,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'رمز التحقق المعتمد',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamilyCairo,
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                    Text(
                      passport.qrVerificationCode,
                      style: const TextStyle(
                        fontFamily: AppTypography.fontFamilyTajawal,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: Colors.white,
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

  Widget _buildAllergiesSection(
    BuildContext context,
    List<PatientAllergyEntity> allergies,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.primaryTeal.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(
          color: AppColors.primaryTeal.withValues(alpha: 0.35),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                color: AppColors.primaryTeal,
                size: 22,
              ),
              Text(
                'سجل الحساسية الطبية',
                style: TextStyle(
                  fontFamily: AppTypography.fontFamilyTajawal,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: AppColors.getHeading(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (allergies.isEmpty)
            Text(
              'لا توجد حساسيات طبية مسجلة.',
              style: TextStyle(
                fontFamily: AppTypography.fontFamilyCairo,
                fontSize: 13,
                color: AppColors.getTextSecondary(context),
              ),
            )
          else
            ...allergies.map((al) {
              final isSevere = al.severity == AllergySeverity.severe;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.getSurface(context),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: (isSevere
                            ? AppColors.primaryTeal
                            : AppColors.headingPetrol)
                        .withValues(alpha: 0.4),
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
                        Text(
                          al.name,
                          style: TextStyle(
                            fontFamily: AppTypography.fontFamilyTajawal,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: AppColors.getHeading(context),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: (isSevere
                                    ? AppColors.primaryTeal
                                    : AppColors.headingPetrol)
                                .withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            isSevere ? 'شديدة وخطيرة' : 'متوسطة',
                            style: TextStyle(
                              fontFamily: AppTypography.fontFamilyTajawal,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              color: isSevere
                                  ? AppColors.primaryTeal
                                  : AppColors.headingPetrol,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'الأعراض: ${al.reaction}',
                      style: TextStyle(
                        fontFamily: AppTypography.fontFamilyCairo,
                        fontSize: 13,
                        color: AppColors.getTextSecondary(context),
                      ),
                    ),
                    if (al.notes.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        al.notes,
                        style: const TextStyle(
                          fontFamily: AppTypography.fontFamilyCairo,
                          fontSize: 12,
                          color: AppColors.primaryTeal,
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildConditionsAndMedicationsCard(
    BuildContext context,
    HealthPassportEntity passport,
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
            'الأمراض المزمنة',
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyTajawal,
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: AppColors.getHeading(context),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: passport.chronicConditions
                .map(
                  (cond) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryTeal.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      cond,
                      style: const TextStyle(
                        fontFamily: AppTypography.fontFamilyTajawal,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: AppColors.primaryTeal,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 14),
          Text(
            'الأدوية الفعالة الحالية',
            style: TextStyle(
              fontFamily: AppTypography.fontFamilyTajawal,
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: AppColors.getHeading(context),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: passport.activeMedications
                .map(
                  (med) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.successGreen.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      med,
                      style: const TextStyle(
                        fontFamily: AppTypography.fontFamilyTajawal,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: AppColors.successGreen,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

