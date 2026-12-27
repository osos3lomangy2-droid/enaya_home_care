import '../../domain/entities/patient_entity.dart';

class PatientModel extends PatientEntity {
  const PatientModel({
    required super.id,
    required super.mrn,
    required super.name,
    required super.phone,
    required super.gender,
    required super.age,
    required super.bloodGroup,
    required super.isAdmitted,
    required super.bedName,
  });

  factory PatientModel.fromJson(Map<String, dynamic> json) {
    return PatientModel(
      id: json['id'] ?? 0,
      mrn: json['mrn'] ?? '',
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      gender: json['gender'] ?? 'male',
      age: json['age'] ?? 0,
      bloodGroup: json['blood_group'] ?? '',
      isAdmitted: json['is_admitted'] ?? false,
      bedName: json['bed_name'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'mrn': mrn,
      'name': name,
      'phone': phone,
      'gender': gender,
      'age': age,
      'blood_group': bloodGroup,
      'is_admitted': isAdmitted,
      'bed_name': bedName,
    };
  }
}
