import '../../domain/entities/medical_consent_entity.dart';

class MedicalConsentModel extends MedicalConsentEntity {
  const MedicalConsentModel({
    required super.id,
    required super.name,
    required super.patientMrn,
    required super.consentType,
    required super.consentTitle,
    required super.consentBody,
    required super.explainingDoctorName,
    required super.guardianName,
    required super.guardianNationalId,
    required super.guardianRelation,
    required super.signedAt,
    required super.signatureRef,
    required super.state,
  });

  factory MedicalConsentModel.fromJson(Map<String, dynamic> json) {
    return MedicalConsentModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      patientMrn: json['patient_mrn']?.toString() ?? 'MRN-2026-9021',
      consentType: json['consent_type']?.toString() ?? 'pdpl_privacy',
      consentTitle: json['consent_title']?.toString() ?? '',
      consentBody: json['consent_body']?.toString() ?? '',
      explainingDoctorName: json['explaining_doctor_name']?.toString() ??
          'د. طارق المنصور - استشاري الرعاية المنزلية',
      guardianName: json['guardian_name']?.toString() ?? '',
      guardianNationalId: json['guardian_national_id']?.toString() ?? '',
      guardianRelation: json['guardian_relation']?.toString() ?? '',
      signedAt: json['signed_at']?.toString() ?? '',
      signatureRef: json['signature_ref']?.toString() ?? '',
      state: json['state']?.toString() ?? 'pending_signature',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'patient_mrn': patientMrn,
      'consent_type': consentType,
      'consent_title': consentTitle,
      'consent_body': consentBody,
      'explaining_doctor_name': explainingDoctorName,
      'guardian_name': guardianName,
      'guardian_national_id': guardianNationalId,
      'guardian_relation': guardianRelation,
      'signed_at': signedAt,
      'signature_ref': signatureRef,
      'state': state,
    };
  }
}

