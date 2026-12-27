import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../app_spacing.dart';

/// بطاقة العالمية للرعاية المنزلية الموحدة للقراءة وعرض البيانات
/// - تعتمد على خلفية صلبة غير شفافة بنسبة 100% لضمان أعلى مستويات التباين والقراءة
/// - إطار ناعم بسماكة 1dp وزوايا دائرية مريحة 16dp
/// - تدعم التفاعل اللمسي (onTap) مع تأثير التموج المحدود بالزوايا
class EnayaCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? backgroundColor;
  final Color? borderColor;
  final double borderWidth;
  final double borderRadius;
  final double elevation;
  final Clip clipBehavior;
  final String? semanticLabel;

  const EnayaCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding,
    this.margin,
    this.backgroundColor,
    this.borderColor,
    this.borderWidth = 1.0,
    this.borderRadius = AppSpacing.radiusLg,
    this.elevation = 0.0,
    this.clipBehavior = Clip.antiAlias,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveBg = backgroundColor ?? AppColors.getCardBg(context);
    final effectiveBorder = borderColor ?? AppColors.getBorder(context);
    final radius = BorderRadius.circular(borderRadius);

    Widget content = Padding(
      padding: padding ?? AppSpacing.paddingCard,
      child: child,
    );

    if (onTap != null) {
      content = InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: content,
      );
    }

    final isDark = AppColors.isDark(context);

    final cardWidget = Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  spreadRadius: 0,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Material(
        color: effectiveBg,
        elevation: elevation,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: borderWidth > 0
              ? BorderSide(color: effectiveBorder, width: borderWidth)
              : BorderSide.none,
        ),
        clipBehavior: clipBehavior,
        child: content,
      ),
    );

    if (semanticLabel != null) {
      return Semantics(
        label: semanticLabel,
        button: onTap != null,
        child: cardWidget,
      );
    }

    return cardWidget;
  }
}
