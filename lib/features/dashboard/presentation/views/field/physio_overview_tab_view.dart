import 'package:flutter/material.dart';
import '../../../../../core/design_system/app_colors.dart';
import '../../../../../core/design_system/app_spacing.dart';
import '../../../../../core/design_system/widgets/enaya_card.dart';
import '../../../../auth/domain/entities/hospital_user_entity.dart';
import '../../../../rehab_sessions/presentation/screens/rehab_sessions_screen.dart';
import '../../../../care_plans/presentation/views/care_plan_screen.dart';

/// لوحة متابعة أخصائي العلاج الطبيعي والتأهيل المنزلي
class PhysioOverviewTabView extends StatelessWidget {
  final HospitalUserEntity user;
  final ValueChanged<int> onNavigateToTab;

  const PhysioOverviewTabView({
    super.key,
    required this.user,
    required this.onNavigateToTab,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EnayaCard(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: AppColors.primaryTeal.withValues(alpha: 0.14),
                  child: const Icon(Icons.accessibility_new_rounded, color: AppColors.primaryTeal, size: 28),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.getHeading(context)),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${user.specializationLabel.isNotEmpty ? user.specializationLabel : "أخصائي علاج طبيعي منزلي"} • ترخيص ${user.licenseNumber}',
                        style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: _metricCard(context, 'جلسات اليوم', '5', 'مؤكدة بالمنزل', AppColors.primaryTeal),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _metricCard(context, 'مؤشر الحركة FIM', '8 / 10', 'تحسن مستمر', AppColors.accentEmerald),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          EnayaCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'جلسات باقات التأهيل النشطة',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.getHeading(context)),
                ),
                const SizedBox(height: 6),
                Text(
                  'مريض: عبدالرحمن الشهري • حي الملقا • باقة 8 جلسات (المتبقي 4 جلسات)',
                  style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context)),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryTeal, foregroundColor: Colors.white),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const RehabSessionsScreen(
                              patientId: 101,
                              patientName: 'عبدالرحمن الشهري',
                              patientMrn: 'MRN-9021',
                            ),
                          ),
                        ),
                        icon: const Icon(Icons.fitness_center_rounded, size: 18),
                        label: const Text('توثيق جلسة FIM'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CarePlanScreen(patientId: 101, patientName: 'عبدالرحمن الشهري'),
                          ),
                        ),
                        icon: const Icon(Icons.event_note_rounded, size: 18),
                        label: const Text('خطة التمارين'),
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

  Widget _metricCard(BuildContext context, String title, String value, String sub, Color accent) {
    return EnayaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context))),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: accent)),
          Text(sub, style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context))),
        ],
      ),
    );
  }
}
