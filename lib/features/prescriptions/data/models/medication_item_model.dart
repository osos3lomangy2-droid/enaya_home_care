import '../../domain/entities/medication_item_entity.dart';

class MedicationItemModel extends MedicationItemEntity {
  const MedicationItemModel({
    required super.id,
    required super.medicationName,
    required super.dosage,
    required super.frequency,
    required super.route,
    required super.routeLabel,
    required super.durationDays,
    required super.instructions,
    required super.isDispensed,
    required super.refillAllowed,
    required super.refillsRemaining,
  });

  factory MedicationItemModel.fromJson(Map<String, dynamic> json) {
    final rawRoute = (json['route'] ?? 'oral').toString().toLowerCase();
    final route = switch (rawRoute) {
      'injection' => MedicationRoute.injection,
      'topical' => MedicationRoute.topical,
      'inhalation' => MedicationRoute.inhalation,
      _ => MedicationRoute.oral,
    };

    final defaultRouteLabel = switch (route) {
      MedicationRoute.oral => 'فموي',
      MedicationRoute.injection => 'حقن',
      MedicationRoute.topical => 'موضعي',
      MedicationRoute.inhalation => 'استنشاق',
    };

    return MedicationItemModel(
      id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}') ?? 0,
      medicationName: (json['medication_name'] ?? '').toString(),
      dosage: (json['dosage'] ?? '').toString(),
      frequency: (json['frequency'] ?? '').toString(),
      route: route,
      routeLabel: (json['route_label'] ?? defaultRouteLabel).toString(),
      durationDays: json['duration_days'] is int
          ? json['duration_days'] as int
          : int.tryParse('${json['duration_days']}') ?? 30,
      instructions: (json['instructions'] ?? '').toString(),
      isDispensed: json['is_dispensed'] == true,
      refillAllowed: json['refill_allowed'] == true,
      refillsRemaining: json['refills_remaining'] is int
          ? json['refills_remaining'] as int
          : int.tryParse('${json['refills_remaining']}') ?? 0,
    );
  }
}

