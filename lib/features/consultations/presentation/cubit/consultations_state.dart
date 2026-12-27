import 'package:equatable/equatable.dart';
import '../../domain/entities/consultation_entity.dart';

abstract class ConsultationsState extends Equatable {
  const ConsultationsState();

  @override
  List<Object?> get props => [];
}

class ConsultationsInitial extends ConsultationsState {}

class ConsultationsLoading extends ConsultationsState {}

class ConsultationsLoaded extends ConsultationsState {
  final ConsultationEntity activeConsultation;
  final bool isSending;
  final String? feedbackMessage;

  const ConsultationsLoaded({
    required this.activeConsultation,
    this.isSending = false,
    this.feedbackMessage,
  });

  ConsultationsLoaded copyWith({
    ConsultationEntity? activeConsultation,
    bool? isSending,
    String? feedbackMessage,
    bool clearFeedbackMessage = false,
  }) {
    return ConsultationsLoaded(
      activeConsultation: activeConsultation ?? this.activeConsultation,
      isSending: isSending ?? this.isSending,
      feedbackMessage: clearFeedbackMessage ? null : (feedbackMessage ?? this.feedbackMessage),
    );
  }

  @override
  List<Object?> get props => [
        activeConsultation,
        isSending,
        feedbackMessage,
      ];
}

class ConsultationsError extends ConsultationsState {
  final String message;

  const ConsultationsError(this.message);

  @override
  List<Object?> get props => [message];
}

