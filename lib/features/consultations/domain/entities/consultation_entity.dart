import 'package:equatable/equatable.dart';
import 'consultation_message_entity.dart';

enum ConsultationType { chat, video, audio }

enum ConsultationState { draft, scheduled, inProgress, completed, cancelled }

class ConsultationEntity extends Equatable {
  final int id;
  final String name;
  final int patientId;
  final String patientName;
  final String patientMrn;
  final String doctorName;
  final String doctorSpecialty;
  final String date;
  final ConsultationType consultationType;
  final String consultationTypeLabel;
  final ConsultationState state;
  final String stateLabel;
  final String meetingLink;
  final String chiefComplaint;
  final String doctorRecommendations;
  final List<ConsultationMessageEntity> messages;

  const ConsultationEntity({
    required this.id,
    required this.name,
    required this.patientId,
    required this.patientName,
    required this.patientMrn,
    required this.doctorName,
    required this.doctorSpecialty,
    required this.date,
    required this.consultationType,
    required this.consultationTypeLabel,
    required this.state,
    required this.stateLabel,
    required this.meetingLink,
    required this.chiefComplaint,
    required this.doctorRecommendations,
    required this.messages,
  });

  ConsultationEntity copyWith({
    List<ConsultationMessageEntity>? messages,
  }) {
    return ConsultationEntity(
      id: id,
      name: name,
      patientId: patientId,
      patientName: patientName,
      patientMrn: patientMrn,
      doctorName: doctorName,
      doctorSpecialty: doctorSpecialty,
      date: date,
      consultationType: consultationType,
      consultationTypeLabel: consultationTypeLabel,
      state: state,
      stateLabel: stateLabel,
      meetingLink: meetingLink,
      chiefComplaint: chiefComplaint,
      doctorRecommendations: doctorRecommendations,
      messages: messages ?? this.messages,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        patientId,
        patientName,
        patientMrn,
        doctorName,
        doctorSpecialty,
        date,
        consultationType,
        consultationTypeLabel,
        state,
        stateLabel,
        meetingLink,
        chiefComplaint,
        doctorRecommendations,
        messages,
      ];
}

