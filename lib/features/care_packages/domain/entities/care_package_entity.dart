import 'package:equatable/equatable.dart';

class CarePackageEntity extends Equatable {
  final int id;
  final String name;
  final String category;
  final String categoryLabel;
  final int totalSessions;
  final double price;
  final double discountPercentage;
  final int validityDays;
  final String description;

  const CarePackageEntity({
    required this.id,
    required this.name,
    required this.category,
    required this.categoryLabel,
    required this.totalSessions,
    required this.price,
    required this.discountPercentage,
    required this.validityDays,
    required this.description,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        category,
        categoryLabel,
        totalSessions,
        price,
        discountPercentage,
        validityDays,
        description,
      ];
}

