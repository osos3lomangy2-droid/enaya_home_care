import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_appointments_usecase.dart';
import 'appointments_state.dart';

class AppointmentsCubit extends Cubit<AppointmentsState> {
  final GetAppointmentsUseCase getAppointmentsUseCase;

  AppointmentsCubit({required this.getAppointmentsUseCase})
      : super(AppointmentsInitial());

  Future<void> fetchAppointments(int patientId) async {
    emit(AppointmentsLoading());

    final result = await getAppointmentsUseCase(patientId);

    result.fold(
      (failure) => emit(AppointmentsError(failure.message)),
      (list) => emit(AppointmentsLoaded(list)),
    );
  }
}
