import 'package:equatable/equatable.dart';
import 'patient_entity.dart';

enum UserRole {
  patient,
  doctor,
  nurse,
  physio,
  caregiver,
  driver;

  String get label {
    switch (this) {
      case UserRole.patient:
        return 'مريض';
      case UserRole.doctor:
        return 'طبيب معالج';
      case UserRole.nurse:
        return 'طاقم التمريض';
      case UserRole.physio:
        return 'علاج طبيعي';
      case UserRole.caregiver:
        return 'مرافق منزلي';
      case UserRole.driver:
        return 'فريق التوصيل الميداني';
    }
  }

  static UserRole fromString(String? role) {
    switch (role?.toLowerCase()) {
      case 'doctor':
        return UserRole.doctor;
      case 'nurse':
        return UserRole.nurse;
      case 'physio':
      case 'physiotherapist':
        return UserRole.physio;
      case 'caregiver':
        return UserRole.caregiver;
      case 'driver':
      case 'ambulance':
        return UserRole.driver;
      case 'patient':
      default:
        return UserRole.patient;
    }
  }
}

class HospitalUserEntity extends Equatable {
  final int id;
  final String name;
  final String phone;
  final UserRole role;
  final String email;

  // Patient specific
  final String mrn;
  final String gender;
  final int age;
  final String bloodGroup;
  final bool isAdmitted;
  final String bedName;

  // Doctor & Nurse specific
  final String specialization;
  final String specializationLabel;
  final String department;
  final String departmentLabel;
  final String shift;
  final String shiftLabel;
  final String licenseNumber;
  final List<String> assignedWards;

  const HospitalUserEntity({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
    this.email = '',
    this.mrn = '',
    this.gender = 'male',
    this.age = 0,
    this.bloodGroup = '',
    this.isAdmitted = false,
    this.bedName = '',
    this.specialization = '',
    this.specializationLabel = '',
    this.department = '',
    this.departmentLabel = '',
    this.shift = '',
    this.shiftLabel = '',
    this.licenseNumber = '',
    this.assignedWards = const [],
  });

  bool get isDoctor => role == UserRole.doctor;
  bool get isNurse => role == UserRole.nurse;
  bool get isPhysio => role == UserRole.physio;
  bool get isCaregiver => role == UserRole.caregiver;
  bool get isDriver => role == UserRole.driver;
  bool get isPatient => role == UserRole.patient;

  /// Converts user to PatientEntity for backward-compatible views
  PatientEntity toPatientEntity() {
    return PatientEntity(
      id: id,
      mrn: mrn.isNotEmpty ? mrn : 'ID-$id',
      name: name,
      phone: phone,
      gender: gender,
      age: age,
      bloodGroup: bloodGroup,
      isAdmitted: isAdmitted,
      bedName: bedName,
    );
  }

  /// Serializes user session payload for persistent login restoration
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

  @override
  List<Object?> get props => [
        id,
        name,
        phone,
        role,
        email,
        mrn,
        gender,
        age,
        bloodGroup,
        isAdmitted,
        bedName,
        specialization,
        specializationLabel,
        department,
        departmentLabel,
        shift,
        shiftLabel,
        licenseNumber,
        assignedWards,
      ];
}
