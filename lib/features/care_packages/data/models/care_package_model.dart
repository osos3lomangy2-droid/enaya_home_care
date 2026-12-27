import '../../domain/entities/care_package_entity.dart';

class CarePackageModel extends CarePackageEntity {
  const CarePackageModel({
    required super.id,
    required super.name,
    required super.category,
    required super.categoryLabel,
    required super.totalSessions,
    required super.price,
    required super.discountPercentage,
    required super.validityDays,
    required super.description,
  });

  factory CarePackageModel.fromJson(Map<String, dynamic> json) {
    return CarePackageModel(
      id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}') ?? 0,
      name: (json['name'] ?? '').toString(),
      category: (json['category'] ?? 'physiotherapy').toString(),
      categoryLabel: (json['category_label'] ?? 'علاج طبيعي وتأهيل').toString(),
      totalSessions: json['total_sessions'] is int
          ? json['total_sessions'] as int
          : int.tryParse('${json['total_sessions']}') ?? 10,
      price: (json['price'] is num)
          ? (json['price'] as num).toDouble()
          : double.tryParse('${json['price']}') ?? 0.0,
      discountPercentage: (json['discount_percentage'] is num)
          ? (json['discount_percentage'] as num).toDouble()
          : double.tryParse('${json['discount_percentage']}') ?? 0.0,
      validityDays: json['validity_days'] is int
          ? json['validity_days'] as int
          : int.tryParse('${json['validity_days']}') ?? 90,
      description: (json['description'] ?? '').toString(),
    );
  }
}

