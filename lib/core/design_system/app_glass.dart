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

  /// تصميم صندوق زجاجي قياسي (BoxDecoration) مع لمعة زجاجية راقية
  static BoxDecoration boxDecoration(
    BuildContext context, {
    double radius = AppSpacing.radiusLg,
    bool forceSolid = false,
  }) {
    final isDark = AppColors.isDark(context);
    return BoxDecoration(
      color: forceSolid ? getSurface(context, forceSolid: true) : null,
      gradient: forceSolid
          ? null
          : LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: isDark
                  ? [
                      AppColors.darkSurface.withValues(alpha: 0.86),
                      AppColors.darkSurface.withValues(alpha: 0.72),
                    ]
                  : [
                      Colors.white.withValues(alpha: 0.88),
                      Colors.white.withValues(alpha: 0.74),
                    ],
            ),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: isDark
            ? Colors.white.withValues(alpha: 0.14)
            : Colors.white.withValues(alpha: 0.72),
        width: 1.2,
      ),
      boxShadow: [
        BoxShadow(
          color: isDark
              ? Colors.black.withValues(alpha: 0.34)
              : AppColors.headingPetrol.withValues(alpha: 0.08),
          blurRadius: 20,
          spreadRadius: 0,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }

  /// بطاقة هيرو زجاجية فاخرة بتدرج هوية العالمية (Deep Petrol -> Primary Teal)
  static Widget heroCard({
    required BuildContext context,
    required Widget child,
    double radius = AppSpacing.radiusLg,
    EdgeInsetsGeometry? padding,
  }) {
    final isDark = AppColors.isDark(context);
    return RepaintBoundary(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: isDark
                ? const [Color(0xFF0A3D46), Color(0xFF105A66)]
                : const [AppColors.headingPetrol, AppColors.primaryTeal],
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: isDark ? 0.16 : 0.24),
            width: 1.1,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.headingPetrol.withValues(alpha: isDark ? 0.38 : 0.20),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Stack(
            children: [
              // لمعة زجاجية ناعمة في الزاوية العلوية
              PositionedDirectional(
                top: -36,
                end: -28,
                child: IgnorePointer(
                  child: Container(
                    width: 132,
                    height: 132,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.white.withValues(alpha: 0.18),
                          Colors.white.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: padding ?? const EdgeInsets.all(AppSpacing.mlg),
                child: child,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// كبسولة زجاجية شفافة للشرائح والأزرار العلوية فوق الهيرو
  static BoxDecoration glassPillDecoration({
    bool onDarkHero = false,
    required BuildContext context,
  }) {
    final isDark = AppColors.isDark(context);
    if (onDarkHero) {
      return BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.28),
          width: 1.0,
        ),
      );
    }
    return BoxDecoration(
      color: isDark
          ? AppColors.darkSurface.withValues(alpha: 0.80)
          : Colors.white.withValues(alpha: 0.85),
      borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
      border: Border.all(
        color: isDark
            ? Colors.white.withValues(alpha: 0.14)
            : AppColors.headingPetrol.withValues(alpha: 0.12),
        width: 1.0,
      ),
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

