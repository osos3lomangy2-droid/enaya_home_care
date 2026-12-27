import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/consultations_repository.dart';
import 'consultations_state.dart';

class ConsultationsCubit extends Cubit<ConsultationsState> {
  final ConsultationsRepository repository;

  ConsultationsCubit({required this.repository}) : super(ConsultationsInitial());

  Future<void> fetchConsultations({
    int? patientId,
    String? phone,
    String? mrn,
  }) async {
    emit(ConsultationsLoading());
    final result = await repository.getConsultations(
      patientId: patientId,
      phone: phone,
      mrn: mrn,
    );
    result.fold(
      (failure) => emit(ConsultationsError(failure.message)),
      (list) {
        if (list.isEmpty) {
          emit(const ConsultationsError('لا توجد استشارات طبية نشطة حالياً'));
        } else {
          emit(ConsultationsLoaded(activeConsultation: list.first));
        }
      },
    );
  }

  Future<void> sendMessage({
    required String content,
    String senderName = 'عبدالرحمن الشهري',
  }) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty) return;

    final current = state;
    if (current is! ConsultationsLoaded) return;

    emit(current.copyWith(isSending: true, clearFeedbackMessage: true));

    final result = await repository.sendMessage(
      consultationId: current.activeConsultation.id,
      content: trimmed,
      senderType: 'patient',
      senderName: senderName,
    );

    result.fold(
      (failure) {
        emit(current.copyWith(
          isSending: false,
          feedbackMessage: failure.message,
        ));
      },
      (newMsg) {
        final updatedMessages = [...current.activeConsultation.messages, newMsg];
        emit(current.copyWith(
          activeConsultation: current.activeConsultation.copyWith(messages: updatedMessages),
          isSending: false,
        ));
      },
    );
  }

  void clearFeedback() {
    final current = state;
    if (current is ConsultationsLoaded && current.feedbackMessage != null) {
      emit(current.copyWith(clearFeedbackMessage: true));
    }
  }
}

