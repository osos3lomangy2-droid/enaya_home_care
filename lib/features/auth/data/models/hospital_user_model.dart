import '../../domain/entities/hospital_user_entity.dart';

class HospitalUserModel extends HospitalUserEntity {
  const HospitalUserModel({
    required super.id,
    required super.name,
    required super.phone,
    required super.role,
    super.email,
    super.mrn,
    super.gender,
    super.age,
    super.bloodGroup,
    super.isAdmitted,
    super.bedName,
    super.specialization,
    super.specializationLabel,
    super.department,
    super.departmentLabel,
    super.shift,
    super.shiftLabel,
    super.licenseNumber,
    super.assignedWards,
  });

  factory HospitalUserModel.fromJson(Map<String, dynamic> json, {String? defaultRole}) {
    // If wrapping response contains role
    final roleStr = json['role'] as String? ?? defaultRole ?? 'patient';
    final role = UserRole.fromString(roleStr);

    List<String> wards = [];
    if (json['assigned_wards'] is List) {
      wards = (json['assigned_wards'] as List)
          .map((w) => w is Map ? (w['name'] ?? '').toString() : w.toString())
          .where((s) => s.isNotEmpty)
          .toList();
    }

    return HospitalUserModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      role: role,
      email: json['email'] ?? '',
      mrn: json['mrn'] ?? '',
      gender: json['gender'] ?? 'male',
      age: json['age'] ?? 0,
      bloodGroup: json['blood_group'] ?? '',
      isAdmitted: json['is_admitted'] ?? false,
      bedName: json['bed_name'] ?? '',
      specialization: json['specialization'] ?? '',
      specializationLabel: json['specialization_label'] ?? '',
      department: json['department'] ?? '',
      departmentLabel: json['department_label'] ?? '',
      shift: json['shift'] ?? '',
      shiftLabel: json['shift_label'] ?? '',
      licenseNumber: json['license_number'] ?? '',
      assignedWards: wards,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'role': role.name,
      'email': email,
      'mrn': mrn,
      'gender': gender,
      'age': age,
      'blood_group': bloodGroup,
      'is_admitted': isAdmitted,
      'bed_name': bedName,
      'specialization': specialization,
      'specialization_label': specializationLabel,
      'department': department,
      'department_label': departmentLabel,
      'shift': shift,
      'shift_label': shiftLabel,
      'license_number': licenseNumber,
      'assigned_wards': assignedWards,
    };
  }
}
