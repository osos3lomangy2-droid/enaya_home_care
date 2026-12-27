import 'package:equatable/equatable.dart';
import '../../domain/entities/doctor_entity.dart';

abstract class BookingState extends Equatable {
  const BookingState();

  @override
  List<Object?> get props => [];
}

class BookingInitial extends BookingState {}

class BookingLoadingDoctors extends BookingState {}

class BookingDoctorsLoaded extends BookingState {
  final List<DoctorEntity> doctors;

  const BookingDoctorsLoaded(this.doctors);

  @override
  List<Object?> get props => [doctors];
}

class BookingSubmitting extends BookingState {}

class BookingSuccess extends BookingState {}

class BookingError extends BookingState {
  final String message;

  const BookingError(this.message);

  @override
  List<Object?> get props => [message];
}
