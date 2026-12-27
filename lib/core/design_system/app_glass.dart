import 'dart:ui';
import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_spacing.dart';

/// نظام ومحددات الجلاس (Glassmorphism Tokens) لالعالمية للرعاية المنزلية
/// يُستخدم حصراً في: شريط التنقل السفلي، بطاقة الترحيب، كبسولة المساعد، والـ AppBar عند التمرير
/// مع حظر وضعه تحت كروت القراءة السريرية أو أزرار الإجراء الأساسية مباشرة
class AppGlass {
  /// معامل الضبابية المعياري (Blur Sigma: 18px)
  static const double blurSigma = 18.0;

  /// لون السطح الزجاجي في الوضع الفاتح
  static Color lightGlassSurface = Colors.white.withValues(alpha: 0.82);

  /// لون السطح الزجاجي في الوضع الداكن
  static Color darkGlassSurface = AppColors.darkSurface.withValues(alpha: 0.85);

  /// لون الحد الزجاجي الفاتح
  static Color lightGlassBorder = Colors.white.withValues(alpha: 0.25);

  /// لون الحد الزجاجي الداكن
  static Color darkGlassBorder = Colors.white.withValues(alpha: 0.12);

  /// البديل الصلب 100% في الوضع الفاتح (Fallback عند تقليل الشفافية)
  static const Color lightSolidFallback = Colors.white;

  /// البديل الصلب 100% في الوضع الداكن (Fallback عند تقليل الشفافية)
  static const Color darkSolidFallback = AppColors.darkSurface;

  /// إرجاع لون السطح الزجاجي حسب المظهر
  static Color getSurface(BuildContext context, {bool forceSolid = false}) {
    if (forceSolid) {
      return AppColors.isDark(context) ? darkSolidFallback : lightSolidFallback;
    }
    return AppColors.isDark(context) ? darkGlassSurface : lightGlassSurface;
  }

  /// إرجاع لون الحد الزجاجي
  static Color getBorder(BuildContext context) {
    return AppColors.isDark(context) ? darkGlassBorder : lightGlassBorder;
  }

  /// تصميم صندوق زجاجي قياسي (BoxDecoration)
  static BoxDecoration boxDecoration(
    BuildContext context, {
    double radius = AppSpacing.radiusLg,
    bool forceSolid = false,
  }) {
    final isDark = AppColors.isDark(context);
    return BoxDecoration(
      color: getSurface(context, forceSolid: forceSolid),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: getBorder(context), width: 1.2),
      boxShadow: [
        BoxShadow(
          color: isDark
              ? Colors.black.withValues(alpha: 0.3)
              : Colors.black.withValues(alpha: 0.06),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  /// ويدجت تغليف زجاجي قياسي مع تفعيل RepaintBoundary و BackdropFilter و Fallback
  static Widget container({
    required BuildContext context,
    required Widget child,
    double radius = AppSpacing.radiusLg,
    EdgeInsetsGeometry? padding,
    bool forceSolid = false,
  }) {
    // التحقق من تفعيل ميزة إمكانية الوصول: تقليل الشفافية
    final reduceTransparency = MediaQuery.maybeOf(context)?.accessibleNavigation ?? false;
    final useSolid = forceSolid || reduceTransparency;

    final content = Container(
      padding: padding ?? const EdgeInsets.all(AppSpacing.md),
      decoration: boxDecoration(context, radius: radius, forceSolid: useSolid),
      child: child,
    );

    if (useSolid) {
      return RepaintBoundary(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: content,
        ),
      );
    }

    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: content,
        ),
      ),
    );
  }
}

