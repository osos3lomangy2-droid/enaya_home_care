import 'package:flutter/material.dart';
import 'app_colors.dart';

/// نظام الطباعة الموحّد لتطبيق العالمية للرعاية المنزلية
/// يعتمد خط **Cairo** المضمّن محلياً فقط (أوزان 400 / 500 / 700)
/// مع سُلّم أحجام قياسي بسيط من 6 درجات لضمان الوضوح والتناسق على جميع الأجهزة.
class AppTypography {
  static const String fontFamilyCairo = 'Cairo';
  static const String fontFamilyTajawal = 'Cairo';

  /// اختصارات موحّدة (كلها تشير لخط Cairo المضمّن محلياً)
  static const String headingFont = fontFamilyCairo;
  static const String bodyFont = fontFamilyCairo;

  // ==========================================
  // السُلّم القياسي (6 درجات فقط: 22 / 18 / 15 / 14 / 13 / 12)
  // ==========================================
  /// 22 / Bold — عنوان الهيرو أو الرقم البارز
  static const TextStyle heading1 = TextStyle(
    fontFamily: fontFamilyCairo,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: AppColors.lightTextPrimary,
    height: 1.35,
  );

  /// 18 / Bold — عنوان الشاشة أو القسم الرئيسي
  static const TextStyle heading2 = TextStyle(
    fontFamily: fontFamilyCairo,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.lightTextPrimary,
    height: 1.35,
  );

  /// 15 / Bold — عنوان الكارت أو الخدمة
  static const TextStyle heading3 = TextStyle(
    fontFamily: fontFamilyCairo,
    fontSize: 15,
    fontWeight: FontWeight.w700,
    color: AppColors.lightTextPrimary,
    height: 1.35,
  );

  /// 14 / Medium — نص القراءة الأساسي والأزرار
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: fontFamilyCairo,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.lightTextPrimary,
    height: 1.45,
  );

  /// 13 / Regular — نص الشروحات والأوصاف الفرعية
  static const TextStyle bodyMedium = TextStyle(
    fontFamily: fontFamilyCairo,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.lightTextSecondary,
    height: 1.45,
  );

  /// 12 / Medium — الشارات والبيانات المساعدة (الحد الأدنى المطلق)
  static const TextStyle caption = TextStyle(
    fontFamily: fontFamilyCairo,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.lightTextSecondary,
    height: 1.35,
  );

  // ==========================================
  // دوال متوافقة ديناميكياً (تستخدم نفس الخط المحلي Cairo)
  // ==========================================
  static TextStyle heading1Dynamic({Color? color}) => heading1.copyWith(
        color: color ?? AppColors.lightTextPrimary,
      );

  static TextStyle heading2Dynamic({Color? color}) => heading2.copyWith(
        color: color ?? AppColors.lightTextPrimary,
      );

  static TextStyle heading3Dynamic({Color? color}) => heading3.copyWith(
        color: color ?? AppColors.lightTextPrimary,
      );

  static TextStyle bodyLargeDynamic({Color? color}) => bodyLarge.copyWith(
        color: color ?? AppColors.lightTextPrimary,
      );

  static TextStyle bodyMediumDynamic({Color? color}) => bodyMedium.copyWith(
        color: color ?? AppColors.lightTextSecondary,
      );

  static TextStyle captionDynamic({Color? color}) => caption.copyWith(
        color: color ?? AppColors.lightTextSecondary,
      );

  // ==========================================
  // دوال متكيفة مع الوضع الفاتح والداكن
  // ==========================================
  static TextStyle pageTitle(BuildContext context) => TextStyle(
        fontFamily: fontFamilyCairo,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppColors.getHeading(context),
        height: 1.35,
      );

  static TextStyle cardTitle(BuildContext context) => TextStyle(
        fontFamily: fontFamilyCairo,
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: AppColors.getHeading(context),
        height: 1.35,
      );

  static TextStyle serviceTitle(BuildContext context) => TextStyle(
        fontFamily: fontFamilyCairo,
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: AppColors.getTextPrimary(context),
        height: 1.35,
      );

  static TextStyle priceTag(BuildContext context, {Color? color}) => TextStyle(
        fontFamily: fontFamilyCairo,
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: color ?? AppColors.getHeading(context),
        height: 1.25,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static TextStyle itemTitle(BuildContext context) => TextStyle(
        fontFamily: fontFamilyCairo,
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: AppColors.getTextPrimary(context),
        height: 1.35,
      );

  static TextStyle itemSubtitle(BuildContext context) => TextStyle(
        fontFamily: fontFamilyCairo,
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: AppColors.getTextSecondary(context),
        height: 1.4,
      );

  static TextStyle bodyText(BuildContext context) => TextStyle(
        fontFamily: fontFamilyCairo,
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: AppColors.getTextPrimary(context),
        height: 1.5,
      );
}
