import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/network/session_token_store.dart';
import '../../../../core/theme/app_settings_cubit.dart';
import '../../../auth/domain/entities/hospital_user_entity.dart';
import '../../../auth/domain/entities/patient_entity.dart';
import '../../../auth/presentation/screens/login_screen.dart';

class NavItemData {
  final String title;
  final IconData icon;
  final String? badgeText;

  const NavItemData({
    required this.title,
    required this.icon,
    this.badgeText,
  });
}

class SideNavBar extends StatelessWidget {
  final PatientEntity patient;
  final HospitalUserEntity? user;
  final int selectedIndex;
  final ValueChanged<int> onItemSelected;
  final bool isDrawer;

  const SideNavBar({
    super.key,
    required this.patient,
    this.user,
    required this.selectedIndex,
    required this.onItemSelected,
    this.isDrawer = false,
  });

  List<NavItemData> get navItems {
    if (user?.isDoctor == true) {
      return const [
        NavItemData(title: 'لوحة المتابعة', icon: Icons.dashboard_rounded),
        NavItemData(title: 'الزيارات المنزلية', icon: Icons.calendar_month_rounded),
        NavItemData(title: 'حسابي وبياناتي', icon: Icons.person_rounded),
      ];
    } else if (user?.isNurse == true) {
      return const [
        NavItemData(title: 'لوحة التمريض المنزلي', icon: Icons.dashboard_rounded),
        NavItemData(title: 'العلامات الحيوية', icon: Icons.favorite_rounded),
        NavItemData(title: 'حسابي والورديات', icon: Icons.person_rounded),
      ];
    } else if (user?.isPhysio == true) {
      return const [
        NavItemData(title: 'العلاج الطبيعي والتأهيل', icon: Icons.accessibility_new_rounded),
        NavItemData(title: 'حسابي وبياناتي', icon: Icons.person_rounded),
      ];
    } else if (user?.isCaregiver == true) {
      return const [
        NavItemData(title: 'ورديات المرافق المنزلي', icon: Icons.elderly_rounded),
        NavItemData(title: 'حسابي والورديات', icon: Icons.person_rounded),
      ];
    } else if (user?.isDriver == true) {
      return const [
        NavItemData(title: 'مهام نقل الطاقم', icon: Icons.directions_car_rounded),
        NavItemData(title: 'حسابي والمركبة', icon: Icons.person_rounded),
      ];
    } else {
      return [
        NavItemData(
          title: AppStrings.tabHome,
          icon: Icons.home_rounded,
        ),
        NavItemData(
          title: AppStrings.tabAppointments,
          icon: Icons.calendar_month_rounded,
        ),
        NavItemData(
          title: AppStrings.tabMyHealth,
          icon: Icons.medical_information_rounded,
        ),
        NavItemData(
          title: AppStrings.tabServices,
          icon: Icons.medical_services_rounded,
        ),
        NavItemData(
          title: AppStrings.tabMyAccount,
          icon: Icons.person_rounded,
        ),
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: isDrawer ? 280 : 270,
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        border: isDrawer
            ? null
            : BorderDirectional(
                end: BorderSide(color: AppColors.getBorder(context), width: 1),
              ),
        boxShadow: isDrawer
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(-4, 0),
                )
              ]
            : null,
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Hospital Brand Header
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.lg,
              ),
              child: Row(
                children: [
                  Image.asset(
                    'assets/images/enaya_icon.png',
                    height: 36,
                    width: 36,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.appName,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.getTextPrimary(context),
                          ),
                        ),
                        Text(
                          AppStrings.rehabSub,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.getPrimary(context),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Divider(height: 1, color: AppColors.getDivider(context)),

            // User Profile Mini-Card (Adaptive to Role)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.getPrimaryLight(context).withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  border: Border.all(
                    color: AppColors.primaryTeal.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: user?.isDoctor == true
                          ? AppColors.primaryTeal
                          : user?.isNurse == true
                              ? AppColors.accentEmerald
                              : AppColors.primaryDark,
                      child: Icon(
                        user?.isDoctor == true
                            ? Icons.medical_services_rounded
                            : user?.isNurse == true
                                ? Icons.local_hospital_rounded
                                : Icons.person_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.name.isNotEmpty == true ? user!.name : patient.name,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppColors.getTextPrimary(context),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Wrap(
                            spacing: 4,
                            runSpacing: 2,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryTeal.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  user?.role.label ?? 'مريض',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primaryTeal,
                                  ),
                                ),
                              ),
                              if (patient.bloodGroup.isNotEmpty && (user == null || user!.isPatient))
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 1,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.getPrimaryLight(context),
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                  child: Text(
                                    patient.bloodGroup,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.getPrimary(context),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Divider(height: 1, color: AppColors.getDivider(context)),

            // Navigation Items List
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.sm,
                ),
                itemCount: navItems.length,
                separatorBuilder: (_, _) => const SizedBox(height: 4),
                itemBuilder: (context, index) {
                  final item = navItems[index];
                  final isSelected = selectedIndex == index;

                  return Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        onItemSelected(index);
                        if (isDrawer) {
                          Navigator.pop(context);
                        }
                      },
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.md,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primaryTeal.withValues(alpha: 0.12)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                          border: isSelected
                              ? const Border(
                                  right: BorderSide(
                                    color: AppColors.primaryTeal,
                                    width: 3.5,
                                  ),
                                )
                              : null,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              item.icon,
                              size: 20,
                              color: isSelected
                                  ? AppColors.primaryTeal
                                  : AppColors.getTextSecondary(context),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Text(
                                item.title,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? AppColors.primaryTeal
                                      : AppColors.getTextPrimary(context),
                                ),
                              ),
                            ),
                            if (item.badgeText != null &&
                                patient.isAdmitted &&
                                index == 2)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.getPrimaryLight(context),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: AppColors.getBorder(context),
                                  ),
                                ),
                                child: Text(
                                  item.badgeText!,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.getPrimary(context),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            Divider(height: 1, color: AppColors.getDivider(context)),

            // Quick Mode & Language bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                decoration: BoxDecoration(
                  color: AppColors.getPrimaryLight(context).withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: BlocBuilder<AppSettingsCubit, AppSettingsState>(
                        builder: (context, settings) {
                          final isDark = settings.themeMode == ThemeMode.dark;
                          return FittedBox(
                            fit: BoxFit.scaleDown,
                            child: TextButton.icon(
                              onPressed: () => context.read<AppSettingsCubit>().toggleTheme(),
                              icon: Icon(
                                isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                                size: 15,
                                color: AppColors.primaryTeal,
                              ),
                              label: Text(
                                isDark ? AppStrings.themeLight : AppStrings.themeDark,
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primaryTeal),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    Container(height: 16, width: 1, color: AppColors.getBorder(context)),
                    Expanded(
                      child: BlocBuilder<AppSettingsCubit, AppSettingsState>(
                        builder: (context, settings) {
                          return FittedBox(
                            fit: BoxFit.scaleDown,
                            child: TextButton.icon(
                              onPressed: () => context.read<AppSettingsCubit>().toggleLanguage(),
                              icon: const Icon(Icons.language_rounded, size: 15, color: AppColors.primaryTeal),
                              label: Text(
                                settings.isArabic ? 'English' : 'عربي',
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primaryTeal),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Logout Action
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _showLogoutDialog(context),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm + 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.getPrimaryLight(context),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.logout_rounded,
                          size: 18,
                          color: AppColors.getHeading(context),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          AppStrings.logout,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.getHeading(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(AppStrings.logout),
        content: Text(AppStrings.logoutConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text(AppStrings.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryTeal,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(dialogCtx);
              await SessionTokenStore.clearSession();
              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            child: Text(AppStrings.logout),
          ),
        ],
      ),
    );
  }
}
