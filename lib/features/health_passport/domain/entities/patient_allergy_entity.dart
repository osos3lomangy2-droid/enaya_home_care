import 'package:equatable/equatable.dart';

enum AllergyType { drug, food, environmental, other }

enum AllergySeverity { mild, moderate, severe }

class PatientAllergyEntity extends Equatable {
  final int id;
  final String name;
  final AllergyType allergyType;
  final AllergySeverity severity;
  final String reaction;
  final String diagnosedDate;
  final String notes;

  const PatientAllergyEntity({
    required this.id,
    required this.name,
    required this.allergyType,
    required this.severity,
    required this.reaction,
    required this.diagnosedDate,
    required this.notes,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        allergyType,
        severity,
        reaction,
        diagnosedDate,
        notes,
      ];
}

