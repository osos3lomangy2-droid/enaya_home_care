import 'package:equatable/equatable.dart';

class ClinicalAlertEntity extends Equatable {
  final int id;
  final String name;
  final int patientId;
  final String patientName;
  final String patientMrn;
  final String alertLevel;
  final String alertLevelName;
  final String triggerParameter;
  final String triggerParameterName;
  final String triggerValue;
  final String thresholdValue;
  final String attendingDoctorName;
  final String assignedNurseName;
  final String clinicalActionTaken;
  final int responseTimeMinutes;
  final String state;
  final String stateName;
  final String notes;

  const ClinicalAlertEntity({
    required this.id,
    required this.name,
    required this.patientId,
    required this.patientName,
    required this.patientMrn,
    required this.alertLevel,
    required this.alertLevelName,
    required this.triggerParameter,
    required this.triggerParameterName,
    required this.triggerValue,
    required this.thresholdValue,
    required this.attendingDoctorName,
    required this.assignedNurseName,
    required this.clinicalActionTaken,
    required this.responseTimeMinutes,
    required this.state,
    required this.stateName,
    required this.notes,
  });

  ClinicalAlertEntity copyWith({
    String? state,
    String? stateName,
    String? clinicalActionTaken,
  }) {
    return ClinicalAlertEntity(
      id: id,
      name: name,
      patientId: patientId,
      patientName: patientName,
      patientMrn: patientMrn,
      alertLevel: alertLevel,
      alertLevelName: alertLevelName,
      triggerParameter: triggerParameter,
      triggerParameterName: triggerParameterName,
      triggerValue: triggerValue,
      thresholdValue: thresholdValue,
      attendingDoctorName: attendingDoctorName,
      assignedNurseName: assignedNurseName,
      clinicalActionTaken: clinicalActionTaken ?? this.clinicalActionTaken,
      responseTimeMinutes: responseTimeMinutes,
      state: state ?? this.state,
      stateName: stateName ?? this.stateName,
      notes: notes,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        patientId,
        patientName,
        patientMrn,
        alertLevel,
        alertLevelName,
        triggerParameter,
        triggerParameterName,
        triggerValue,
        thresholdValue,
        attendingDoctorName,
        assignedNurseName,
        clinicalActionTaken,
        responseTimeMinutes,
        state,
        stateName,
        notes,
      ];
}

