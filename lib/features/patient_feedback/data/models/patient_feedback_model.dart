import '../../domain/entities/patient_feedback_entity.dart';

class PatientFeedbackModel extends PatientFeedbackEntity {
  const PatientFeedbackModel({
    required super.id,
    required super.patientId,
    required super.patientName,
    required super.patientMrn,
    required super.feedbackTarget,
    required super.serviceTitle,
    required super.targetName,
    required super.visitDate,
  });

  factory PatientFeedbackModel.fromJson(Map<String, dynamic> json) {
    return PatientFeedbackModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      patientId: (json['patient_id'] as num?)?.toInt() ?? 101,
      patientName: (json['patient_name'] ?? 'عبدالرحمن الشهري').toString(),
      patientMrn: (json['patient_mrn'] ?? 'MRN-2026-9021').toString(),
      feedbackTarget: (json['feedback_target'] ?? 'home_care').toString(),
      serviceTitle: (json['service_title'] ?? 'زيارة الرعاية المنزلية للعناية بالجروح').toString(),
      targetName: (json['target_name'] ?? 'أ. سارة المنصور').toString(),
      visitDate: (json['visit_date'] ?? '2026-11-28 10:30').toString(),
    );
  }
}

