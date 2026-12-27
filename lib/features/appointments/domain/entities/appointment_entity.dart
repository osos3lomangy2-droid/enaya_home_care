import 'package:equatable/equatable.dart';

class PrescriptionItemEntity extends Equatable {
  final String medicine;
  final String dosage;
  final String frequency;
  final String duration;
  final String instructions;

  const PrescriptionItemEntity({
    required this.medicine,
    required this.dosage,
    required this.frequency,
    required this.duration,
    required this.instructions,
  });

  @override
  List<Object?> get props => [medicine, dosage, frequency, duration, instructions];
}

class AppointmentEntity extends Equatable {
  final int id;
  final String name;
  final String doctorName;
  final String specialization;
  final String appointmentDate;
  final String state;
  final String stateLabel;
  final double fee;
  final String diagnosis;
  final List<PrescriptionItemEntity> prescriptions;

  const AppointmentEntity({
    required this.id,
    required this.name,
    required this.doctorName,
    required this.specialization,
    required this.appointmentDate,
    required this.state,
    required this.stateLabel,
    required this.fee,
    required this.diagnosis,
    required this.prescriptions,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        doctorName,
        specialization,
        appointmentDate,
        state,
        stateLabel,
        fee,
        diagnosis,
        prescriptions,
      ];
}
