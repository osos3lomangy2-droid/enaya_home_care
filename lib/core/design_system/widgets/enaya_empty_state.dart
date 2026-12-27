import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../app_spacing.dart';
import '../app_typography.dart';
import 'enaya_button.dart';

/// مكوّن عرض الحالة الفارغة الموحد لالعالمية للرعاية المنزلية (Empty State)
/// - يطمئن المريض بوضوح عند عدم وجود مواعيد أو فواتير أو سجلات
/// - يدعم أيقونة توضيحية بارزة، عنوانًا وصفيًا واضحًا، وزر إجراء اختياري
/// - مصمم خصيصاً للتوافق مع كبار السن وشاشات الموبايل الصغيرة ومستويات تكبير الخط
class EnayaEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData? actionIcon;
  final Color? iconColor;
  final Color? iconBackgroundColor;
  final Widget? customAction;
  final EdgeInsetsGeometry padding;

  const EnayaEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.actionIcon,
    this.iconColor,
    this.iconBackgroundColor,
    this.customAction,
    this.padding = const EdgeInsets.all(AppSpacing.xl),
  });

  /// حالة خطأ الشبكة مع زر إعادة المحاولة التلقائي الموحد
  factory EnayaEmptyState.networkError({
    Key? key,
    String? title,
    String? message,
    required VoidCallback onRetry,
    String retryLabel = 'إعادة المحاولة',
    EdgeInsetsGeometry padding = const EdgeInsets.all(AppSpacing.xl),
  }) {
    return EnayaEmptyState(
      key: key,
      icon: Icons.wifi_off_rounded,
      title: title ?? 'تعذر الاتصال بالخادم',
      message: message ?? 'يرجى التحقق من اتصالك بالإنترنت والمحاولة مجدداً.',
      actionLabel: retryLabel,
      actionIcon: Icons.refresh_rounded,
      onAction: onRetry,
      padding: padding,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    final effectiveIconColor = iconColor ??
        (isDark ? AppColors.darkStatusTeal : AppColors.primaryTeal);
    final effectiveBgColor = iconBackgroundColor ??
        (isDark ? AppColors.primaryLightDark : AppColors.primaryLight);

    return Semantics(
      container: true,
      label: '$title. ${message ?? ''}',
      child: Center(
        child: SingleChildScrollView(
          padding: padding,
          physics: const BouncingScrollPhysics(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: effectiveBgColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 40,
                  color: effectiveIconColor,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTypography.heading3Dynamic(
                  color: AppColors.getTextPrimary(context),
                ).copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (message != null && message!.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: Text(
                    message!,
                    textAlign: TextAlign.center,
                    style: AppTypography.bodyMediumDynamic(
                      color: AppColors.getTextSecondary(context),
                    ).copyWith(
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
              if (customAction != null) ...[
                const SizedBox(height: AppSpacing.lg),
                customAction!,
              ] else if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: AppSpacing.lg),
                EnayaButton(
                  text: actionLabel!,
                  icon: actionIcon,
                  onPressed: onAction,
                  minHeight: 48,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
