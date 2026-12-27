import 'package:equatable/equatable.dart';

enum VaccinationState { completed, scheduled, overdue, cancelled }

class VaccinationEntity extends Equatable {
  final int id;
  final String name;
  final int patientId;
  final String patientName;
  final String patientMrn;
  final String vaccineName;
  final String targetDisease;
  final int doseNumber;
  final String dateAdministered;
  final String nextDoseDate;
  final String administeredBy;
  final String batchNumber;
  final VaccinationState state;
  final String stateLabel;
  final String notes;

  const VaccinationEntity({
    required this.id,
    required this.name,
    required this.patientId,
    required this.patientName,
    required this.patientMrn,
    required this.vaccineName,
    required this.targetDisease,
    required this.doseNumber,
    required this.dateAdministered,
    required this.nextDoseDate,
    required this.administeredBy,
    required this.batchNumber,
    required this.state,
    required this.stateLabel,
    required this.notes,
  });

  bool get isUpcoming =>
      state == VaccinationState.scheduled || state == VaccinationState.overdue;

  String get doseLabel {
    return switch (doseNumber) {
      1 => 'الجرعة الأولى',
      2 => 'الجرعة الثانية',
      _ => 'الجرعة رقم $doseNumber',
    };
  }

  @override
  List<Object?> get props => [
        id,
        name,
        patientId,
        patientName,
        patientMrn,
        vaccineName,
        targetDisease,
        doseNumber,
        dateAdministered,
        nextDoseDate,
        administeredBy,
        batchNumber,
        state,
        stateLabel,
        notes,
      ];
}

