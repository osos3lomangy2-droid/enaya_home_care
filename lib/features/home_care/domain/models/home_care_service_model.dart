import 'package:flutter/material.dart';

enum HomeCareCategory {
  nursing,
  physiotherapy,
  elderlyCare,
  labSampling,
  postSurgical,
}

class HomeCareService {
  final String id;
  final String title;
  final String description;
  final double price;
  final HomeCareCategory category;
  final String durationText;
  final IconData icon;
  final List<String> includedFeatures;
  final bool isPackage;
  final int sessionCount;

  const HomeCareService({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.category,
    required this.durationText,
    required this.icon,
    required this.includedFeatures,
    this.isPackage = false,
    this.sessionCount = 1,
  });

  factory HomeCareService.fromJson(Map<String, dynamic> json) {
    HomeCareCategory cat;
    final catStr = json['category']?.toString().toLowerCase();
    switch (catStr) {
      case 'physiotherapy':
        cat = HomeCareCategory.physiotherapy;
        break;
      case 'elderly_care':
      case 'elderlycare':
        cat = HomeCareCategory.elderlyCare;
        break;
      case 'lab_sampling':
      case 'labsampling':
        cat = HomeCareCategory.labSampling;
        break;
      case 'post_surgical':
      case 'postsurgical':
        cat = HomeCareCategory.postSurgical;
        break;
      case 'nursing':
      default:
        cat = HomeCareCategory.nursing;
        break;
    }

    IconData icon;
    switch (cat) {
      case HomeCareCategory.physiotherapy:
        icon = Icons.accessibility_new_rounded;
        break;
      case HomeCareCategory.elderlyCare:
        icon = Icons.elderly_rounded;
        break;
      case HomeCareCategory.labSampling:
        icon = Icons.biotech_rounded;
        break;
      case HomeCareCategory.postSurgical:
      case HomeCareCategory.nursing:
        icon = Icons.medical_services_rounded;
        break;
    }

    final priceVal = json['price'];
    final price = priceVal is num ? priceVal.toDouble() : 180.0;
    final title = json['title']?.toString() ?? json['name']?.toString() ?? '';
    final isPkg = catStr == 'package' || title.contains('باقة');

    return HomeCareService(
      id: json['id']?.toString() ?? json['code']?.toString() ?? 'HCS-01',
      title: title,
      description: json['description']?.toString() ?? '',
      price: price,
      category: cat,
      durationText: json['duration']?.toString() ?? '45 - 60 دقيقة',
      icon: icon,
      isPackage: isPkg,
      sessionCount: isPkg ? 6 : 1,
      includedFeatures: const [
        'خدمة طبية وتمريضية معتمدة من العالمية للرعاية المنزلية',
        'متابعة فورية للعلامات الحيوية وتوثيقها في ملف المريض',
        'طاقم مرخص من الهيئة السعودية للتخصصات الصحية',
      ],
    );
  }

  static const List<HomeCareService> defaultServices = [
    HomeCareService(
      id: 'JED-NRS-001',
      title: 'زيارة ممرضة منزلية',
      description: 'زيارة تمريض منزلي تشمل قياس العلامات الحيوية، الحقن، المحاليل، أو تغيير الضمادات.',
      price: 250.0,
      category: HomeCareCategory.nursing,
      durationText: '45 دقيقة',
      icon: Icons.medical_services_rounded,
      includedFeatures: [
        'ممارس تمريض مرخّص من الهيئة السعودية للتخصصات الصحية',
        'توثيق العلامات الحيوية والملاحظات في ملف المريض',
        'السعر قبل الضريبة (0% للمواطن / 15% للمقيم)',
      ],
    ),
    HomeCareService(
      id: 'JED-PHY-002',
      title: 'جلسة علاج طبيعي كبار بالمنزل',
      description: 'جلسة تأهيل حركي وعلاج طبيعي بالمنزل للحالات الحركية وما بعد الجراحة والجلطات.',
      price: 300.0,
      category: HomeCareCategory.physiotherapy,
      durationText: '45 دقيقة',
      icon: Icons.accessibility_new_rounded,
      includedFeatures: [
        'أخصائي/ة علاج طبيعي مرخّص من الهيئة السعودية للتخصصات الصحية',
        'مدة الجلسة المعتمدة: 45 دقيقة',
        'خاضعة لسياسة الإلغاء والتأجيل قبل 24 ساعة (حد أقصى مرتين)',
      ],
    ),
    HomeCareService(
      id: 'JED-DOC-001',
      title: 'كشفية منزلية طبيب عام',
      description: 'زيارة طبيب عام للمنزل للفحص الطبي والتقييم ووضع خطة المتابعة المنزلية.',
      price: 300.0,
      category: HomeCareCategory.nursing,
      durationText: '45 دقيقة',
      icon: Icons.medical_information_rounded,
      includedFeatures: [
        'فحص طبي متكامل في راحة المنزل',
        'تقرير وخطة متابعة إلكترونية في ملف المريض',
        'السعر قبل الضريبة (0% للمواطن / 15% للمقيم)',
      ],
    ),
    HomeCareService(
      id: 'JED-LAB-001',
      title: 'زيارة منزلية لسحب عينات التحاليل المخبرية',
      description: 'حضور ممارس لسحب عينات التحاليل من المنزل ونقلها مبردةً للمختبر المعتمد (لا تشمل تكلفة التحاليل).',
      price: 150.0,
      category: HomeCareCategory.labSampling,
      durationText: '30 دقيقة',
      icon: Icons.biotech_rounded,
      includedFeatures: [
        'سحب العينات بأدوات معقمة ونقل مبرد (2°–8° مئوية)',
        'نتائج التحاليل عبر التطبيق فور صدورها',
        'السعر للزيارة والسحب فقط ولا يشمل قيمة التحاليل',
      ],
    ),
    HomeCareService(
      id: 'JED-PKG-PHY-ADT-06',
      title: '6 جلسات علاج طبيعي كبار بالمنزل',
      description: 'باقة اشتراك علاج طبيعي بالمنزل (6 جلسات × 45 دقيقة) صالحة لمدة 45 يوماً.',
      price: 1500.0,
      category: HomeCareCategory.physiotherapy,
      durationText: '6 جلسات (45 دقيقة للجلسة)',
      icon: Icons.card_membership_rounded,
      isPackage: true,
      sessionCount: 6,
      includedFeatures: [
        '6 جلسات علاج طبيعي منزلية (45 دقيقة لكل جلسة)',
        'أخصائي ثابت قدر الإمكان مع جدول توقيع إلكتروني',
        'تُطبّق شروط عقد العلاج الطبيعي عند الاشتراك',
      ],
    ),
  ];
}
