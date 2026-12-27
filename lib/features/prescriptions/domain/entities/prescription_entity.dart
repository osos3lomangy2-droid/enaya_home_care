import 'package:equatable/equatable.dart';
import 'medication_item_entity.dart';

enum PrescriptionStatus { draft, active, dispensed, completed, cancelled }

class PrescriptionEntity extends Equatable {
  final int id;
  final String name;
  final int patientId;
  final String patientName;
  final String patientMrn;
  final String doctorName;
  final String date;
  final String diagnosis;
  final PrescriptionStatus state;
  final String stateLabel;
  final String notes;
  final List<MedicationItemEntity> lines;

  const PrescriptionEntity({
    required this.id,
    required this.name,
    required this.patientId,
    required this.patientName,
    required this.patientMrn,
    required this.doctorName,
    required this.date,
    required this.diagnosis,
    required this.state,
    required this.stateLabel,
    required this.notes,
    required this.lines,
  });

  PrescriptionEntity copyWith({
    List<MedicationItemEntity>? lines,
  }) {
    return PrescriptionEntity(
      id: id,
      name: name,
      patientId: patientId,
      patientName: patientName,
      patientMrn: patientMrn,
      doctorName: doctorName,
      date: date,
      diagnosis: diagnosis,
      state: state,
      stateLabel: stateLabel,
      notes: notes,
      lines: lines ?? this.lines,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        patientId,
        patientName,
        patientMrn,
        doctorName,
        date,
        diagnosis,
        state,
        stateLabel,
        notes,
        lines,
      ];
}

