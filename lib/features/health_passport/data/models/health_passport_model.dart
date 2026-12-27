import '../../domain/entities/health_passport_entity.dart';
import 'patient_allergy_model.dart';

class HealthPassportModel extends HealthPassportEntity {
  const HealthPassportModel({
    required super.patientId,
    required super.patientName,
    required super.patientMrn,
    required super.nationalId,
    required super.birthDate,
    required super.bloodGroup,
    required super.emergencyContact,
    required super.qrVerificationCode,
    required super.chronicConditions,
    required super.allergies,
    required super.activeMedications,
    required super.latestVitals,
    required super.approvedVaccinations,
    required super.downloadUrl,
  });

  factory HealthPassportModel.fromJson(Map<String, dynamic> json) {
    final rawVitals = (json['latest_vitals'] as Map<String, dynamic>?) ?? {};
    return HealthPassportModel(
      patientId: (json['patient_id'] as num?)?.toInt() ?? 101,
      patientName: (json['patient_name'] ?? 'عبدالرحمن الشهري').toString(),
      patientMrn: (json['patient_mrn'] ?? 'MRN-2026-9021').toString(),
      nationalId: (json['national_id'] ?? '1084529310').toString(),
      birthDate: (json['birth_date'] ?? '1964-05-18').toString(),
      bloodGroup: (json['blood_group'] ?? 'A+').toString(),
      emergencyContact: (json['emergency_contact'] ?? '').toString(),
      qrVerificationCode:
          (json['qr_verification_code'] ?? 'ENAYA-HP-MRN-2026-9021-2026')
              .toString(),
      chronicConditions: (json['chronic_conditions'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      allergies: (json['allergies'] as List<dynamic>? ?? [])
          .map((e) => PatientAllergyModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      activeMedications: (json['active_medications'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      latestVitals: rawVitals.map((k, v) => MapEntry(k, v.toString())),
      approvedVaccinations:
          (json['approved_vaccinations'] as List<dynamic>? ?? [])
              .map((e) => e.toString())
              .toList(),
      downloadUrl: (json['download_url'] ?? '').toString(),
    );
  }
}

