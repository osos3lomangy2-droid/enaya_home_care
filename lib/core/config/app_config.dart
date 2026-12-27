import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../design_system/app_colors.dart';

/// بيئات التشغيل للتطبيق
enum AppEnvironment {
  dev,
  staging,
  prod,
}

/// إعدادات وروابط وتكوينات التطبيق المركزية
/// تدير بيئات التشغيل، خوادم الربط، وأرقام التواصل الرسمية
class AppConfig {
  static const String _envDefine = String.fromEnvironment('ENV', defaultValue: '');
  static const String _baseUrlDefine = String.fromEnvironment('BASE_URL', defaultValue: '');

  /// بيئة التشغيل الحالية (ENV=dev|staging|prod، والافتراضي dev في Debug و prod في Release)
  static AppEnvironment get environment {
    switch (_envDefine.toLowerCase()) {
      case 'prod':
        return AppEnvironment.prod;
      case 'staging':
        return AppEnvironment.staging;
      case 'dev':
        return AppEnvironment.dev;
      default:
        return kDebugMode ? AppEnvironment.dev : AppEnvironment.prod;
    }
  }

  /// هل التطبيق يعمل في وضع التطوير
  static bool get isDev => environment == AppEnvironment.dev;

  /// هل تم تمرير BASE_URL عبر --dart-define
  static bool get hasBaseUrlDefine => _baseUrlDefine.isNotEmpty;

  // ==========================================
  // إعدادات خوادم أودو والربط الشبكي
  // ==========================================
  /// عنوان خادم التطوير على محاكي أندرويد (Android Emulator -> Host :8079)
  static const String androidEmulatorBaseUrl = 'http://10.0.2.2:8079';

  /// عنوان خادم التطوير الداخلي المستقل للعالمية للرعاية المنزلية (Port 8079)
  static const String devBaseUrl = 'http://127.0.0.1:8079';

  /// العنوان الافتراضي الذكي لبيئة التطوير حسب المنصة
  static String get defaultDevBaseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return androidEmulatorBaseUrl;
    }
    return devBaseUrl;
  }

  /// عنوان خادم الإنتاج الإلزامي بـ HTTPS
  static const String prodBaseUrl = 'https://api.alalameyahomecare.sa';

  /// العنوان النشط وفق بيئة التشغيل أو BASE_URL
  static String get baseUrl {
    if (_baseUrlDefine.isNotEmpty) {
      return _baseUrlDefine;
    }
    switch (environment) {
      case AppEnvironment.prod:
        return prodBaseUrl;
      case AppEnvironment.staging:
        return 'https://staging-api.alalameyahomecare.sa';
      case AppEnvironment.dev:
        return defaultDevBaseUrl;
    }
  }

  // ==========================================
  // بيانات التواصل المركزية
  // ==========================================
  /// رقم الطوارئ الطبي المركزي (الهلال الأحمر)
  static const String emergencyNumber = '997';

  /// الرقم الموحد لخدمة عملاء العالمية للرعاية المنزلية
  static const String hospitalPhone = '920000000';

  /// رقم الواتساب الرسمي لخدمة المرضى (مع رمز الدولة بدون +)
  static const String hospitalWhatsapp = '966500000000';

  /// البريد الإلكتروني للدعم وخدمات المرضى
  static const String hospitalEmail = 'care@alalameyahomecare.sa';

  /// الموقع الإلكتروني الرسمي
  static const String hospitalWebsite = 'https://alalameyahomecare.sa';

  /// إجراء مكالمة هاتفية مع تأكيد أمني
  static Future<void> makePhoneCall({
    required BuildContext context,
    required String phoneNumber,
    required String contactTitle,
  }) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.getSurface(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actionsOverflowButtonSpacing: 8,
        actionsOverflowDirection: VerticalDirection.down,
        title: Row(
          children: [
            Icon(Icons.phone_in_talk_rounded, color: AppColors.getPrimary(context)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                contactTitle,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.getHeading(context),
                ),
              ),
            ),
          ],
        ),
        content: Text(
          'هل ترغب في الاتصال بالرقم ($phoneNumber) الآن؟',
          style: TextStyle(
            fontSize: 14,
            color: AppColors.getTextSecondary(context),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'إلغاء',
              style: TextStyle(color: AppColors.getTextSecondary(context)),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryTeal,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('اتصال'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final uri = Uri.parse('tel:$phoneNumber');
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('تعذر فتح تطبيق الاتصال للرقم: $phoneNumber')),
          );
        }
      }
    }
  }

  /// إجراء اتصال طوارئ فوري مع نافذة تأكيد بارزة باللون الأحمر
  static Future<void> triggerEmergencyCall(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.getSurface(context),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actionsOverflowButtonSpacing: 8,
        actionsOverflowDirection: VerticalDirection.down,
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: AppColors.primaryTeal),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'تأكيد الاتصال بالطوارئ',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryTeal,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          'هل أنت متأكد من رغبتك في الاتصال الفوري برقم الهلال الأحمر والطوارئ ($emergencyNumber)؟',
          style: TextStyle(
            fontSize: 14,
            height: 1.4,
            color: AppColors.getTextSecondary(context),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'إلغاء',
              style: TextStyle(color: AppColors.getTextSecondary(context)),
            ),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryTeal,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
            icon: const Icon(Icons.phone_rounded, size: 18),
            label: const Text(
              'اتصال الآن ($emergencyNumber)',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            onPressed: () => Navigator.pop(ctx, true),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final uri = Uri.parse('tel:$emergencyNumber');
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تعذر تشغيل تطبيق الهاتف للاتصال بالطوارئ.')),
          );
        }
      }
    }
  }

  /// فتح محادثة واتساب الرسمية
  static Future<void> openWhatsApp(BuildContext context) async {
    final uri = Uri.parse('https://wa.me/$hospitalWhatsapp');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر فتح تطبيق واتساب.')),
        );
      }
    }
  }
}
