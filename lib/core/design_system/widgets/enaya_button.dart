import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../app_spacing.dart';
import '../app_typography.dart';

/// أنماط أزرار العالمية للرعاية المنزلية المعتمدة
enum EnayaButtonVariant {
  primary,
  secondary,
  outlined,
  text,
}

/// زر العالمية للرعاية المنزلية الموحد المتوافق مع معايير إمكانية الوصول (WCAG AA)
/// - ارتفاع لا يقل عن 48dp لتسهيل اللمس لكبار السن
/// - ألوان متباينة ونصوص واضحة بخط Cairo الرسمي
/// - حالات تفاعلية (عادي، تحميل، معطّل) ودعم كامل للاتجاهين RTL و LTR
class EnayaButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final bool isOutlined;
  final EnayaButtonVariant variant;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final bool isFullWidth;
  final double? width;
  final double minHeight;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final String? semanticLabel;

  const EnayaButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.icon,
    this.isOutlined = false,
    this.variant = EnayaButtonVariant.primary,
    this.backgroundColor,
    this.foregroundColor,
    this.isFullWidth = false,
    this.width,
    this.minHeight = 48.0,
    this.padding,
    this.borderRadius = AppSpacing.radiusMd,
    this.semanticLabel,
  });

  /// زر ثانوي بخلفية مريحة هادئة
  const EnayaButton.secondary({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.isFullWidth = false,
    this.width,
    this.minHeight = 48.0,
    this.padding,
    this.borderRadius = AppSpacing.radiusMd,
    this.semanticLabel,
  })  : isOutlined = false,
        variant = EnayaButtonVariant.secondary;

  /// زر بإطار خارجي
  const EnayaButton.outlined({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.isFullWidth = false,
    this.width,
    this.minHeight = 48.0,
    this.padding,
    this.borderRadius = AppSpacing.radiusMd,
    this.semanticLabel,
  })  : isOutlined = true,
        variant = EnayaButtonVariant.outlined;

  /// زر نصي ناعم
  const EnayaButton.textButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.icon,
    this.foregroundColor,
    this.isFullWidth = false,
    this.width,
    this.minHeight = 48.0,
    this.padding,
    this.borderRadius = AppSpacing.radiusMd,
    this.semanticLabel,
  })  : isOutlined = false,
        backgroundColor = Colors.transparent,
        variant = EnayaButtonVariant.text;

  EnayaButtonVariant get _effectiveVariant {
    if (isOutlined) return EnayaButtonVariant.outlined;
    return variant;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final isEnabled = onPressed != null && !isLoading;

    Color bg;
    Color fg;
    BorderSide side = BorderSide.none;

    switch (_effectiveVariant) {
      case EnayaButtonVariant.primary:
        bg = backgroundColor ?? AppColors.primaryTeal;
        fg = foregroundColor ?? Colors.white;
        break;
      case EnayaButtonVariant.secondary:
        bg = backgroundColor ?? (isDark ? AppColors.primaryLightDark : AppColors.primaryLight);
        fg = foregroundColor ?? (isDark ? AppColors.darkStatusTeal : AppColors.primaryTeal);
        break;
      case EnayaButtonVariant.outlined:
        bg = backgroundColor ?? Colors.transparent;
        fg = foregroundColor ?? (isDark ? AppColors.darkStatusTeal : AppColors.primaryTeal);
        side = BorderSide(
          color: foregroundColor ?? (isDark ? AppColors.darkStatusTeal : AppColors.primaryTeal),
          width: 1.5,
        );
        break;
      case EnayaButtonVariant.text:
        bg = backgroundColor ?? Colors.transparent;
        fg = foregroundColor ?? (isDark ? AppColors.darkStatusTeal : AppColors.primaryTeal);
        break;
    }

    final buttonContent = _buildContent(context, fg, isEnabled);

    Widget button;
    if (_effectiveVariant == EnayaButtonVariant.text) {
      button = TextButton(
        onPressed: isEnabled ? onPressed : null,
        style: TextButton.styleFrom(
          foregroundColor: fg,
          disabledForegroundColor: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
          padding: padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          minimumSize: Size(isFullWidth ? double.infinity : (width ?? 64.0), minHeight),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
        child: buttonContent,
      );
    } else {
      button = ElevatedButton(
        onPressed: isEnabled ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          disabledBackgroundColor: isDark ? AppColors.darkSurfaceHigh : AppColors.lightSurfaceHigh,
          disabledForegroundColor: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
          elevation: 0,
          side: side,
          padding: padding ?? const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          minimumSize: Size(isFullWidth ? double.infinity : (width ?? 64.0), minHeight),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
        child: buttonContent,
      );
    }

    return Semantics(
      button: true,
      enabled: isEnabled,
      label: semanticLabel ?? text,
      child: isFullWidth ? SizedBox(width: double.infinity, child: button) : button,
    );
  }

  Widget _buildContent(BuildContext context, Color textColor, bool isEnabled) {
    final finalColor = isEnabled
        ? textColor
        : (AppColors.isDark(context)
            ? AppColors.darkTextMuted
            : AppColors.lightTextMuted);

    if (isLoading) {
      return SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(
          strokeWidth: 2.2,
          valueColor: AlwaysStoppedAnimation<Color>(finalColor),
        ),
      );
    }

    final textWidget = Text(
      text,
      textAlign: TextAlign.center,
      style: AppTypography.heading3Dynamic(color: finalColor).copyWith(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );

    if (icon != null) {
      return Row(
        mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: finalColor),
          const SizedBox(width: AppSpacing.sm),
          Flexible(child: textWidget),
        ],
      );
    }

    return textWidget;
  }
}
