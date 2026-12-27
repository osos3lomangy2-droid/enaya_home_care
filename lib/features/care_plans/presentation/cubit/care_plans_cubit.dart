import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/care_plans_repository.dart';
import 'care_plans_state.dart';

class CarePlansCubit extends Cubit<CarePlansState> {
  final CarePlansRepository repository;

  CarePlansCubit({required this.repository}) : super(const CarePlansInitial());

  Future<void> loadActiveCarePlan({
    String? mrn,
    String? phone,
    int? patientId,
  }) async {
    emit(const CarePlansLoading());
    final result = await repository.getActiveCarePlan(
      mrn: mrn,
      phone: phone,
      patientId: patientId,
    );
    result.fold(
      (failure) => emit(CarePlansError(failure.message)),
      (plan) => emit(CarePlansLoaded(carePlan: plan)),
    );
  }
}

