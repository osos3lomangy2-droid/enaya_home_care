import 'package:equatable/equatable.dart';

class DoctorEntity extends Equatable {
  final int id;
  final String name;
  final String specialization;
  final String specializationLabel;
  final String department;
  final String phone;
  final double consultationFee;
  final String availableDays;
  final String workHours;

  const DoctorEntity({
    required this.id,
    required this.name,
    required this.specialization,
    required this.specializationLabel,
    required this.department,
    required this.phone,
    required this.consultationFee,
    required this.availableDays,
    required this.workHours,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        specialization,
        specializationLabel,
        department,
        phone,
        consultationFee,
        availableDays,
        workHours,
      ];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DoctorEntity && other.id == id);

  @override
  int get hashCode => id.hashCode;
}
