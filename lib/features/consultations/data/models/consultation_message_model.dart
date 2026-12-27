import '../../domain/entities/consultation_message_entity.dart';

class ConsultationMessageModel extends ConsultationMessageEntity {
  const ConsultationMessageModel({
    required super.id,
    required super.senderType,
    required super.senderName,
    required super.content,
    required super.timestamp,
    super.attachmentName,
    super.attachmentUrl,
  });

  factory ConsultationMessageModel.fromJson(Map<String, dynamic> json) {
    final rawSender = (json['sender_type'] ?? 'patient').toString().toLowerCase();
    final senderType = switch (rawSender) {
      'doctor' => MessageSenderType.doctor,
      'system' => MessageSenderType.system,
      _ => MessageSenderType.patient,
    };

    return ConsultationMessageModel(
      id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}') ?? 0,
      senderType: senderType,
      senderName: (json['sender_name'] ?? '').toString(),
      content: (json['content'] ?? '').toString(),
      timestamp: (json['timestamp'] ?? '').toString(),
      attachmentName: (json['attachment_name'] ?? '').toString(),
      attachmentUrl: (json['attachment_url'] ?? '').toString(),
    );
  }
}

