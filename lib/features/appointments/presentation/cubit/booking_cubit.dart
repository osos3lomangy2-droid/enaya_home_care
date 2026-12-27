import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/book_appointment_usecase.dart';
import '../../domain/usecases/get_doctors_usecase.dart';
import 'booking_state.dart';

class BookingCubit extends Cubit<BookingState> {
  final GetDoctorsUseCase getDoctorsUseCase;
  final BookAppointmentUseCase bookAppointmentUseCase;

  BookingCubit({
    required this.getDoctorsUseCase,
    required this.bookAppointmentUseCase,
  }) : super(BookingInitial());

  Future<void> fetchDoctors() async {
    emit(BookingLoadingDoctors());

    final result = await getDoctorsUseCase();

    result.fold(
      (failure) => emit(BookingError(failure.message)),
      (doctors) => emit(BookingDoctorsLoaded(doctors)),
    );
  }

  Future<void> bookAppointment({
    required int patientId,
    required int doctorId,
    required String appointmentDate,
    String? symptoms,
    String? consultationType,
  }) async {
    emit(BookingSubmitting());

    final result = await bookAppointmentUseCase(
      BookAppointmentParams(
        patientId: patientId,
        doctorId: doctorId,
        appointmentDate: appointmentDate,
        symptoms: symptoms,
        consultationType: consultationType,
      ),
    );

    result.fold(
      (failure) => emit(BookingError(failure.message)),
      (_) => emit(BookingSuccess()),
    );
  }
}
