import 'package:equatable/equatable.dart';
import 'patient_allergy_entity.dart';

class HealthPassportEntity extends Equatable {
  final int patientId;
  final String patientName;
  final String patientMrn;
  final String nationalId;
  final String birthDate;
  final String bloodGroup;
  final String emergencyContact;
  final String qrVerificationCode;
  final List<String> chronicConditions;
  final List<PatientAllergyEntity> allergies;
  final List<String> activeMedications;
  final Map<String, String> latestVitals;
  final List<String> approvedVaccinations;
  final String downloadUrl;

  const HealthPassportEntity({
    required this.patientId,
    required this.patientName,
    required this.patientMrn,
    required this.nationalId,
    required this.birthDate,
    required this.bloodGroup,
    required this.emergencyContact,
    required this.qrVerificationCode,
    required this.chronicConditions,
    required this.allergies,
    required this.activeMedications,
    required this.latestVitals,
    required this.approvedVaccinations,
    required this.downloadUrl,
  });

  @override
  List<Object?> get props => [
        patientId,
        patientName,
        patientMrn,
        nationalId,
        birthDate,
        bloodGroup,
        emergencyContact,
        qrVerificationCode,
        chronicConditions,
        allergies,
        activeMedications,
        latestVitals,
        approvedVaccinations,
        downloadUrl,
      ];
}

