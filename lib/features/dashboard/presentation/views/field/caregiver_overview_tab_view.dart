import 'package:flutter/material.dart';
import '../../../../../core/design_system/app_colors.dart';
import '../../../../../core/design_system/app_spacing.dart';
import '../../../../../core/design_system/widgets/enaya_card.dart';
import '../../../../auth/domain/entities/hospital_user_entity.dart';

/// لوحة متابعة المرافق المنزلي ونوبات رعاية كبار السن (مع الالتزام بحوكمة حدود الممارسة)
class CaregiverOverviewTabView extends StatefulWidget {
  final HospitalUserEntity user;
  final ValueChanged<int> onNavigateToTab;

  const CaregiverOverviewTabView({
    super.key,
    required this.user,
    required this.onNavigateToTab,
  });

  @override
  State<CaregiverOverviewTabView> createState() => _CaregiverOverviewTabViewState();
}

class _CaregiverOverviewTabViewState extends State<CaregiverOverviewTabView> {
  final Map<String, bool> _shiftChecklist = {
    'إعطاء الوجبات وشرب السوائل في موعدها': true,
    'التذكير بالأدوية الفموية المجدولة (دون حقن)': true,
    'تقليب المريض وتفادي قرح الفراش كل ساعتين': false,
    'مساعدة الحركة الآمنة والنظافة الشخصية': false,
  };

  @override
  Widget build(BuildContext context) {
    final completed = _shiftChecklist.values.where((v) => v).length;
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
                  backgroundColor: AppColors.accentEmerald.withValues(alpha: 0.14),
                  child: const Icon(Icons.elderly_rounded, color: AppColors.accentEmerald, size: 28),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.user.name,
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.getHeading(context)),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'نوبة رعاية منزلية (8 ساعات) • حي النرجس',
                        style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          EnayaCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'قائمة تسليم وردية المرافق ($completed/${_shiftChecklist.length})',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.getHeading(context)),
                    ),
                    const Icon(Icons.verified_user_outlined, color: AppColors.primaryTeal, size: 20),
                  ],
                ),
                const SizedBox(height: 8),
                ..._shiftChecklist.entries.map((entry) {
                  return CheckboxListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    activeColor: AppColors.primaryTeal,
                    title: Text(entry.key, style: const TextStyle(fontSize: 13)),
                    value: entry.value,
                    onChanged: (val) => setState(() => _shiftChecklist[entry.key] = val ?? false),
                  );
                }),
                const Divider(),
                Text(
                  'حوكمة الممارسة: دور المرافق يقتصر على الرعاية اليومية؛ يُمنع أي إجراء تمريضي أو حقن وريدي.',
                  style: TextStyle(fontSize: 12, color: AppColors.getTextSecondary(context)),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.headingPetrol,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('تم إرسال إشعار تصعيد للطبيب المناوب وغرفة العمليات بموقعك الحي.'),
                ),
              );
            },
            icon: const Icon(Icons.sos_rounded),
            label: const Text('تصعيد طبي عاجل / استغاثة (Silent SOS)'),
          ),
        ],
      ),
    );
  }
}
