import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/home_lab_repository.dart';
import 'home_lab_state.dart';

class HomeLabCubit extends Cubit<HomeLabState> {
  final HomeLabRepository repository;

  HomeLabCubit({required this.repository}) : super(const HomeLabInitial());

  Future<void> loadHomeLabRequests({
    String? mrn,
    String? phone,
    int? patientId,
  }) async {
    emit(const HomeLabLoading());
    final result = await repository.getHomeLabRequests(
      mrn: mrn,
      phone: phone,
      patientId: patientId,
    );
    result.fold(
      (failure) => emit(HomeLabError(failure.message)),
      (requests) => emit(HomeLabLoaded(requests: requests)),
    );
  }

  Future<void> bookHomeLab({
    required int patientId,
    required String testPanel,
    required String scheduledDate,
    required int fastingHours,
    required String instructions,
  }) async {
    final current = state;
    if (current is! HomeLabLoaded) return;

    emit(current.copyWith(isBooking: true, clearFeedback: true));
    final result = await repository.bookHomeLab(
      patientId: patientId,
      testPanel: testPanel,
      scheduledDate: scheduledDate,
      fastingHours: fastingHours,
      instructions: instructions,
    );

    result.fold(
      (failure) => emit(current.copyWith(
        isBooking: false,
        errorMessage: failure.message,
      )),
      (created) => emit(current.copyWith(
        requests: [created, ...current.requests],
        isBooking: false,
        successMessage:
            'تم تأكيد حجز موعد سحب العينة بنجاح (${created.name}).',
      )),
    );
  }

  void clearFeedback() {
    final current = state;
    if (current is HomeLabLoaded) {
      emit(current.copyWith(clearFeedback: true));
    }
  }
}

