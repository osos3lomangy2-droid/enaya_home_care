import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/visit_closure_entity.dart';
import '../../domain/repositories/visit_closure_repository.dart';
import 'visit_closure_state.dart';

class VisitClosureCubit extends Cubit<VisitClosureStateBase> {
  final VisitClosureRepository repository;

  VisitClosureCubit({required this.repository}) : super(const VisitClosureInitial());

  Future<void> loadPendingClosures({String? mrn, String? phone}) async {
    emit(const VisitClosureLoading());
    final result = await repository.getPendingClosures(mrn: mrn, phone: phone);
    result.fold(
      (failure) => emit(VisitClosureError(failure.message)),
      (closures) => emit(VisitClosureLoaded(closures: closures)),
    );
  }

  Future<void> closeAndSignVisit({
    required int visitId,
    required String signatureBase64,
    required String signedByName,
    required int satisfactionRating,
    required String patientFeedback,
    required String consumablesUsed,
    String sessionOutcome = 'completed_ok',
    String outcomeReason = '',
    String paymentMethod = 'cash',
    String posRrn = '',
    String clinicalNotes = '',
  }) async {
    final current = state;
    if (current is! VisitClosureLoaded) return;

    emit(current.copyWith(isSubmitting: true, clearFeedback: true));

    final result = await repository.closeAndSignVisit(
      visitId: visitId,
      signatureBase64: signatureBase64,
      signedByName: signedByName,
      satisfactionRating: satisfactionRating,
      patientFeedback: patientFeedback,
      consumablesUsed: consumablesUsed,
      sessionOutcome: sessionOutcome,
      outcomeReason: outcomeReason,
      paymentMethod: paymentMethod,
      posRrn: posRrn,
      clinicalNotes: clinicalNotes,
    );

    result.fold(
      (failure) => emit(
        current.copyWith(
          isSubmitting: false,
          errorMessage: failure.message,
        ),
      ),
      (data) {
        final receiptCode = (data['receipt_code'] ?? 'RCP-HCV-2026-$visitId').toString();
        final signatureDate = (data['signature_date'] ?? '2026-11-28 17:00').toString();
        final visitName = (data['name'] ?? 'HCV/2026/00$visitId').toString();
        final message = (data['message'] ?? 'تم توثيق التوقيع وإغلاق الزيارة الميدانية بنجاح').toString();

        final updatedClosures = current.closures.map((item) {
          if (item.id == visitId) {
            return item.copyWith(
              signedByName: signedByName,
              signatureDate: signatureDate,
              satisfactionRating: satisfactionRating,
              patientFeedback: patientFeedback,
              consumablesUsed: consumablesUsed,
              clinicalNotes: clinicalNotes.isNotEmpty ? clinicalNotes : item.clinicalNotes,
              sessionOutcome: sessionOutcome,
              outcomeReason: outcomeReason,
              paymentMethod: paymentMethod,
              posRrn: posRrn,
              state: VisitClosureState.completedSigned,
              receiptCode: receiptCode,
            );
          }
          return item;
        }).toList();

        emit(
          current.copyWith(
            closures: updatedClosures,
            isSubmitting: false,
            receiptCode: receiptCode,
            successMessage: message,
            closedVisitName: visitName,
            closedSignatureDate: signatureDate,
          ),
        );
      },
    );
  }

  Future<bool> scheduleNextSession({
    required int visitId,
    required String scheduledAt,
    String notes = '',
  }) async {
    final current = state;
    if (current is! VisitClosureLoaded) return false;

    emit(current.copyWith(isSubmitting: true, clearFeedback: true));
    final result = await repository.scheduleNextSession(
      visitId: visitId,
      scheduledAt: scheduledAt,
      notes: notes,
    );
    return result.fold(
      (failure) {
        emit(current.copyWith(isSubmitting: false, errorMessage: failure.message));
        return false;
      },
      (data) {
        final ref = (data['next_visit_ref'] ?? '').toString();
        emit(
          current.copyWith(
            isSubmitting: false,
            successMessage: 'تمت جدولة الجلسة القادمة بنجاح ($ref) بتاريخ $scheduledAt',
          ),
        );
        return true;
      },
    );
  }

  void clearFeedback() {
    final current = state;
    if (current is VisitClosureLoaded) {
      emit(current.copyWith(clearFeedback: true));
    }
  }
}

