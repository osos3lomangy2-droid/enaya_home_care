import '../../domain/entities/patient_notification_entity.dart';

class PatientNotificationModel extends PatientNotificationEntity {
  const PatientNotificationModel({
    required super.id,
    required super.name,
    required super.patientId,
    required super.patientName,
    required super.patientMrn,
    required super.title,
    required super.body,
    required super.type,
    required super.isRead,
    required super.date,
    required super.timeAgo,
    required super.actionRoute,
  });

  factory PatientNotificationModel.fromJson(Map<String, dynamic> json) {
    return PatientNotificationModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] ?? '').toString(),
      patientId: (json['patient_id'] as num?)?.toInt() ?? 101,
      patientName: (json['patient_name'] ?? 'عبدالرحمن الشهري').toString(),
      patientMrn: (json['patient_mrn'] ?? 'MRN-2026-9021').toString(),
      title: (json['title'] ?? '').toString(),
      body: (json['body'] ?? '').toString(),
      type: _parseType((json['notification_type'] ?? 'general').toString()),
      isRead: json['is_read'] == true,
      date: (json['date'] ?? '').toString(),
      timeAgo: (json['time_ago'] ?? 'منذ ساعة').toString(),
      actionRoute: (json['action_route'] ?? '/home').toString(),
    );
  }

  static PatientNotificationType _parseType(String raw) {
    switch (raw) {
      case 'appointment':
        return PatientNotificationType.appointment;
      case 'report':
        return PatientNotificationType.report;
      case 'prescription':
        return PatientNotificationType.prescription;
      case 'invoice':
        return PatientNotificationType.invoice;
      case 'home_care':
        return PatientNotificationType.homeCare;
      case 'vaccination':
        return PatientNotificationType.vaccination;
      default:
        return PatientNotificationType.general;
    }
  }
}

