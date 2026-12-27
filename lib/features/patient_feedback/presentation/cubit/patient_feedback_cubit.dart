import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/patient_feedback_repository.dart';
import 'patient_feedback_state.dart';

class PatientFeedbackCubit extends Cubit<PatientFeedbackState> {
  final PatientFeedbackRepository repository;

  PatientFeedbackCubit({required this.repository})
      : super(const PatientFeedbackInitial());

  Future<void> loadPendingFeedbacks({String? mrn, String? phone}) async {
    emit(const PatientFeedbackLoading());
    final result =
        await repository.getPendingFeedbacks(mrn: mrn, phone: phone);
    result.fold(
      (failure) => emit(PatientFeedbackError(failure.message)),
      (services) => emit(PatientFeedbackLoaded(pendingServices: services)),
    );
  }

  Future<void> submitFeedback({
    required int patientId,
    required String feedbackTarget,
    required String targetName,
    required int rating,
    required int punctualityRating,
    required int clinicalCareRating,
    required int communicationRating,
    required String comments,
  }) async {
    final current = state;
    if (current is! PatientFeedbackLoaded) return;

    emit(current.copyWith(isSubmitting: true, clearFeedback: true));

    final result = await repository.submitFeedback(
      patientId: patientId,
      feedbackTarget: feedbackTarget,
      targetName: targetName,
      rating: rating,
      punctualityRating: punctualityRating,
      clinicalCareRating: clinicalCareRating,
      communicationRating: communicationRating,
      comments: comments,
    );

    result.fold(
      (failure) => emit(current.copyWith(
        isSubmitting: false,
        errorMessage: failure.message,
      )),
      (data) => emit(current.copyWith(
        isSubmitting: false,
        successMessage: (data['message'] ??
                'شكراً لك، تم استلام تقييمك بنجاح وإرساله إلى إدارة الجودة في العالمية للرعاية المنزلية.')
            .toString(),
        referenceCode: (data['name'] ?? 'FDB/2026/01201').toString(),
      )),
    );
  }

  void clearFeedback() {
    final current = state;
    if (current is PatientFeedbackLoaded) {
      emit(current.copyWith(clearFeedback: true));
    }
  }
}

