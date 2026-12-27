import 'package:equatable/equatable.dart';
import '../../domain/entities/patient_feedback_entity.dart';

abstract class PatientFeedbackState extends Equatable {
  const PatientFeedbackState();

  @override
  List<Object?> get props => [];
}

class PatientFeedbackInitial extends PatientFeedbackState {
  const PatientFeedbackInitial();
}

class PatientFeedbackLoading extends PatientFeedbackState {
  const PatientFeedbackLoading();
}

class PatientFeedbackLoaded extends PatientFeedbackState {
  final List<PatientFeedbackEntity> pendingServices;
  final bool isSubmitting;
  final String? successMessage;
  final String? referenceCode;
  final String? errorMessage;

  const PatientFeedbackLoaded({
    required this.pendingServices,
    this.isSubmitting = false,
    this.successMessage,
    this.referenceCode,
    this.errorMessage,
  });

  PatientFeedbackLoaded copyWith({
    List<PatientFeedbackEntity>? pendingServices,
    bool? isSubmitting,
    String? successMessage,
    String? referenceCode,
    String? errorMessage,
    bool clearFeedback = false,
  }) {
    return PatientFeedbackLoaded(
      pendingServices: pendingServices ?? this.pendingServices,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      successMessage:
          clearFeedback ? null : (successMessage ?? this.successMessage),
      referenceCode:
          clearFeedback ? null : (referenceCode ?? this.referenceCode),
      errorMessage: clearFeedback ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        pendingServices,
        isSubmitting,
        successMessage,
        referenceCode,
        errorMessage,
      ];
}

class PatientFeedbackError extends PatientFeedbackState {
  final String message;

  const PatientFeedbackError(this.message);

  @override
  List<Object?> get props => [message];
}

