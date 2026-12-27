import '../../domain/entities/consultation_entity.dart';
import 'consultation_message_model.dart';

class ConsultationModel extends ConsultationEntity {
  const ConsultationModel({
    required super.id,
    required super.name,
    required super.patientId,
    required super.patientName,
    required super.patientMrn,
    required super.doctorName,
    required super.doctorSpecialty,
    required super.date,
    required super.consultationType,
    required super.consultationTypeLabel,
    required super.state,
    required super.stateLabel,
    required super.meetingLink,
    required super.chiefComplaint,
    required super.doctorRecommendations,
    required super.messages,
  });

  factory ConsultationModel.fromJson(Map<String, dynamic> json) {
    final rawType = (json['consultation_type'] ?? 'video').toString().toLowerCase();
    final consultationType = switch (rawType) {
      'chat' => ConsultationType.chat,
      'audio' => ConsultationType.audio,
      _ => ConsultationType.video,
    };

    final defaultTypeLabel = switch (consultationType) {
      ConsultationType.chat => 'محادثة نصية',
      ConsultationType.audio => 'استشارة صوتية',
      ConsultationType.video => 'استشارة مرئية',
    };

    final rawState = (json['state'] ?? 'in_progress').toString().toLowerCase();
    final state = switch (rawState) {
      'draft' => ConsultationState.draft,
      'scheduled' => ConsultationState.scheduled,
      'completed' => ConsultationState.completed,
      'cancelled' => ConsultationState.cancelled,
      _ => ConsultationState.inProgress,
    };

    final defaultStateLabel = switch (state) {
      ConsultationState.draft => 'مسودة',
      ConsultationState.scheduled => 'مجدولة',
      ConsultationState.inProgress => 'جارية',
      ConsultationState.completed => 'مكتملة',
      ConsultationState.cancelled => 'ملغاة',
    };

    final rawMsgs = json['messages'] is List ? json['messages'] as List : const [];
    final messages = rawMsgs
        .whereType<Map<String, dynamic>>()
        .map(ConsultationMessageModel.fromJson)
        .toList();

    return ConsultationModel(
      id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}') ?? 0,
      name: (json['name'] ?? '').toString(),
      patientId: json['patient_id'] is int
          ? json['patient_id'] as int
          : int.tryParse('${json['patient_id']}') ?? 101,
      patientName: (json['patient_name'] ?? 'عبدالرحمن الشهري').toString(),
      patientMrn: (json['patient_mrn'] ?? 'MRN-2026-9021').toString(),
      doctorName: (json['doctor_name'] ?? 'د. خالد عبد الرحمن').toString(),
      doctorSpecialty: (json['doctor_specialty'] ?? 'استشاري الطب الباطني والرعاية المنزلية').toString(),
      date: (json['date'] ?? '2026-11-28 15:30').toString(),
      consultationType: consultationType,
      consultationTypeLabel: (json['consultation_type_label'] ?? defaultTypeLabel).toString(),
      state: state,
      stateLabel: (json['state_label'] ?? defaultStateLabel).toString(),
      meetingLink: (json['meeting_link'] ?? '').toString(),
      chiefComplaint: (json['chief_complaint'] ?? '').toString(),
      doctorRecommendations: (json['doctor_recommendations'] ?? '').toString(),
      messages: messages,
    );
  }
}

