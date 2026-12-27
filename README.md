# تطبيق مستشفى عناية للمريض (Enaya Patient Mobile App)

تطبيق الهواتف الذكية الموجه لمرضى مستشفى عناية للرعاية الممتدة، مطور باستخدام إطار عمل **Flutter** ومعمارية **Clean Architecture** ونمط إدارة الحالة **BLoC / Cubit**، متوافق مع معايير النفاذية الدولية **WCAG 2.1 AA** ومتطلبات كبار السن.

---

## 1. الهيكل الداخلي للمشروع (Project Structure)

```
mobile_app/
├── lib/
│   ├── main.dart                          # نقطة الانطلاق وإعداد الـ Providers
│   ├── core/                              # النواة المشتركة (Shared Core)
│   │   ├── config/
│   │   │   └── app_config.dart            # إعدادات البيئات (Dev/Staging/Prod) وحماية Mock
│   │   ├── design_system/                 # رموز التصميم والواجهات المشتركة
│   │   │   ├── app_colors.dart            # ألوان الهوية والحالات بنسب تباين معتمدة
│   │   │   ├── app_typography.dart        # خط Cairo مع أحجام خاصة بكبار السن (16sp+)
│   │   │   ├── app_glass.dart             # مواصفات الزجاج والـ Fallback للأجهزة الضعيفة
│   │   │   ├── app_spacing.dart           # مقاييس الحشو والزوايا الدائرية
│   │   │   └── widgets/                   # المكونات المشتركة الأربعة:
│   │   │       ├── enaya_button.dart      # زر موحد بارتفاع لمس 48dp ومؤشر تحميل
│   │   │       ├── enaya_card.dart        # بطاقة قراءة صلبة 100% بإطار ناعم 1dp
│   │   │       ├── enaya_shimmer.dart     # وميض هيكلي انسيابي يدعم تقليل الحركة
│   │   │       ├── enaya_empty_state.dart # واجهة الحالة الفارغة المطمئنة للمريض
│   │   │       └── vital_badge.dart       # شارة المؤشرات الحيوية المرمزة ثلاثياً
│   │   ├── di/
│   │   │   └── injection_container.dart   # حقن الاعتماديات عبر GetIt
│   │   ├── localization/
│   │   │   └── app_strings.dart           # النصوص والترجمة بالاتجاهين RTL و LTR
│   │   ├── network/
│   │   │   └── api_endpoints.dart         # مسارات ونقاط اتصال خادم أودو
│   │   └── theme/
│   │       ├── app_theme.dart             # الثيم الفاتح والداكن
│   │       └── app_settings_cubit.dart    # إدارة المظهر واللغة
│   └── features/                          # الميزات المقسمة معمارياً (Clean Architecture)
│       ├── appointments/                  # المواعيد والحجز
│       ├── auth/                          # الدخول والتحقق
│       ├── dashboard/                     # التنقل السفلي والتابات الخمس
│       │   ├── presentation/
│       │   │   ├── screens/dashboard_screen.dart # شريط التنقل المكون من 5 تابات
│       │   │   └── views/
│       │   │       ├── overview_tab_view.dart    # التاب 0: الرئيسية
│       │   │       ├── my_health_tab_view.dart   # التاب 2: سجلي الطبي
│       │   │       ├── my_invoices_tab_view.dart # التاب 3: فواتيري
│       │   │       └── my_account_tab_view.dart  # التاب 4: حسابي
│       └── extended_care/                 # الرعاية الممتدة وحالة السرير والتنويم
│
└── test/                                  # حزمة الاختبارات الآلية
    ├── core/
    │   └── design_system/
    │       ├── design_tokens_test.dart    # فحص الألوان والتيبوغرافي ونسب التباين
    │       └── shared_components_test.dart# فحص الأزرار والكروت والوميض والحالة الفارغة
    ├── features/
    │   └── dashboard/
    │       └── phase1_navigation_test.dart# فحص الـ 5 تابات وشاشة 320dp وتكبير 1.5x
    └── screenshot_generator_test.dart     # توليد لقطات الشاشة الحية بدقة عالية
```

---

## 2. نظام إدارة البيئات (Environment Management)

يتحكم ملف `AppConfig` تلقائياً في البيئة النشطة:

```dart
// في وضع التطوير (Debug Mode):
AppConfig.currentEnvironment == AppEnvironment.dev
// الخادم: http://172.16.1.27:8069
// تفعيل البيانات النموذجية وتعبئة الجوال التجريبي للتجربة السريعة

// في وضع الإنتاج (Release / Production):
AppConfig.currentEnvironment == AppEnvironment.prod
// الخادم: https://api.enayahospital.sa (تشفير إلزامي HTTPS)
// إخفاء أي بيانات نموذجية تماماً لحماية خصوصية وسجلات المرضى
```

---

## 3. الاختبارات الآلية ومراقبة الجودة (Automated Testing)

يحتوي التطبيق على حزمة اختبارات شاملة لوظائف النفاذية والتنقل والمكونات المشتركة:

```bash
# تشغيل جميع الاختبارات
flutter test

# تشغيل اختبارات المكونات المشتركة والتصميم
flutter test test/core/design_system/

# تشغيل اختبارات التنقل والشاشات الصغيرة وتكبير الخط
flutter test test/features/dashboard/phase1_navigation_test.dart

# إعادة توليد لقطات الشاشة المحدثة في مجلد docs/screenshots/
flutter test test/screenshot_generator_test.dart
```

### مؤشرات النجاح الحالية:
* **`flutter analyze`:** صفر أخطاء وصفر تحذيرات (`No issues found!`).
* **`flutter test`:** **23 اختباراً ناجحاً 100%**.
* **اختبار الشاشات الصغيرة:** تم اختبار شاشة عرض **320dp** بارتفاع **568dp** وتكبير خط **1.5x** والتأكد من خلوها التام من أي تجاوزات أفقية أو رأسية.

---

## 4. المكونات المشتركة المعتمدة (Core Design Components)

1. **`EnayaButton`:**
   - مساحة لمس لا تقل عن 48dp عمودياً.
   - 4 أنماط (`primary`, `secondary`, `outlined`, `textButton`).
   - مؤشر تحميل مدمج، دعم معايير النفاذية (`Semantics`).
2. **`EnayaCard`:**
   - أسطح صلبة 100% غير شفافة لجميع كروت القراءة.
   - إطار ناعم 1dp، زوايا 16dp، وتموج محمي ومقصوص.
3. **`EnayaShimmer`:**
   - وميض هيكلي انسيابي ذاتي التوليد، يدعم إيقاف الحركة تلقائياً لمرضى الـ Reduce Motion.
4. **`EnayaEmptyState`:**
   - واجهة مريحة ومطمئنة عند خلو القوائم مع زر إجراء اختياري.
