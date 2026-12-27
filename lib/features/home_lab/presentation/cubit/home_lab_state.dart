import 'package:equatable/equatable.dart';
import '../../domain/entities/home_lab_request_entity.dart';

abstract class HomeLabState extends Equatable {
  const HomeLabState();

  @override
  List<Object?> get props => [];
}

class HomeLabInitial extends HomeLabState {
  const HomeLabInitial();
}

class HomeLabLoading extends HomeLabState {
  const HomeLabLoading();
}

class HomeLabLoaded extends HomeLabState {
  final List<HomeLabRequestEntity> requests;
  final bool isBooking;
  final String? successMessage;
  final String? errorMessage;

  const HomeLabLoaded({
    required this.requests,
    this.isBooking = false,
    this.successMessage,
    this.errorMessage,
  });

  HomeLabLoaded copyWith({
    List<HomeLabRequestEntity>? requests,
    bool? isBooking,
    String? successMessage,
    String? errorMessage,
    bool clearFeedback = false,
  }) {
    return HomeLabLoaded(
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

class HomeLabError extends HomeLabState {
  final String message;

  const HomeLabError(this.message);

  @override
  List<Object?> get props => [message];
}

