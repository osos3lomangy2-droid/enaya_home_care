import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/vaccinations_repository.dart';
import 'vaccinations_state.dart';

class VaccinationsCubit extends Cubit<VaccinationsState> {
  final VaccinationsRepository repository;

  VaccinationsCubit({required this.repository}) : super(VaccinationsInitial());

  Future<void> fetchVaccinations({
    int? patientId,
    String? phone,
    String? mrn,
  }) async {
    emit(VaccinationsLoading());
    final result = await repository.getVaccinations(
      patientId: patientId,
      phone: phone,
      mrn: mrn,
    );
    result.fold(
      (failure) => emit(VaccinationsError(failure.message)),
      (list) => emit(VaccinationsLoaded(allVaccinations: list)),
    );
  }

  void setFilter(VaccinationFilter filter) {
    final current = state;
    if (current is VaccinationsLoaded) {
      emit(current.copyWith(activeFilter: filter, clearFeedbackMessage: true));
    }
  }

  Future<void> scheduleVaccination({
    required int patientId,
    required String vaccineName,
    required String preferredDate,
    required String serviceLocation,
  }) async {
    final current = state;
    if (current is! VaccinationsLoaded) return;

    emit(current.copyWith(isScheduling: true, clearFeedbackMessage: true));

    final result = await repository.scheduleVaccination(
      patientId: patientId,
      vaccineName: vaccineName,
      preferredDate: preferredDate,
      serviceLocation: serviceLocation,
    );

    result.fold(
      (failure) {
        emit(current.copyWith(
          isScheduling: false,
          feedbackMessage: failure.message,
        ));
      },
      (data) {
        emit(current.copyWith(
          isScheduling: false,
          feedbackMessage: (data['message'] ?? 'تم تأكيد حجز موعد التطعيم بنجاح').toString(),
        ));
      },
    );
  }

  void clearFeedback() {
    final current = state;
    if (current is VaccinationsLoaded && current.feedbackMessage != null) {
      emit(current.copyWith(clearFeedbackMessage: true));
    }
  }
}

