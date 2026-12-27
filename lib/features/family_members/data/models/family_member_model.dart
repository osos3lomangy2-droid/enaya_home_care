import '../../domain/entities/family_member_entity.dart';

class FamilyMemberModel extends FamilyMemberEntity {
  const FamilyMemberModel({
    required super.id,
    required super.name,
    required super.patientId,
    required super.patientMrn,
    required super.relationship,
    required super.relationshipLabel,
    required super.nationalIdIqama,
    required super.gender,
    required super.genderLabel,
    required super.birthDate,
    required super.bloodType,
    required super.chronicConditions,
    super.isActive,
  });

  factory FamilyMemberModel.fromJson(Map<String, dynamic> json) {
    final rawRel = (json['relationship'] ?? 'other').toString().toLowerCase();
    final relationship = switch (rawRel) {
      'father' => FamilyRelationship.father,
      'mother' => FamilyRelationship.mother,
      'spouse' => FamilyRelationship.spouse,
      'son' => FamilyRelationship.son,
      'daughter' => FamilyRelationship.daughter,
      'sibling' => FamilyRelationship.sibling,
      _ => FamilyRelationship.other,
    };

    final defaultRelLabel = switch (relationship) {
      FamilyRelationship.father => 'والد',
      FamilyRelationship.mother => 'والدة',
      FamilyRelationship.spouse => 'زوجة',
      FamilyRelationship.son => 'ابن',
      FamilyRelationship.daughter => 'ابنة',
      FamilyRelationship.sibling => 'أخ / أخت',
      FamilyRelationship.other => 'تابع',
    };

    final gender = (json['gender'] ?? 'male').toString().toLowerCase();
    final defaultGenderLabel = gender == 'female' ? 'أنثى' : 'ذكر';

    return FamilyMemberModel(
      id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}') ?? 0,
      name: (json['name'] ?? '').toString(),
      patientId: json['patient_id'] is int
          ? json['patient_id'] as int
          : int.tryParse('${json['patient_id']}') ?? 101,
      patientMrn: (json['patient_mrn'] ?? 'MRN-2026-9021').toString(),
      relationship: relationship,
      relationshipLabel: (json['relationship_label'] ?? defaultRelLabel).toString(),
      nationalIdIqama: (json['national_id_iqama'] ?? '').toString(),
      gender: gender,
      genderLabel: (json['gender_label'] ?? defaultGenderLabel).toString(),
      birthDate: (json['birth_date'] ?? '').toString(),
      bloodType: (json['blood_type'] ?? '').toString(),
      chronicConditions: (json['chronic_conditions'] ?? '').toString(),
      isActive: json['is_active'] != false,
    );
  }
}

