import '../../domain/entities/patient_ticket_entity.dart';

class PatientTicketModel extends PatientTicketEntity {
  const PatientTicketModel({
    required super.id,
    required super.name,
    required super.patientMrn,
    required super.ticketCategory,
    required super.priority,
    required super.subject,
    required super.description,
    required super.slaHours,
    required super.assignedOfficer,
    required super.resolutionNotes,
    required super.createdDate,
    required super.state,
  });

  factory PatientTicketModel.fromJson(Map<String, dynamic> json) {
    return PatientTicketModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      patientMrn: json['patient_mrn']?.toString() ?? 'MRN-2026-9021',
      ticketCategory: json['ticket_category']?.toString() ?? 'clinical_delay',
      priority: json['priority']?.toString() ?? 'urgent',
      subject: json['subject']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      slaHours: (json['sla_hours'] as num?)?.toInt() ?? 4,
      assignedOfficer: json['assigned_officer']?.toString() ??
          'أ. سارة القحطاني - إدارة علاقات المرضى',
      resolutionNotes: json['resolution_notes']?.toString() ?? '',
      createdDate: json['created_date']?.toString() ?? '',
      state: json['state']?.toString() ?? 'open',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'patient_mrn': patientMrn,
      'ticket_category': ticketCategory,
      'priority': priority,
      'subject': subject,
      'description': description,
      'sla_hours': slaHours,
      'assigned_officer': assignedOfficer,
      'resolution_notes': resolutionNotes,
      'created_date': createdDate,
      'state': state,
    };
  }
}

