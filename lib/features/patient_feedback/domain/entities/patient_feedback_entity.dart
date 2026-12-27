import 'package:equatable/equatable.dart';

class PatientFeedbackEntity extends Equatable {
  final int id;
  final int patientId;
  final String patientName;
  final String patientMrn;
  final String feedbackTarget;
  final String serviceTitle;
  final String targetName;
  final String visitDate;

  const PatientFeedbackEntity({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.patientMrn,
    required this.feedbackTarget,
    required this.serviceTitle,
    required this.targetName,
    required this.visitDate,
  });

  @override
  List<Object?> get props => [
        id,
        patientId,
        patientName,
        patientMrn,
        feedbackTarget,
        serviceTitle,
        targetName,
        visitDate,
      ];
}

