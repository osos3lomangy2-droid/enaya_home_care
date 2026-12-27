import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/caregivers_repository.dart';
import 'caregivers_state.dart';

class CaregiversCubit extends Cubit<CaregiversState> {
  final CaregiversRepository repository;

  CaregiversCubit({required this.repository})
      : super(const CaregiversInitial());

  Future<void> loadCaregiverRequests({
    String? mrn,
    String? phone,
    int? patientId,
  }) async {
    emit(const CaregiversLoading());
    final result = await repository.getCaregiverRequests(
      mrn: mrn,
      phone: phone,
      patientId: patientId,
    );
    result.fold(
      (failure) => emit(CaregiversError(failure.message)),
      (requests) => emit(CaregiversLoaded(requests: requests)),
    );
  }

  Future<void> bookCaregiver({
    required int patientId,
    required String serviceType,
    required String shiftType,
    required String startDate,
    required String endDate,
    required String genderPreference,
    required String requirements,
  }) async {
    final current = state;
    if (current is! CaregiversLoaded) return;

    emit(current.copyWith(isBooking: true, clearFeedback: true));
    final result = await repository.bookCaregiver(
      patientId: patientId,
      serviceType: serviceType,
      shiftType: shiftType,
      startDate: startDate,
      endDate: endDate,
      genderPreference: genderPreference,
      requirements: requirements,
    );

    result.fold(
      (failure) => emit(current.copyWith(
        isBooking: false,
        errorMessage: failure.message,
      )),
      (created) => emit(current.copyWith(
        requests: [created, ...current.requests],
        isBooking: false,
        successMessage: 'تم تأكيد حجز المرافق الشخصي بنجاح (${created.name}).',
      )),
    );
  }

  void clearFeedback() {
    final current = state;
    if (current is CaregiversLoaded) {
      emit(current.copyWith(clearFeedback: true));
    }
  }
}

