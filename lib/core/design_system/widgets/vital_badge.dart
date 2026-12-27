import 'package:flutter/material.dart';
import '../../localization/app_strings.dart';
import '../app_colors.dart';
import '../app_spacing.dart';

/// كبسولة الحالة السريرية ثلاثية التمييز (Triple-Encoded Badge)
/// تطابق معايير WCAG 1.4.1 (عدم الاعتماد على اللون منفرداً) بدمج: اللون + الأيقونة + النص
class VitalBadge extends StatelessWidget {
  final String status;
  final String? customLabel;
  final bool showIcon;

  const VitalBadge({
    super.key,
    required this.status,
    this.customLabel,
    this.showIcon = true,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = AppColors.getStatusColor(context, status);
    final bgColor = AppColors.getVitalBg(context, status);

    String label = customLabel ?? AppStrings.statusStable;
    IconData iconData = Icons.check_circle_outline_rounded;

    switch (status.toLowerCase()) {
      case 'critical':
      case 'cancelled':
        iconData = Icons.error_outline_rounded;
        label = customLabel ??
            (status == 'cancelled'
                ? AppStrings.statusCancelled
                : AppStrings.statusCritical);
        break;
      case 'warning':
      case 'in_consultation':
        iconData = Icons.info_outline_rounded;
        label = customLabel ?? AppStrings.statusWarning;
        break;
      case 'confirmed':
      case 'admitted':
        iconData = Icons.verified_outlined;
        label = customLabel ??
            (status == 'confirmed'
                ? AppStrings.statusConfirmed
                : AppStrings.statusAdmitted);
        break;
      case 'normal':
      case 'done':
      default:
        iconData = Icons.check_circle_outline_rounded;
        label = customLabel ?? AppStrings.statusStable;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 2,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: textColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showIcon) ...[
            Icon(iconData, size: 13, color: textColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
