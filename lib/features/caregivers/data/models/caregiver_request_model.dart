import '../../domain/entities/caregiver_request_entity.dart';

class CaregiverRequestModel extends CaregiverRequestEntity {
  const CaregiverRequestModel({
    required super.id,
    required super.name,
    required super.patientId,
    required super.patientName,
    required super.patientMrn,
    required super.serviceType,
    required super.serviceTypeName,
    required super.shiftType,
    required super.shiftTypeName,
    required super.startDate,
    required super.endDate,
    required super.genderPreference,
    required super.genderPreferenceName,
    required super.assignedCaregiverName,
    required super.assignedCaregiverPhone,
    required super.specialRequirements,
    required super.totalCost,
    required super.state,
    required super.stateName,
    required super.notes,
  });

  factory CaregiverRequestModel.fromJson(Map<String, dynamic> json) {
    return CaregiverRequestModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] ?? '').toString(),
      patientId: (json['patient_id'] as num?)?.toInt() ?? 101,
      patientName: (json['patient_name'] ?? 'عبدالرحمن الشهري').toString(),
      patientMrn: (json['patient_mrn'] ?? 'MRN-2026-9021').toString(),
      serviceType: (json['service_type'] ?? 'companion').toString(),
      serviceTypeName:
          (json['service_type_name'] ?? 'جليس ومرافق شخصي للمسن').toString(),
      shiftType: (json['shift_type'] ?? 'day_12h').toString(),
      shiftTypeName:
          (json['shift_type_name'] ?? 'نوبة نهارية (12 ساعة)').toString(),
      startDate: (json['start_date'] ?? '').toString(),
      endDate: (json['end_date'] ?? '').toString(),
      genderPreference:
          (json['gender_preference'] ?? 'no_preference').toString(),
      genderPreferenceName:
          (json['gender_preference_name'] ?? 'لا يوجد تفضيل').toString(),
      assignedCaregiverName:
          (json['assigned_caregiver_name'] ?? 'أ. نورة القحطاني').toString(),
      assignedCaregiverPhone:
          (json['assigned_caregiver_phone'] ?? '+966509876543').toString(),
      specialRequirements: (json['special_requirements'] ?? '').toString(),
      totalCost: (json['total_cost'] as num?)?.toDouble() ?? 350.0,
      state: (json['state'] ?? 'confirmed').toString(),
      stateName:
          (json['state_name'] ?? 'تم تأكيد وحجز المرافق').toString(),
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
      'service_type': serviceType,
      'service_type_name': serviceTypeName,
      'shift_type': shiftType,
      'shift_type_name': shiftTypeName,
      'start_date': startDate,
      'end_date': endDate,
      'gender_preference': genderPreference,
      'gender_preference_name': genderPreferenceName,
      'assigned_caregiver_name': assignedCaregiverName,
      'assigned_caregiver_phone': assignedCaregiverPhone,
      'special_requirements': specialRequirements,
      'total_cost': totalCost,
      'state': state,
      'state_name': stateName,
      'notes': notes,
    };
  }
}

