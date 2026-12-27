import 'package:equatable/equatable.dart';
import '../../domain/entities/clinical_alert_entity.dart';

abstract class ClinicalAlertsState extends Equatable {
  const ClinicalAlertsState();

  @override
  List<Object?> get props => [];
}

class ClinicalAlertsInitial extends ClinicalAlertsState {
  const ClinicalAlertsInitial();
}

class ClinicalAlertsLoading extends ClinicalAlertsState {
  const ClinicalAlertsLoading();
}

class ClinicalAlertsLoaded extends ClinicalAlertsState {
  final List<ClinicalAlertEntity> alerts;
  final bool isSubmitting;
  final String? confirmationMessage;
  final String? errorMessage;

  const ClinicalAlertsLoaded({
    required this.alerts,
    this.isSubmitting = false,
    this.confirmationMessage,
    this.errorMessage,
  });

  ClinicalAlertsLoaded copyWith({
    List<ClinicalAlertEntity>? alerts,
    bool? isSubmitting,
    String? confirmationMessage,
    String? errorMessage,
    bool clearFeedback = false,
  }) {
    return ClinicalAlertsLoaded(
      alerts: alerts ?? this.alerts,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      confirmationMessage: clearFeedback
          ? null
          : (confirmationMessage ?? this.confirmationMessage),
      errorMessage: clearFeedback ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        alerts,
        isSubmitting,
        confirmationMessage,
        errorMessage,
      ];
}

class ClinicalAlertsError extends ClinicalAlertsState {
  final String message;

  const ClinicalAlertsError(this.message);

  @override
  List<Object?> get props => [message];
}

