import 'package:equatable/equatable.dart';

enum MedicationRoute { oral, injection, topical, inhalation }

class MedicationItemEntity extends Equatable {
  final int id;
  final String medicationName;
  final String dosage;
  final String frequency;
  final MedicationRoute route;
  final String routeLabel;
  final int durationDays;
  final String instructions;
  final bool isDispensed;
  final bool refillAllowed;
  final int refillsRemaining;

  const MedicationItemEntity({
    required this.id,
    required this.medicationName,
    required this.dosage,
    required this.frequency,
    required this.route,
    required this.routeLabel,
    required this.durationDays,
    required this.instructions,
    required this.isDispensed,
    required this.refillAllowed,
    required this.refillsRemaining,
  });

  MedicationItemEntity copyWith({
    int? refillsRemaining,
    bool? isDispensed,
  }) {
    return MedicationItemEntity(
      id: id,
      medicationName: medicationName,
      dosage: dosage,
      frequency: frequency,
      route: route,
      routeLabel: routeLabel,
      durationDays: durationDays,
      instructions: instructions,
      isDispensed: isDispensed ?? this.isDispensed,
      refillAllowed: refillAllowed,
      refillsRemaining: refillsRemaining ?? this.refillsRemaining,
    );
  }

  @override
  List<Object?> get props => [
        id,
        medicationName,
        dosage,
        frequency,
        route,
        routeLabel,
        durationDays,
        instructions,
        isDispensed,
        refillAllowed,
        refillsRemaining,
      ];
}

