import '../../domain/entities/clinical_alert_entity.dart';

class ClinicalAlertModel extends ClinicalAlertEntity {
  const ClinicalAlertModel({
    required super.id,
    required super.name,
    required super.patientId,
    required super.patientName,
    required super.patientMrn,
    required super.alertLevel,
    required super.alertLevelName,
    required super.triggerParameter,
    required super.triggerParameterName,
    required super.triggerValue,
    required super.thresholdValue,
    required super.attendingDoctorName,
    required super.assignedNurseName,
    required super.clinicalActionTaken,
    required super.responseTimeMinutes,
    required super.state,
    required super.stateName,
    required super.notes,
  });

  factory ClinicalAlertModel.fromJson(Map<String, dynamic> json) {
    return ClinicalAlertModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] ?? '').toString(),
      patientId: (json['patient_id'] as num?)?.toInt() ?? 101,
      patientName: (json['patient_name'] ?? 'عبدالرحمن الشهري').toString(),
      patientMrn: (json['patient_mrn'] ?? 'MRN-2026-9021').toString(),
      alertLevel: (json['alert_level'] ?? 'urgent').toString(),
      alertLevelName:
          (json['alert_level_name'] ?? 'عاجل - متابعة قريبة').toString(),
      triggerParameter:
          (json['trigger_parameter'] ?? 'oxygen_saturation').toString(),
      triggerParameterName: (json['trigger_parameter_name'] ??
              'تشبع الأكسجين في الدم (SpO2)')
          .toString(),
      triggerValue: (json['trigger_value'] ?? '88%').toString(),
      thresholdValue: (json['threshold_value'] ?? '95% - 100%').toString(),
      attendingDoctorName:
          (json['attending_doctor_name'] ?? 'د. فهد العتيبي').toString(),
      assignedNurseName:
          (json['assigned_nurse_name'] ?? 'سارة المنصور').toString(),
      clinicalActionTaken: (json['clinical_action_taken'] ?? '').toString(),
      responseTimeMinutes:
          (json['response_time_minutes'] as num?)?.toInt() ?? 12,
      state: (json['state'] ?? 'responding').toString(),
      stateName: (json['state_name'] ?? 'جاري التدخل السريري').toString(),
      notes: (json['notes'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'patient_id': patientId,
      'patient_name': patientName,
      'patient_mrn': patientMrn,
      'alert_level': alertLevel,
      'alert_level_name': alertLevelName,
      'trigger_parameter': triggerParameter,
      'trigger_parameter_name': triggerParameterName,
      'trigger_value': triggerValue,
      'threshold_value': thresholdValue,
      'attending_doctor_name': attendingDoctorName,
      'assigned_nurse_name': assignedNurseName,
      'clinical_action_taken': clinicalActionTaken,
      'response_time_minutes': responseTimeMinutes,
      'state': state,
      'state_name': stateName,
      'notes': notes,
    };
  }
}

