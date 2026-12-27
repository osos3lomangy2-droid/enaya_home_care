import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/health_passport_repository.dart';
import 'health_passport_state.dart';

class HealthPassportCubit extends Cubit<HealthPassportState> {
  final HealthPassportRepository repository;

  HealthPassportCubit({required this.repository})
      : super(const HealthPassportInitial());

  Future<void> loadHealthPassport({String? mrn, String? phone}) async {
    emit(const HealthPassportLoading());
    final result = await repository.getHealthPassport(mrn: mrn, phone: phone);
    result.fold(
      (failure) => emit(HealthPassportError(failure.message)),
      (passport) => emit(HealthPassportLoaded(passport: passport)),
    );
  }

  Future<void> exportHealthPassportPdf({String? mrn}) async {
    final current = state;
    if (current is! HealthPassportLoaded) return;

    emit(current.copyWith(isDownloading: true, clearFeedback: true));
    final result = await repository.downloadHealthPassportDocument(
      mrn: mrn ?? current.passport.patientMrn,
    );

    result.fold(
      (failure) => emit(current.copyWith(
        isDownloading: false,
        errorMessage: failure.message,
      )),
      (doc) => emit(current.copyWith(
        isDownloading: false,
        previewDocument: doc,
      )),
    );
  }

  void clearFeedback() {
    final current = state;
    if (current is HealthPassportLoaded) {
      emit(current.copyWith(clearFeedback: true));
    }
  }
}

