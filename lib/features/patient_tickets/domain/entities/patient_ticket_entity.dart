import 'package:equatable/equatable.dart';

class PatientTicketEntity extends Equatable {
  final int id;
  final String name;
  final String patientMrn;
  final String ticketCategory;
  final String priority;
  final String subject;
  final String description;
  final int slaHours;
  final String assignedOfficer;
  final String resolutionNotes;
  final String createdDate;
  final String state;

  const PatientTicketEntity({
    required this.id,
    required this.name,
    required this.patientMrn,
    required this.ticketCategory,
    required this.priority,
    required this.subject,
    required this.description,
    required this.slaHours,
    required this.assignedOfficer,
    required this.resolutionNotes,
    required this.createdDate,
    required this.state,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        patientMrn,
        ticketCategory,
        priority,
        subject,
        description,
        slaHours,
        assignedOfficer,
        resolutionNotes,
        createdDate,
        state,
      ];
}

