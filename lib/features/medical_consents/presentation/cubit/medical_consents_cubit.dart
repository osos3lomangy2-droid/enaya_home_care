import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/medical_consent_entity.dart';
import '../../domain/repositories/medical_consents_repository.dart';
import 'medical_consents_state.dart';

class MedicalConsentsCubit extends Cubit<MedicalConsentsState> {
  final MedicalConsentsRepository repository;

  MedicalConsentsCubit({required this.repository})
      : super(const MedicalConsentsInitial());

  List<MedicalConsentEntity> _currentConsents() {
    final s = state;
    if (s is MedicalConsentsLoaded) return s.consents;
    if (s is MedicalConsentSignedSuccess) return s.consents;
    return const [];
  }

  Future<void> loadConsents({int? patientId, String? mrn}) async {
    emit(const MedicalConsentsLoading());
    final result = await repository.getConsents(
      patientId: patientId,
      mrn: mrn,
    );
    result.fold(
      (failure) => emit(MedicalConsentsError(failure.message)),
      (consents) => emit(MedicalConsentsLoaded(consents: consents)),
    );
  }

  Future<void> signConsent({
    required int consentId,
    required String guardianName,
    required String guardianNationalId,
    required String guardianRelation,
  }) async {
    final current = _currentConsents();
    final result = await repository.signConsent(
      consentId: consentId,
      guardianName: guardianName,
      guardianNationalId: guardianNationalId,
      guardianRelation: guardianRelation,
    );

    result.fold(
      (failure) => emit(MedicalConsentsError(failure.message)),
      (signedConsent) {
        final updatedList = current
            .map((c) => c.id == signedConsent.id ? signedConsent : c)
            .toList();
        final finalList = updatedList.isEmpty ? [signedConsent] : updatedList;
        emit(MedicalConsentSignedSuccess(
          consent: signedConsent,
          consents: finalList,
        ));
        emit(MedicalConsentsLoaded(consents: finalList));
      },
    );
  }
}

