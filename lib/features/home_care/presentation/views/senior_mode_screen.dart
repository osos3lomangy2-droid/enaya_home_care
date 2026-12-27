import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:enaya_home_care/core/config/app_config.dart';
import 'package:enaya_home_care/core/design_system/app_colors.dart';
import 'package:enaya_home_care/core/design_system/app_spacing.dart';
import 'package:enaya_home_care/features/home_care/presentation/views/home_care_booking_screen.dart';

/// Accessible Senior-Friendly Mode (وضع كبار السن المبسّط).
/// Large high-contrast Arabic typography, strict 3-color brand palette,
/// and 2 clear actions: Repeat Usual Home Visit & Call Care Coordinator.
class SeniorModeScreen extends StatelessWidget {
  final int patientId;
  final String patientName;
  final String patientPhone;
  final String patientMrn;

  const SeniorModeScreen({
    super.key,
    required this.patientId,
    required this.patientName,
    required this.patientPhone,
    required this.patientMrn,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.getBackground(context),
        appBar: AppBar(
          title: const Text(
            'الوضع المبسّط لكبار السن',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          backgroundColor: AppColors.getSurface(context),
          foregroundColor: AppColors.headingPetrol,
          elevation: 0.5,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.getSurface(context),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.primaryTeal.withValues(alpha: 0.35),
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'أهلاً بك، $patientName',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.headingPetrol,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'اختر الخدمة المطلوبة بضغطة واحدة واضحة — فريق العالمية للرعاية المنزلية بخدمتك في منزلك.',
                        style: TextStyle(
                          fontSize: 18,
                          height: 1.5,
                          color: AppColors.getTextSecondary(context),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                SizedBox(
                  height: 92,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => HomeCareBookingScreen(
                          patientId: patientId,
                          patientName: patientName,
                          patientPhone: patientPhone,
                          patientMrn: patientMrn,
                        ),
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryTeal,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    icon: const Icon(Icons.home_work_rounded, size: 32),
                    label: const Text(
                      'اطلب زيارتي المعتادة',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: 92,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final uri = Uri.parse('tel:${AppConfig.hospitalPhone}');
                      if (await canLaunchUrl(uri)) {
                        await launchUrl(uri);
                      } else if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('للاتصال بمنسق الرعاية المنزلية: ${AppConfig.hospitalPhone}'),
                            backgroundColor: AppColors.accentEmerald,
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentEmerald,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    icon: const Icon(Icons.phone_in_talk_rounded, size: 32),
                    label: const Text(
                      'اتصل بمنسق الرعاية',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: 68,
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.headingPetrol,
                      side: const BorderSide(color: AppColors.headingPetrol, width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    icon: const Icon(Icons.arrow_back_rounded, size: 24),
                    label: const Text(
                      'العودة للواجهة الكاملة',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
