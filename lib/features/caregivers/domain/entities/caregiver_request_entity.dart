import 'package:equatable/equatable.dart';

class CaregiverRequestEntity extends Equatable {
  final int id;
  final String name;
  final int patientId;
  final String patientName;
  final String patientMrn;
  final String serviceType;
  final String serviceTypeName;
  final String shiftType;
  final String shiftTypeName;
  final String startDate;
  final String endDate;
  final String genderPreference;
  final String genderPreferenceName;
  final String assignedCaregiverName;
  final String assignedCaregiverPhone;
  final String specialRequirements;
  final double totalCost;
  final String state;
  final String stateName;
  final String notes;

  const CaregiverRequestEntity({
    required this.id,
    required this.name,
    required this.patientId,
    required this.patientName,
    required this.patientMrn,
    required this.serviceType,
    required this.serviceTypeName,
    required this.shiftType,
    required this.shiftTypeName,
    required this.startDate,
    required this.endDate,
    required this.genderPreference,
    required this.genderPreferenceName,
    required this.assignedCaregiverName,
    required this.assignedCaregiverPhone,
    required this.specialRequirements,
    required this.totalCost,
    required this.state,
    required this.stateName,
    required this.notes,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        patientId,
        patientName,
        patientMrn,
        serviceType,
        serviceTypeName,
        shiftType,
        shiftTypeName,
        startDate,
        endDate,
        genderPreference,
        genderPreferenceName,
        assignedCaregiverName,
        assignedCaregiverPhone,
        specialRequirements,
        totalCost,
        state,
        stateName,
        notes,
      ];
}

