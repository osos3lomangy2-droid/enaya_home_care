import 'package:flutter/material.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../auth/domain/entities/patient_entity.dart';

class ProfileTabView extends StatelessWidget {
  final PatientEntity patient;

  const ProfileTabView({super.key, required this.patient});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: AppSpacing.paddingPage,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Patient Profile Card
          Card(
            elevation: 0,
            color: AppColors.getSurface(context),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              side: BorderSide(color: AppColors.getBorder(context)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: AppColors.getPrimaryLight(context),
                    child: Text(
                      patient.name.isNotEmpty ? patient.name[0] : 'م',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.getPrimary(context),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(patient.name, style: AppTypography.heading2),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.getPrimary(context).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'MRN: ${patient.mrn}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.getPrimary(context),
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ),
                            if (patient.bloodGroup.isNotEmpty) ...[
                              const SizedBox(width: AppSpacing.sm),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.getPrimaryLight(context),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  '${AppStrings.bloodGroupLabel}${AppStrings.formatBloodGroup(patient.bloodGroup)}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.getPrimary(context),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          const Text('البيانات الأساسية للمريض', style: AppTypography.heading3),
          const SizedBox(height: AppSpacing.sm),

          Card(
            elevation: 0,
            color: AppColors.getSurface(context),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              side: BorderSide(color: AppColors.getBorder(context)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                children: [
                  _buildProfileRow(context, 'الاسم الكامل', patient.name, Icons.person_outline_rounded),
                  Divider(height: 1, color: AppColors.getDivider(context)),
                  _buildProfileRow(context, 'رقم الملف الطبي (MRN)', patient.mrn, Icons.assignment_ind_outlined),
                  Divider(height: 1, color: AppColors.getDivider(context)),
                  _buildProfileRow(context, 'رقم الهاتف المسجل', patient.phone, Icons.phone_outlined),
                  Divider(height: 1, color: AppColors.getDivider(context)),
                  _buildProfileRow(
                    context,
                    'الجنس',
                    patient.gender == 'female' ? 'أنثى' : 'ذكر',
                    Icons.wc_rounded,
                  ),
                  Divider(height: 1, color: AppColors.getDivider(context)),
                  _buildProfileRow(
                    context,
                    'العمر',
                    patient.age > 0 ? '${patient.age} سنة' : 'غير محدد',
                    Icons.cake_outlined,
                  ),
                  Divider(height: 1, color: AppColors.getDivider(context)),
                  _buildProfileRow(
                    context,
                    'حالة الرعاية المنزلية',
                    patient.isAdmitted
                        ? 'خطة رعاية نشطة (${patient.bedName})'
                        : 'متابعة حسب الطلب',
                    Icons.hotel_outlined,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          const Text('التزامن السحابي والربط الطبي', style: AppTypography.heading3),
          const SizedBox(height: AppSpacing.sm),

          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.vitalNormalBg,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(color: AppColors.vitalNormal.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.cloud_done_rounded, color: AppColors.vitalNormal),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'الملف الطبي موثق ومتزامن مع السجل الصحي الرقمي',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.vitalNormal,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'جميع البيانات الطبية والزيارات المنزلية مؤمنة ومحفوظة في قاعدة بيانات العالمية للرعاية المنزلية.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.getTextSecondary(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileRow(BuildContext context, String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.getTextSecondary(context)),
          const SizedBox(width: AppSpacing.md),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: AppColors.getTextSecondary(context),
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppColors.getHeading(context),
            ),
          ),
        ],
      ),
    );
  }
}
