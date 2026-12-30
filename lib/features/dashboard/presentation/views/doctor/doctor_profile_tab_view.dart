import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/design_system/app_colors.dart';
import '../../../../../core/design_system/app_spacing.dart';
import '../../../../../core/design_system/widgets/enaya_card.dart';
import '../../../../../core/network/session_token_store.dart';
import '../../../../../core/theme/app_settings_cubit.dart';
import '../../../../auth/domain/entities/hospital_user_entity.dart';
import '../../../../auth/presentation/screens/login_screen.dart';

class DoctorProfileTabView extends StatefulWidget {
  final HospitalUserEntity user;

  const DoctorProfileTabView({
    super.key,
    required this.user,
  });

  @override
  State<DoctorProfileTabView> createState() => _DoctorProfileTabViewState();
}

class _DoctorProfileTabViewState extends State<DoctorProfileTabView> {
  bool _notificationsEnabled = true;

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (dlgContext) => AlertDialog(
        backgroundColor: AppColors.getSurface(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.logout_rounded, color: AppColors.primaryTeal),
            SizedBox(width: 8),
            Text('تسجيل الخروج', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
          ],
        ),
        content: const Text(
          'هل أنت متأكد من رغبتك في تسجيل الخروج من حساب الطبيب وإنهاء الجلسة الحالية؟',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dlgContext),
            child: const Text('إلغاء'),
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
            child: const Text('تسجيل الخروج'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;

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
          // Doctor Header Card
          EnayaCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: AppColors.getPrimaryLight(context),
                  child: const Icon(
                    Icons.medical_services_rounded,
                    size: 32,
                    color: AppColors.primaryTeal,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.getHeading(context),
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        user.specializationLabel.isNotEmpty
                            ? user.specializationLabel
                            : 'استشاري طب المسنين والرعاية المنزلية',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.primaryTeal,
                          fontWeight: FontWeight.w500,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'ترخيص الهيئة السعودية: ${user.licenseNumber.isNotEmpty ? user.licenseNumber : 'SCFHS-14092837'}',
                        style: TextStyle(
                          fontSize: 12,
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

          // Clinic Schedule & Work Info
          EnayaCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.business_center_rounded, color: AppColors.primaryTeal, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'بيانات الدوام والتغطية الميدانية',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.getHeading(context),
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 18),
                _buildInfoRow(context, Icons.meeting_room_outlined, 'نطاق التغطية', 'الرياض — فرق الرعاية المنزلية'),
                _buildInfoRow(context, Icons.schedule_rounded, 'أوقات الدوام', 'الأحد - الخميس (08:00 ص - 04:00 م)'),
                _buildInfoRow(context, Icons.payments_outlined, 'قيمة الكشف والاستشارة', '250 ر.س (مغطى بالتأمين)'),
                _buildInfoRow(context, Icons.local_hospital_outlined, 'القسم الطبي', 'قسم الباطنية وطب المسنين والتأهيل'),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // App Settings & Preferences
          EnayaCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.settings_outlined, color: AppColors.primaryTeal, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'إعدادات التطبيق والمظهر',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.getHeading(context),
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 18),

                // Dark Mode Switch
                BlocBuilder<AppSettingsCubit, AppSettingsState>(
                  builder: (context, settings) {
                    final isDark = settings.themeMode == ThemeMode.dark;
                    return SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'الوضع الداكن (Dark Mode)',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.getTextPrimary(context),
                        ),
                      ),
                      secondary: Icon(
                        isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                        color: AppColors.primaryTeal,
                      ),
                      value: isDark,
                      activeThumbColor: AppColors.primaryTeal,
                      onChanged: (_) => context.read<AppSettingsCubit>().toggleTheme(),
                    );
                  },
                ),

                // Language Switch
                BlocBuilder<AppSettingsCubit, AppSettingsState>(
                  builder: (context, settings) {
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.translate_rounded, color: AppColors.primaryTeal),
                      title: Text(
                        'لغة التطبيق',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.getTextPrimary(context),
                        ),
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.getPrimaryLight(context),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          settings.isArabic ? 'العربية' : 'English',
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: AppColors.primaryTeal),
                        ),
                      ),
                      onTap: () => context.read<AppSettingsCubit>().toggleLanguage(),
                    );
                  },
                ),

                // Notifications Toggle
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'تنبيهات الحالات الحرجة والمواعيد',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.getTextPrimary(context),
                    ),
                  ),
                  secondary: const Icon(Icons.notifications_active_outlined, color: AppColors.primaryTeal),
                  value: _notificationsEnabled,
                  activeThumbColor: AppColors.primaryTeal,
                  onChanged: (val) => setState(() => _notificationsEnabled = val),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Logout Button
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.getHeading(context),
              side: BorderSide(color: AppColors.getBorder(context), width: 1.2),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.radiusMd)),
            ),
            icon: const Icon(Icons.logout_rounded),
            label: const Text(
              'تسجيل الخروج من حساب الطبيب',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            onPressed: () => _confirmLogout(context),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: AppColors.getTextSecondary(context)),
          const SizedBox(width: 8),
          Text(
            '$title: ',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.getTextSecondary(context),
              height: 1.4,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: AppColors.getTextPrimary(context),
                height: 1.4,
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}
