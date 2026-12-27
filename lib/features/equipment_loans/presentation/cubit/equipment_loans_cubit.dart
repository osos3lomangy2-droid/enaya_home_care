import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/equipment_loans_repository.dart';
import 'equipment_loans_state.dart';

class EquipmentLoansCubit extends Cubit<EquipmentLoansState> {
  final EquipmentLoansRepository repository;

  EquipmentLoansCubit({required this.repository})
      : super(const EquipmentLoansInitial());

  Future<void> loadActiveEquipmentLoans({
    String? mrn,
    String? phone,
    int? patientId,
  }) async {
    emit(const EquipmentLoansLoading());
    final result = await repository.getActiveEquipmentLoans(
      mrn: mrn,
      phone: phone,
      patientId: patientId,
    );
    result.fold(
      (failure) => emit(EquipmentLoansError(failure.message)),
      (equipments) => emit(EquipmentLoansLoaded(equipments: equipments)),
    );
  }

  Future<void> requestMaintenance({
    required int equipmentId,
    required String notes,
  }) async {
    final current = state;
    if (current is! EquipmentLoansLoaded) return;

    emit(current.copyWith(isSubmitting: true, clearFeedback: true));
    final result = await repository.requestMaintenance(
      equipmentId: equipmentId,
      notes: notes,
    );

    result.fold(
      (failure) => emit(current.copyWith(
        isSubmitting: false,
        errorMessage: failure.message,
      )),
      (data) {
        final ticket =
            (data['ticket_number'] ?? 'MNT-2026-$equipmentId').toString();
        final message = (data['message'] ??
                'تم تسجيل طلب الصيانة الفنية بنجاح وسيتواصل معكم الفريق الهندسي قريباً.')
            .toString();

        final updated = current.equipments.map((item) {
          if (item.id == equipmentId) {
            return item.copyWith(
              maintenanceStatus: 'needs_service',
              maintenanceStatusName: 'يحتاج لفحص فني فوري',
            );
          }
          return item;
        }).toList();

        emit(current.copyWith(
          equipments: updated,
          isSubmitting: false,
          ticketNumber: ticket,
          confirmationMessage: message,
        ));
      },
    );
  }

  void clearFeedback() {
    final current = state;
    if (current is EquipmentLoansLoaded) {
      emit(current.copyWith(clearFeedback: true));
    }
  }
}

