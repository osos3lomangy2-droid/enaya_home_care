import 'package:equatable/equatable.dart';
import '../../domain/entities/equipment_loan_entity.dart';

abstract class EquipmentLoansState extends Equatable {
  const EquipmentLoansState();

  @override
  List<Object?> get props => [];
}

class EquipmentLoansInitial extends EquipmentLoansState {
  const EquipmentLoansInitial();
}

class EquipmentLoansLoading extends EquipmentLoansState {
  const EquipmentLoansLoading();
}

class EquipmentLoansLoaded extends EquipmentLoansState {
  final List<EquipmentLoanEntity> equipments;
  final bool isSubmitting;
  final String? ticketNumber;
  final String? confirmationMessage;
  final String? errorMessage;

  const EquipmentLoansLoaded({
    required this.equipments,
    this.isSubmitting = false,
    this.ticketNumber,
    this.confirmationMessage,
    this.errorMessage,
  });

  int get activeCount =>
      equipments.where((e) => e.state == 'active').length;

  int get operationalCount =>
      equipments.where((e) => e.maintenanceStatus == 'operational').length;

  EquipmentLoansLoaded copyWith({
    List<EquipmentLoanEntity>? equipments,
    bool? isSubmitting,
    String? ticketNumber,
    String? confirmationMessage,
    String? errorMessage,
    bool clearFeedback = false,
  }) {
    return EquipmentLoansLoaded(
      equipments: equipments ?? this.equipments,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      ticketNumber:
          clearFeedback ? null : (ticketNumber ?? this.ticketNumber),
      confirmationMessage: clearFeedback
          ? null
          : (confirmationMessage ?? this.confirmationMessage),
      errorMessage: clearFeedback ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        equipments,
        isSubmitting,
        ticketNumber,
        confirmationMessage,
        errorMessage,
      ];
}

class EquipmentLoansError extends EquipmentLoansState {
  final String message;

  const EquipmentLoansError(this.message);

  @override
  List<Object?> get props => [message];
}

