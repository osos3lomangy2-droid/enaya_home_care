import 'package:equatable/equatable.dart';

enum MessageSenderType { patient, doctor, system }

class ConsultationMessageEntity extends Equatable {
  final int id;
  final MessageSenderType senderType;
  final String senderName;
  final String content;
  final String timestamp;
  final String attachmentName;
  final String attachmentUrl;

  const ConsultationMessageEntity({
    required this.id,
    required this.senderType,
    required this.senderName,
    required this.content,
    required this.timestamp,
    this.attachmentName = '',
    this.attachmentUrl = '',
  });

  @override
  List<Object?> get props => [
        id,
        senderType,
        senderName,
        content,
        timestamp,
        attachmentName,
        attachmentUrl,
      ];
}

