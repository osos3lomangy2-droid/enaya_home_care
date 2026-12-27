import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../app_spacing.dart';
import '../app_typography.dart';

/// صف قياسي مسطّح لعرض خدمة أو سجل أو خيار بنفس الارتفاع والتباين في كل الشاشات
class EnayaListRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String? trailingValue;
  final String? trailingLabel;
  final VoidCallback? onTap;

  const EnayaListRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailingValue,
    this.trailingLabel,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final heading = AppColors.getHeading(context);
    final primary = AppColors.getPrimary(context);
    final secondary = AppColors.getTextSecondary(context);

    return Material(
      color: AppColors.getSurface(context),
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.smd),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(color: AppColors.getBorder(context)),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.getSurfaceHigh(context),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Icon(icon, color: heading, size: 22),
              ),
              const SizedBox(width: AppSpacing.smd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.itemTitle(context),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: AppTypography.itemSubtitle(context),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              if (trailingValue != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      trailingValue!,
                      style: AppTypography.priceTag(context),
                    ),
                    if (trailingLabel != null)
                      Text(
                        trailingLabel!,
                        style: AppTypography.caption.copyWith(
                          color: primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                )
              else
                Icon(Icons.chevron_right_rounded, color: secondary),
            ],
          ),
        ),
      ),
    );
  }
}
