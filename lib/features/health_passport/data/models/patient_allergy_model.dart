import '../../domain/entities/patient_allergy_entity.dart';

class PatientAllergyModel extends PatientAllergyEntity {
  const PatientAllergyModel({
    required super.id,
    required super.name,
    required super.allergyType,
    required super.severity,
    required super.reaction,
    required super.diagnosedDate,
    required super.notes,
  });

  factory PatientAllergyModel.fromJson(Map<String, dynamic> json) {
    return PatientAllergyModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] ?? '').toString(),
      allergyType: _parseType((json['allergy_type'] ?? 'drug').toString()),
      severity: _parseSeverity((json['severity'] ?? 'moderate').toString()),
      reaction: (json['reaction'] ?? '').toString(),
      diagnosedDate: (json['diagnosed_date'] ?? '').toString(),
      notes: (json['notes'] ?? '').toString(),
    );
  }

  static AllergyType _parseType(String raw) {
    switch (raw) {
      case 'food':
        return AllergyType.food;
      case 'environmental':
        return AllergyType.environmental;
      case 'other':
        return AllergyType.other;
      default:
        return AllergyType.drug;
    }
  }

  static AllergySeverity _parseSeverity(String raw) {
    switch (raw) {
      case 'severe':
        return AllergySeverity.severe;
      case 'mild':
        return AllergySeverity.mild;
      default:
        return AllergySeverity.moderate;
    }
  }
}

