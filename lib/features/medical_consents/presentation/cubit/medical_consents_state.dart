import 'package:equatable/equatable.dart';
import '../../domain/entities/medical_consent_entity.dart';

abstract class MedicalConsentsState extends Equatable {
  const MedicalConsentsState();

  @override
  List<Object?> get props => [];
}

class MedicalConsentsInitial extends MedicalConsentsState {
  const MedicalConsentsInitial();
}

class MedicalConsentsLoading extends MedicalConsentsState {
  const MedicalConsentsLoading();
}

class MedicalConsentsLoaded extends MedicalConsentsState {
  final List<MedicalConsentEntity> consents;

  const MedicalConsentsLoaded({required this.consents});

  @override
  List<Object?> get props => [consents];
}

class MedicalConsentSignedSuccess extends MedicalConsentsState {
  final MedicalConsentEntity consent;
  final List<MedicalConsentEntity> consents;

  const MedicalConsentSignedSuccess({
    required this.consent,
    required this.consents,
  });

  @override
  List<Object?> get props => [consent, consents];
}

class MedicalConsentsError extends MedicalConsentsState {
  final String message;

  const MedicalConsentsError(this.message);

  @override
  List<Object?> get props => [message];
}

