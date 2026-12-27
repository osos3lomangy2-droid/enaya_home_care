import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/patient_package_entity.dart';
import '../../domain/repositories/care_packages_repository.dart';
import 'care_packages_state.dart';

class CarePackagesCubit extends Cubit<CarePackagesState> {
  final CarePackagesRepository repository;

  CarePackagesCubit({required this.repository}) : super(CarePackagesInitial());

  Future<void> fetchCarePackages({
    int? patientId,
    String? phone,
    String? mrn,
  }) async {
    emit(CarePackagesLoading());
    final result = await repository.getCarePackages(
      patientId: patientId,
      phone: phone,
      mrn: mrn,
    );
    result.fold(
      (failure) => emit(CarePackagesError(failure.message)),
      (data) => emit(CarePackagesLoaded(
        patientPackages: data.patientPackages,
        catalog: data.catalog,
      )),
    );
  }

  void setTab(CarePackageTab tab) {
    final current = state;
    if (current is CarePackagesLoaded) {
      emit(current.copyWith(activeTab: tab, clearFeedbackMessage: true));
    }
  }

  Future<void> bookSession({
    required PatientPackageEntity subscription,
    required String sessionDate,
    String notes = '',
  }) async {
    final current = state;
    if (current is! CarePackagesLoaded) return;

    emit(current.copyWith(isBooking: true, clearFeedbackMessage: true));

    final result = await repository.bookSession(
      patientPackageId: subscription.id,
      sessionDate: sessionDate,
      notes: notes,
      currentConsumed: subscription.consumedSessions,
      totalSessions: subscription.totalSessions,
    );

    result.fold(
      (failure) {
        emit(current.copyWith(
          isBooking: false,
          feedbackMessage: failure.message,
        ));
      },
      (data) {
        final newConsumed = data['consumed_sessions'] is int
            ? data['consumed_sessions'] as int
            : (subscription.consumedSessions + 1);
        final newRemaining = data['remaining_sessions'] is int
            ? data['remaining_sessions'] as int
            : (subscription.totalSessions - newConsumed).clamp(0, subscription.totalSessions);
        final message = (data['message'] ?? 'تم تأكيد حجز الجلسة بنجاح').toString();

        final updatedList = current.patientPackages.map((pkg) {
          if (pkg.id != subscription.id) return pkg;
          final isCompleted = newRemaining <= 0;
          return pkg.copyWith(
            consumedSessions: newConsumed,
            remainingSessions: newRemaining,
            state: isCompleted ? PatientPackageState.completed : PatientPackageState.active,
            stateLabel: isCompleted ? 'مكتملة ومستنفذة' : 'سارية ونشطة',
          );
        }).toList();

        emit(current.copyWith(
          patientPackages: updatedList,
          isBooking: false,
          feedbackMessage: message,
        ));
      },
    );
  }

  void clearFeedback() {
    final current = state;
    if (current is CarePackagesLoaded && current.feedbackMessage != null) {
      emit(current.copyWith(clearFeedbackMessage: true));
    }
  }
}

