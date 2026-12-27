import 'package:equatable/equatable.dart';

enum PatientNotificationType {
  appointment,
  report,
  prescription,
  invoice,
  homeCare,
  vaccination,
  general,
}

class PatientNotificationEntity extends Equatable {
  final int id;
  final String name;
  final int patientId;
  final String patientName;
  final String patientMrn;
  final String title;
  final String body;
  final PatientNotificationType type;
  final bool isRead;
  final String date;
  final String timeAgo;
  final String actionRoute;

  const PatientNotificationEntity({
    required this.id,
    required this.name,
    required this.patientId,
    required this.patientName,
    required this.patientMrn,
    required this.title,
    required this.body,
    required this.type,
    required this.isRead,
    required this.date,
    required this.timeAgo,
    required this.actionRoute,
  });

  PatientNotificationEntity copyWith({
    bool? isRead,
  }) {
    return PatientNotificationEntity(
      id: id,
      name: name,
      patientId: patientId,
      patientName: patientName,
      patientMrn: patientMrn,
      title: title,
      body: body,
      type: type,
      isRead: isRead ?? this.isRead,
      date: date,
      timeAgo: timeAgo,
      actionRoute: actionRoute,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        patientId,
        patientName,
        patientMrn,
        title,
        body,
        type,
        isRead,
        date,
        timeAgo,
        actionRoute,
      ];
}

