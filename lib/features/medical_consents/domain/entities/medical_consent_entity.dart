import 'package:equatable/equatable.dart';

class MedicalConsentEntity extends Equatable {
  final int id;
  final String name;
  final String patientMrn;
  final String consentType;
  final String consentTitle;
  final String consentBody;
  final String explainingDoctorName;
  final String guardianName;
  final String guardianNationalId;
  final String guardianRelation;
  final String signedAt;
  final String signatureRef;
  final String state;

  const MedicalConsentEntity({
    required this.id,
    required this.name,
    required this.patientMrn,
    required this.consentType,
    required this.consentTitle,
    required this.consentBody,
    required this.explainingDoctorName,
    required this.guardianName,
    required this.guardianNationalId,
    required this.guardianRelation,
    required this.signedAt,
    required this.signatureRef,
    required this.state,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        patientMrn,
        consentType,
        consentTitle,
        consentBody,
        explainingDoctorName,
        guardianName,
        guardianNationalId,
        guardianRelation,
        signedAt,
        signatureRef,
        state,
      ];
}

