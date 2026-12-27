import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/prescriptions_repository.dart';
import 'prescriptions_state.dart';

class PrescriptionsCubit extends Cubit<PrescriptionsState> {
  final PrescriptionsRepository repository;

  PrescriptionsCubit({required this.repository}) : super(PrescriptionsInitial());

  Future<void> fetchPrescriptions({
    int? patientId,
    String? phone,
    String? mrn,
  }) async {
    emit(PrescriptionsLoading());
    final result = await repository.getPrescriptions(
      patientId: patientId,
      phone: phone,
      mrn: mrn,
    );
    result.fold(
      (failure) => emit(PrescriptionsError(failure.message)),
      (list) => emit(PrescriptionsLoaded(allPrescriptions: list)),
    );
  }

  void setFilter(PrescriptionFilter filter) {
    final current = state;
    if (current is PrescriptionsLoaded) {
      emit(current.copyWith(activeFilter: filter, clearFeedbackMessage: true));
    }
  }

  Future<void> requestRefill({
    required int prescriptionId,
    required int lineId,
    required int currentRemaining,
  }) async {
    final current = state;
    if (current is! PrescriptionsLoaded) return;

    emit(current.copyWith(requestingLineId: lineId, clearFeedbackMessage: true));

    final result = await repository.requestRefill(
      prescriptionId: prescriptionId,
      lineId: lineId,
      currentRemaining: currentRemaining,
    );

    result.fold(
      (failure) {
        emit(current.copyWith(
          clearRequestingLineId: true,
          feedbackMessage: failure.message,
        ));
      },
      (data) {
        final newRemaining = data['refills_remaining'] is int
            ? data['refills_remaining'] as int
            : (currentRemaining > 0 ? currentRemaining - 1 : 0);
        final message = (data['message'] ?? 'تم إرسال طلب إعادة الصرف بنجاح').toString();

        final updatedList = current.allPrescriptions.map((rx) {
          if (rx.id != prescriptionId) return rx;
          final updatedLines = rx.lines.map((line) {
            if (line.id != lineId) return line;
            return line.copyWith(refillsRemaining: newRemaining);
          }).toList();
          return rx.copyWith(lines: updatedLines);
        }).toList();

        emit(current.copyWith(
          allPrescriptions: updatedList,
          clearRequestingLineId: true,
          feedbackMessage: message,
        ));
      },
    );
  }

  void clearFeedback() {
    final current = state;
    if (current is PrescriptionsLoaded && current.feedbackMessage != null) {
      emit(current.copyWith(clearFeedbackMessage: true));
    }
  }
}

