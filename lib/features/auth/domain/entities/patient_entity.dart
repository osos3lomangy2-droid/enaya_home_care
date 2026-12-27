import 'package:equatable/equatable.dart';

class PatientEntity extends Equatable {
  final int id;
  final String mrn;
  final String name;
  final String phone;
  final String gender;
  final int age;
  final String bloodGroup;
  final bool isAdmitted;
  final String bedName;

  const PatientEntity({
    required this.id,
    required this.mrn,
    required this.name,
    required this.phone,
    required this.gender,
    required this.age,
    required this.bloodGroup,
    required this.isAdmitted,
    required this.bedName,
  });

  @override
  List<Object?> get props => [
        id,
        mrn,
        name,
        phone,
        gender,
        age,
        bloodGroup,
        isAdmitted,
        bedName,
      ];
}
