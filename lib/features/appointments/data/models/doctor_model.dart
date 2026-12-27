import '../../domain/entities/doctor_entity.dart';

class DoctorModel extends DoctorEntity {
  const DoctorModel({
    required super.id,
    required super.name,
    required super.specialization,
    required super.specializationLabel,
    required super.department,
    required super.phone,
    required super.consultationFee,
    required super.availableDays,
    required super.workHours,
  });

  factory DoctorModel.fromJson(Map<String, dynamic> json) {
    return DoctorModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      specialization: json['specialization'] ?? '',
      specializationLabel: json['specialization_label'] ?? '',
      department: json['department'] ?? '',
      phone: json['phone'] ?? '',
      consultationFee: (json['consultation_fee'] as num?)?.toDouble() ?? 0.0,
      availableDays: json['available_days'] ?? '',
      workHours: json['work_hours'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'specialization': specialization,
      'specialization_label': specializationLabel,
      'department': department,
      'phone': phone,
      'consultation_fee': consultationFee,
      'available_days': availableDays,
      'work_hours': workHours,
    };
  }
}
