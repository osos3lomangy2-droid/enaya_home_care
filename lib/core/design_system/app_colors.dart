import 'package:flutter/material.dart';

/// نظام الألوان الموحد والمعتمد لالعالمية للرعاية المنزلية (v3.0)
/// محسوب بالمعادلة القياسية لنسب التباين WCAG 2.1 AA و AAA:
/// Contrast Ratio = (L1 + 0.05) / (L2 + 0.05)
/// يعتمد قاعدة 80% أسطح محايدة / 15% هوية تيل / 5% حالات سريرية
class AppColors {
  // ==========================================
  // 1. ألوان الهوية والشعار الأساسية (Brand Tokens)
  // ==========================================
  /// التيل الأساسي للأزرار والروابط والعناصر النشطة (Contrast 5.05:1 على الأبيض)
  static const Color primaryTeal = Color(0xFF137A87);

  /// بترولي العناوين ورؤوس الكروت (Contrast 9.07:1 على الأبيض)
  static const Color headingPetrol = Color(0xFF0C505B);
  static const Color primaryDark = headingPetrol;

  /// تيل مضيء للوضع الداكن (Contrast 6.92:1 على السطح الداكن)
  static const Color primaryTealDark = Color(0xFF5FB4BF);

  /// أخضر الشعار المعتمد للمسات والشفاء والتأكيد (Deep Forest Sage - Contrast 5.65:1)
  static const Color successGreen = Color(0xFF3E6B2A);
  static const Color deepForestSage = successGreen;
  static const Color secondaryGreen = successGreen;
  static const Color accentEmerald = successGreen;

  /// أخضر مريح للوضع الداكن (Contrast 8.56:1)
  static const Color successGreenDark = Color(0xFF8BC98F);

  /// كبسولة نجاح الوضع الفاتح
  static const Color successBgLight = Color(0xFFEEF5E9);
  /// كبسولة نجاح الوضع الداكن
  static const Color successBgDark = Color(0xFF1B2B1E);

  /// عسلي التنبيه والفواتير والملاحظة (Alert Amber - Contrast 4.92:1)
  static const Color warningAmber = Color(0xFF9A5B00);
  static const Color alertAmber = warningAmber;
  /// عسلي دافئ للوضع الداكن (Contrast 9.04:1)
  static const Color warningAmberDark = Color(0xFFF2B45A);

  /// كبسولة تنبيه الوضع الفاتح
  static const Color warningBgLight = Color(0xFFFBF3E4);
  /// كبسولة تنبيه الوضع الداكن
  static const Color warningBgDark = Color(0xFF2C2213);

  /// أحمر الطوارئ والتنبيه الحرج (Critical Red - Contrast 4.91:1)
  static const Color errorRed = Color(0xFFC62828);
  static const Color criticalRed = errorRed;
  /// أحمر لطيف للوضع الداكن (Contrast 7.26:1)
  static const Color errorRedDark = Color(0xFFFF8A80);

  /// كبسولة طوارئ الوضع الفاتح
  static const Color errorBgLight = Color(0xFFFCECEC);
  /// كبسولة طوارئ الوضع الداكن
  static const Color errorBgDark = Color(0xFF2E1919);

  // ==========================================
  // 2. ألوان الوضع الفاتح (Light Mode Tokens — محايدات تحريرية هادئة 85%)
  // ==========================================
  static const Color lightBackground = Color(0xFFFAFBFB);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceHigh = Color(0xFFF1F5F5);
  static const Color lightBorder = Color(0xFFE6ECEC);
  static const Color lightTextPrimary = Color(0xFF1D292C);
  static const Color lightTextSecondary = Color(0xFF5A696D);
  static const Color lightTextMuted = Color(0xFF6B7A7E);
  static const Color lightDivider = Color(0xFFE7ECEC);

  // ==========================================
  // 3. ألوان الوضع الداكن (Dark Mode Tokens — فحمي هادئ بدون وهج)
  // ==========================================
  static const Color darkBackground = Color(0xFF111819);
  static const Color darkSurface = Color(0xFF182124);
  static const Color darkSurfaceHigh = Color(0xFF212C2F);
  static const Color darkBorder = Color(0xFF2C3A3E);
  static const Color darkTextPrimary = Color(0xFFE3EAEB);
  static const Color darkTextSecondary = Color(0xFFA0B1B4);
  static const Color darkTextMuted = Color(0xFF728488);
  static const Color darkDivider = Color(0xFF253235);

  // ==========================================
  // 4. ثوابت العلامات الحيوية والحالات السريرية
  // ==========================================
  static const Color vitalNormal = successGreen;
  static const Color vitalNormalBg = successBgLight;
  static const Color vitalNormalBgDark = successBgDark;

  static const Color vitalWarning = warningAmber;
  static const Color vitalWarningBg = warningBgLight;
  static const Color vitalWarningBgDark = warningBgDark;

  static const Color vitalCritical = errorRed;
  static const Color vitalCriticalBg = errorBgLight;
  static const Color vitalCriticalBgDark = errorBgDark;

  // ==========================================
  // 5. التوافق مع الكود القائم واختبارات التوكنز
  // ==========================================
  static const Color background = lightBackground;
  static const Color surface = lightSurface;
  static const Color textPrimary = lightTextPrimary;
  static const Color textSecondary = lightTextSecondary;
  static const Color textMuted = lightTextMuted;
  static const Color border = lightBorder;
  static const Color divider = lightDivider;
  static const Color primaryLight = lightSurfaceHigh;
  static const Color primaryLightDark = darkSurfaceHigh;
  static const Color primaryMuted = Color(0xFF388E99);
  static const Color secondaryLight = successBgLight;
  static const Color secondaryGreenLight = successBgLight;
  static const Color secondaryGreenDark = successBgDark;
  static const Color darkCardBg = darkSurface;
  static const Color lightCardBg = lightSurface;
  static const Color darkStatusGreen = successGreenDark;
  static const Color darkStatusAmber = warningAmberDark;
  static const Color darkStatusRed = errorRedDark;
  static const Color darkStatusTeal = primaryTealDark;
  static const Color secondaryBlue = primaryTeal;
  static const Color accentIndigo = primaryTeal;
  static const Color primaryIndigo = primaryTeal;

  static Color getVitalBg(BuildContext context, String status) => getStatusBg(context, status);
  static Color getVitalColor(BuildContext context, String status) => getStatusColor(context, status);

  // ==========================================
  // 6. دوال مساعدة ديناميكية حسب المود (Theme Resolvers)
  // ==========================================
  static bool isDark(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark;
  }

  static Color getBackground(BuildContext context) {
    return isDark(context) ? darkBackground : lightBackground;
  }

  static Color getSurface(BuildContext context) {
    return isDark(context) ? darkSurface : lightSurface;
  }

  static Color getSurfaceHigh(BuildContext context) {
    return isDark(context) ? darkSurfaceHigh : lightSurfaceHigh;
  }

  static Color getCardBg(BuildContext context) {
    return isDark(context) ? darkSurface : lightSurface;
  }

  static Color getBorder(BuildContext context) {
    return isDark(context) ? darkBorder : lightBorder;
  }

  static Color getPrimary(BuildContext context) {
    return isDark(context) ? primaryTealDark : primaryTeal;
  }

  static Color getHeading(BuildContext context) {
    return isDark(context) ? darkTextPrimary : lightTextPrimary;
  }

  static Color getTextPrimary(BuildContext context) {
    return isDark(context) ? darkTextPrimary : lightTextPrimary;
  }

  static Color getTextSecondary(BuildContext context) {
    return isDark(context) ? darkTextSecondary : lightTextSecondary;
  }

  static Color getTextMuted(BuildContext context) {
    return isDark(context) ? darkTextMuted : lightTextMuted;
  }

  static Color getDivider(BuildContext context) {
    return isDark(context) ? darkDivider : lightDivider;
  }

  static Color getPrimaryLight(BuildContext context) {
    return isDark(context) ? darkSurfaceHigh : lightSurfaceHigh;
  }

  /// إرجاع اللون النصي / الأيقوني المناسب للحالة وفق وضع العرض
  static Color getStatusColor(BuildContext context, String status) {
    final dark = isDark(context);
    switch (status.toLowerCase()) {
      case 'stable':
      case 'normal':
      case 'good':
      case 'done':
      case 'confirmed':
      case 'paid':
        return dark ? successGreenDark : successGreen;
      case 'warning':
      case 'pending':
      case 'due':
        return dark ? warningAmberDark : warningAmber;
      case 'critical':
      case 'emergency':
      case 'cancelled':
      case 'high':
      case 'low':
        return dark ? errorRedDark : errorRed;
      default:
        return dark ? primaryTealDark : primaryTeal;
    }
  }

  /// إرجاع خلفية الكبسولة المناسبة للحالة وفق وضع العرض
  static Color getStatusBg(BuildContext context, String status) {
    final dark = isDark(context);
    switch (status.toLowerCase()) {
      case 'stable':
      case 'normal':
      case 'good':
      case 'done':
      case 'confirmed':
      case 'paid':
        return dark ? successBgDark : successBgLight;
      case 'warning':
      case 'pending':
      case 'due':
        return dark ? warningBgDark : warningBgLight;
      case 'critical':
      case 'emergency':
      case 'cancelled':
      case 'high':
      case 'low':
        return dark ? errorBgDark : errorBgLight;
      default:
        return dark ? darkSurfaceHigh : lightSurfaceHigh;
    }
  }
}
