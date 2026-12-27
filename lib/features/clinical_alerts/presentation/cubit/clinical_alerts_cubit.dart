import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/clinical_alerts_repository.dart';
import 'clinical_alerts_state.dart';

class ClinicalAlertsCubit extends Cubit<ClinicalAlertsState> {
  final ClinicalAlertsRepository repository;

  ClinicalAlertsCubit({required this.repository})
      : super(const ClinicalAlertsInitial());

  Future<void> loadClinicalAlerts({
    String? mrn,
    String? phone,
    int? patientId,
  }) async {
    emit(const ClinicalAlertsLoading());
    final result = await repository.getClinicalAlerts(
      mrn: mrn,
      phone: phone,
      patientId: patientId,
    );
    result.fold(
      (failure) => emit(ClinicalAlertsError(failure.message)),
      (alerts) => emit(ClinicalAlertsLoaded(alerts: alerts)),
    );
  }

  Future<void> acknowledgeAlert({
    required int alertId,
    required String actionNotes,
  }) async {
    final current = state;
    if (current is! ClinicalAlertsLoaded) return;

    emit(current.copyWith(isSubmitting: true, clearFeedback: true));
    final result = await repository.acknowledgeAlert(
      alertId: alertId,
      actionNotes: actionNotes,
    );

    result.fold(
      (failure) => emit(current.copyWith(
        isSubmitting: false,
        errorMessage: failure.message,
      )),
      (data) {
        final message = (data['message'] ??
                'تم تأكيد استلام التنبيه السريري وتوثيق التدخل بنجاح.')
            .toString();
        final newState = (data['state'] ?? 'acknowledged').toString();
        final newStateName =
            (data['state_name'] ?? 'تم استلام وتأكيد التنبيه').toString();

        final updated = current.alerts.map((item) {
          if (item.id == alertId) {
            return item.copyWith(
              state: newState,
              stateName: newStateName,
              clinicalActionTaken: actionNotes,
            );
          }
          return item;
        }).toList();

        emit(current.copyWith(
          alerts: updated,
          isSubmitting: false,
          confirmationMessage: message,
        ));
      },
    );
  }

  void clearFeedback() {
    final current = state;
    if (current is ClinicalAlertsLoaded) {
      emit(current.copyWith(clearFeedback: true));
    }
  }
}

