import 'package:equatable/equatable.dart';

enum FamilyRelationship { father, mother, spouse, son, daughter, sibling, other }

class FamilyMemberEntity extends Equatable {
  final int id;
  final String name;
  final int patientId;
  final String patientMrn;
  final FamilyRelationship relationship;
  final String relationshipLabel;
  final String nationalIdIqama;
  final String gender;
  final String genderLabel;
  final String birthDate;
  final String bloodType;
  final String chronicConditions;
  final bool isActive;

  const FamilyMemberEntity({
    required this.id,
    required this.name,
    required this.patientId,
    required this.patientMrn,
    required this.relationship,
    required this.relationshipLabel,
    required this.nationalIdIqama,
    required this.gender,
    required this.genderLabel,
    required this.birthDate,
    required this.bloodType,
    required this.chronicConditions,
    this.isActive = true,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        patientId,
        patientMrn,
        relationship,
        relationshipLabel,
        nationalIdIqama,
        gender,
        genderLabel,
        birthDate,
        bloodType,
        chronicConditions,
        isActive,
      ];
}

