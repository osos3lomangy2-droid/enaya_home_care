import 'package:equatable/equatable.dart';
import '../../domain/entities/caregiver_request_entity.dart';

abstract class CaregiversState extends Equatable {
  const CaregiversState();

  @override
  List<Object?> get props => [];
}

class CaregiversInitial extends CaregiversState {
  const CaregiversInitial();
}

class CaregiversLoading extends CaregiversState {
  const CaregiversLoading();
}

class CaregiversLoaded extends CaregiversState {
  final List<CaregiverRequestEntity> requests;
  final bool isBooking;
  final String? successMessage;
  final String? errorMessage;

  const CaregiversLoaded({
    required this.requests,
    this.isBooking = false,
    this.successMessage,
    this.errorMessage,
  });

  CaregiversLoaded copyWith({
    List<CaregiverRequestEntity>? requests,
    bool? isBooking,
    String? successMessage,
    String? errorMessage,
    bool clearFeedback = false,
  }) {
    return CaregiversLoaded(
      requests: requests ?? this.requests,
      isBooking: isBooking ?? this.isBooking,
      successMessage:
          clearFeedback ? null : (successMessage ?? this.successMessage),
      errorMessage: clearFeedback ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        requests,
        isBooking,
        successMessage,
        errorMessage,
      ];
}

class CaregiversError extends CaregiversState {
  final String message;

  const CaregiversError(this.message);

  @override
  List<Object?> get props => [message];
}

