import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../app_spacing.dart';
import '../app_typography.dart';
import 'enaya_loaders.dart';

/// شاشة حالات موحّدة (تحميل / فراغ / خطأ) بدون نصوص تقنية أو بيانات مضلّلة
class EnayaStateView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool isLoading;
  final bool useBrandLoader;

  const EnayaStateView({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.isLoading = false,
    this.useBrandLoader = false,
  });

  const EnayaStateView.loading({
    super.key,
    this.useBrandLoader = false,
    this.message,
  })  : icon = Icons.hourglass_top_rounded,
        title = 'جاري التحميل...',
        actionLabel = null,
        onAction = null,
        isLoading = true;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      if (useBrandLoader) {
        return EnayaBrandLoader(message: message ?? 'جاري التحديث...');
      }
      return const EnayaSkeletonList();
    }

    final secondary = AppColors.getTextSecondary(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.getSurfaceHigh(context),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 28, color: secondary),
            ),
            const SizedBox(height: AppSpacing.smd),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTypography.cardTitle(context),
            ),
            if (message != null && message!.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: AppTypography.bodyMedium.copyWith(color: secondary),
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.md),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryTeal,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  minimumSize: const Size(168, 48),
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                ),
                onPressed: onAction,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(
                  actionLabel!,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
