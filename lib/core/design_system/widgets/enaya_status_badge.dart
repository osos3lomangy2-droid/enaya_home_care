import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../app_spacing.dart';
import '../app_typography.dart';

enum EnayaBadgeTone { success, warning, critical, info }

/// شارة حالة موحّدة (12/w700) متوافقة مع الوضع الداكن وألوان السلامة الطبية
class EnayaStatusBadge extends StatelessWidget {
  final String label;
  final EnayaBadgeTone tone;
  final IconData? icon;

  const EnayaStatusBadge({
    super.key,
    required this.label,
    this.tone = EnayaBadgeTone.info,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final (Color fg, Color bg) = switch (tone) {
      EnayaBadgeTone.success => (
          isDark ? AppColors.successGreenDark : AppColors.successGreen,
          isDark ? AppColors.successBgDark : AppColors.successBgLight,
        ),
      EnayaBadgeTone.warning => (
          isDark ? AppColors.warningAmberDark : AppColors.warningAmber,
          isDark ? AppColors.warningBgDark : AppColors.warningBgLight,
        ),
      EnayaBadgeTone.critical => (
          isDark ? AppColors.errorRedDark : AppColors.errorRed,
          isDark ? AppColors.errorBgDark : AppColors.errorBgLight,
        ),
      EnayaBadgeTone.info => (
          AppColors.getPrimary(context),
          AppColors.getSurfaceHigh(context),
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: fg,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
