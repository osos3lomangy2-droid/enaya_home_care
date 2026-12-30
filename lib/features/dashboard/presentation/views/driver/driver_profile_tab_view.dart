import 'package:flutter/material.dart';
import '../../../../../core/design_system/app_colors.dart';
import '../../../../../core/design_system/app_spacing.dart';
import '../../../../../core/design_system/widgets/enaya_card.dart';
import '../../../../../core/localization/app_strings.dart';
import '../../../../../core/network/session_token_store.dart';
import '../../../../auth/domain/entities/hospital_user_entity.dart';
import '../../../../auth/presentation/screens/login_screen.dart';

class DriverProfileTabView extends StatelessWidget {
  final HospitalUserEntity user;

  const DriverProfileTabView({
    super.key,
    required this.user,
  });

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (dlgContext) => AlertDialog(
        backgroundColor: AppColors.getSurface(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.logout_rounded, color: AppColors.primaryTeal),
            const SizedBox(width: 8),
            Text(
              AppStrings.tr('تسجيل الخروج', 'Logout'),
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
          ],
        ),
        content: Text(
          AppStrings.tr(
            'هل أنت متأكد من رغبتك في تسجيل الخروج من حساب سائق نقل الطاقم؟',
            'Are you sure you want to log out of your field transport account?',
          ),
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dlgContext),
            child: Text(AppStrings.tr('إلغاء', 'Cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.primaryTeal),
            onPressed: () async {
              Navigator.pop(dlgContext);
              await SessionTokenStore.clearSession();
              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            child: Text(AppStrings.tr('تسجيل الخروج', 'Logout')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        100,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EnayaCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.getPrimaryLight(context),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    Icons.local_shipping_rounded,
                    color: AppColors.getPrimary(context),
                    size: 30,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name.isNotEmpty
                            ? user.name
                            : AppStrings.tr('سائق نقل الطاقم', 'Staff Transport Driver'),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.getHeading(context),
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        AppStrings.tr('فريق نقل الطاقم الميداني', 'Field Staff Transport Team'),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: AppColors.getTextSecondary(context),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          EnayaCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.tr('بيانات المركبة والرخصة', 'Vehicle & License Details'),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.getHeading(context),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                _infoRow(
                  context,
                  Icons.badge_outlined,
                  AppStrings.tr('رقم الرخصة / التصنيف', 'License Number'),
                  user.licenseNumber.isNotEmpty ? user.licenseNumber : 'DRV-KSA-4410',
                ),
                const Divider(height: 18),
                _infoRow(
                  context,
                  Icons.directions_car_outlined,
                  AppStrings.tr('سيارة نقل الطاقم المخصصة', 'Assigned Staff Vehicle'),
                  user.departmentLabel.isNotEmpty
                      ? user.departmentLabel
                      : AppStrings.tr('سيارة نقل الطاقم - الرياض', 'Staff Vehicle - Riyadh'),
                ),
                const Divider(height: 18),
                _infoRow(
                  context,
                  Icons.phone_outlined,
                  AppStrings.tr('رقم الجوال التشغيلي', 'Operational Phone'),
                  user.phone.isNotEmpty ? user.phone : '+966500000000',
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primaryTeal,
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () => _confirmLogout(context),
            icon: const Icon(Icons.logout_rounded),
            label: Text(
              AppStrings.tr('تسجيل الخروج', 'Logout'),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(BuildContext context, IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primaryTeal),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.getTextSecondary(context),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColors.getTextPrimary(context),
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
