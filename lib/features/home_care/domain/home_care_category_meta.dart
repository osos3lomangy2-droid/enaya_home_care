import 'package:flutter/material.dart';
import 'models/home_care_service_model.dart';

/// Single Source of Truth for Home Care service category metadata.
/// Replaces duplicated `categoryLabels`, `_iconForCategory`, and ordering maps across screens.
class HomeCareCategoryMeta {
  final String key;
  final String labelAr;
  final String labelEn;
  final IconData icon;
  final int sortOrder;
  final HomeCareCategory localCategory;

  const HomeCareCategoryMeta({
    required this.key,
    required this.labelAr,
    required this.labelEn,
    required this.icon,
    required this.sortOrder,
    required this.localCategory,
  });

  static const List<HomeCareCategoryMeta> all = [
    HomeCareCategoryMeta(
      key: 'nursing',
      labelAr: 'التمريض المنزلي',
      labelEn: 'Home Nursing',
      icon: Icons.healing_rounded,
      sortOrder: 0,
      localCategory: HomeCareCategory.nursing,
    ),
    HomeCareCategoryMeta(
      key: 'doctor',
      labelAr: 'طبيب منزلي',
      labelEn: 'Home Doctor',
      icon: Icons.medical_information_rounded,
      sortOrder: 1,
      localCategory: HomeCareCategory.nursing,
    ),
    HomeCareCategoryMeta(
      key: 'physio',
      labelAr: 'العلاج الطبيعي',
      labelEn: 'Physiotherapy',
      icon: Icons.accessibility_new_rounded,
      sortOrder: 2,
      localCategory: HomeCareCategory.physiotherapy,
    ),
    HomeCareCategoryMeta(
      key: 'lab',
      labelAr: 'التحاليل المنزلية',
      labelEn: 'Home Lab',
      icon: Icons.biotech_rounded,
      sortOrder: 3,
      localCategory: HomeCareCategory.labSampling,
    ),
    HomeCareCategoryMeta(
      key: 'radiology',
      labelAr: 'الأشعة المنزلية',
      labelEn: 'Home Radiology',
      icon: Icons.sensors_rounded,
      sortOrder: 4,
      localCategory: HomeCareCategory.nursing,
    ),
    HomeCareCategoryMeta(
      key: 'vaccination',
      labelAr: 'التطعيمات المنزلية',
      labelEn: 'Vaccinations',
      icon: Icons.vaccines_rounded,
      sortOrder: 5,
      localCategory: HomeCareCategory.nursing,
    ),
    HomeCareCategoryMeta(
      key: 'iv_therapy',
      labelAr: 'الفيتامينات الوريدية',
      labelEn: 'IV Vitamins',
      icon: Icons.water_drop_rounded,
      sortOrder: 6,
      localCategory: HomeCareCategory.nursing,
    ),
    HomeCareCategoryMeta(
      key: 'caregiver',
      labelAr: 'المرافق الصحي',
      labelEn: 'Caregiver',
      icon: Icons.elderly_rounded,
      sortOrder: 7,
      localCategory: HomeCareCategory.elderlyCare,
    ),
  ];

  static final Map<String, HomeCareCategoryMeta> _byKey = {
    for (final m in all) m.key: m,
  };

  static HomeCareCategoryMeta of(String key) {
    return _byKey[key] ??
        HomeCareCategoryMeta(
          key: key,
          labelAr: key,
          labelEn: key,
          icon: Icons.medical_services_rounded,
          sortOrder: 99,
          localCategory: HomeCareCategory.nursing,
        );
  }

  static String label(String key, {bool isArabic = true}) {
    final m = of(key);
    return isArabic ? m.labelAr : m.labelEn;
  }

  static IconData iconFor(String key) => of(key).icon;

  static int orderOf(String key) => of(key).sortOrder;
}
