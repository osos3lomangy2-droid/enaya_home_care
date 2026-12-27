import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/design_system/app_colors.dart';
import '../../../../core/design_system/app_spacing.dart';
import '../../../../core/design_system/app_typography.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_settings_cubit.dart';
import '../../../auth/domain/entities/patient_entity.dart';
import '../../../auth/presentation/screens/login_screen.dart';
import '../../../appointments/presentation/screens/book_appointment_screen.dart';
import '../../../appointments/presentation/screens/appointments_screen.dart';
import '../../../home_care/presentation/views/home_care_booking_screen.dart';

class HomeScreen extends StatelessWidget {
  final PatientEntity patient;

  const HomeScreen({super.key, required this.patient});

  @override
  Widget build(BuildContext context) {
    return _HomeView(patient: patient);
  }
}

class _HomeView extends StatelessWidget {
  final PatientEntity patient;

  const _HomeView({required this.patient});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/enaya_icon.png',
              height: 26,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              AppStrings.appName,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
        actions: [
          // Theme Toggle
          BlocBuilder<AppSettingsCubit, AppSettingsState>(
            builder: (context, settings) {
              final isDark = settings.themeMode == ThemeMode.dark;
              return IconButton(
                icon: Icon(
                  isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                  color: Colors.white,
                ),
                tooltip: isDark ? AppStrings.themeLight : AppStrings.themeDark,
                onPressed: () => context.read<AppSettingsCubit>().toggleTheme(),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: AppStrings.logout,
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {},
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: AppSpacing.paddingPage,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Patient Profile Card
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.headingPetrol,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              patient.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              '${AppStrings.medicalFile}${patient.mrn}',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white24,
                            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                          ),
                          child: Text(
                            patient.bloodGroup.isNotEmpty
                                ? patient.bloodGroup
                                : '${AppStrings.bloodGroupLabel}--',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      '${AppStrings.phone}${patient.phone} | ${AppStrings.age}${patient.age > 0 ? patient.age : "--"}${AppStrings.years}',
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              Text(AppStrings.quickServices, style: AppTypography.heading3),
              const SizedBox(height: AppSpacing.sm),

              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: AppSpacing.md,
                mainAxisSpacing: AppSpacing.md,
                childAspectRatio: 1.05,
                children: [
                  _buildServiceCard(
                    context,
                    title: AppStrings.bookConsultation,
                    subtitle: AppStrings.bookConsultationSub,
                    icon: Icons.calendar_month_rounded,
                    color: AppColors.primaryTeal,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              BookAppointmentScreen(patient: patient),
                        ),
                      );
                    },
                  ),
                  _buildServiceCard(
                    context,
                    title: AppStrings.myPrescriptions,
                    subtitle: AppStrings.myPrescriptionsSub,
                    icon: Icons.medical_services_rounded,
                    color: AppColors.primaryTeal,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              AppointmentsScreen(patient: patient),
                        ),
                      );
                    },
                  ),
                  _buildServiceCard(
                    context,
                    title: 'طلب زيارة منزلية',
                    subtitle: 'تمريض، علاج طبيعي، مرافق، طبيب',
                    icon: Icons.home_work_rounded,
                    color: AppColors.secondaryGreen,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => HomeCareBookingScreen(
                            patientId: patient.id,
                            patientName: patient.name,
                            patientPhone: patient.phone,
                            patientMrn: patient.mrn,
                          ),
                        ),
                      );
                    },
                  ),
                  _buildServiceCard(
                    context,
                    title: AppStrings.customerService,
                    subtitle: AppStrings.customerServiceSub,
                    icon: Icons.headset_mic_rounded,
                    color: AppColors.primaryTeal,
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          backgroundColor: AppColors.getSurface(context),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          title: Text(
                            AppStrings.customerServiceDialogTitle,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.getHeading(context),
                            ),
                          ),
                          content: Text(
                            AppStrings.customerServiceDialogBody,
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.getTextSecondary(context),
                            ),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text(AppStrings.close),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildServiceCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 0,
      color: AppColors.getCardBg(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        side: BorderSide(color: AppColors.getBorder(context)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.getTextSecondary(context),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
