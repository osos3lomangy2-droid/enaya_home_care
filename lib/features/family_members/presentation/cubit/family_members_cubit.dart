import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/family_members_repository.dart';
import 'family_members_state.dart';

class FamilyMembersCubit extends Cubit<FamilyMembersState> {
  final FamilyMembersRepository repository;

  FamilyMembersCubit({required this.repository}) : super(FamilyMembersInitial());

  Future<void> fetchFamilyMembers({
    int? patientId,
    String? phone,
    String? mrn,
  }) async {
    emit(FamilyMembersLoading());
    final result = await repository.getFamilyMembers(
      patientId: patientId,
      phone: phone,
      mrn: mrn,
    );
    result.fold(
      (failure) => emit(FamilyMembersError(failure.message)),
      (list) => emit(FamilyMembersLoaded(members: list)),
    );
  }

  Future<void> addFamilyMember({
    required int patientId,
    required String name,
    required String relationship,
    required String nationalIdIqama,
    required String birthDate,
    required String gender,
    String bloodType = 'O+',
    String chronicConditions = '',
  }) async {
    final current = state;
    if (current is! FamilyMembersLoaded) return;

    emit(current.copyWith(isAdding: true, clearFeedbackMessage: true));

    final result = await repository.addFamilyMember(
      patientId: patientId,
      name: name,
      relationship: relationship,
      nationalIdIqama: nationalIdIqama,
      birthDate: birthDate,
      gender: gender,
      bloodType: bloodType,
      chronicConditions: chronicConditions,
    );

    result.fold(
      (failure) {
        emit(current.copyWith(
          isAdding: false,
          feedbackMessage: failure.message,
        ));
      },
      (newMember) {
        emit(current.copyWith(
          members: [...current.members, newMember],
          isAdding: false,
          feedbackMessage: 'تمت إضافة التابع ${newMember.name} إلى الملف العائلي بنجاح',
        ));
      },
    );
  }

  void clearFeedback() {
    final current = state;
    if (current is FamilyMembersLoaded && current.feedbackMessage != null) {
      emit(current.copyWith(clearFeedbackMessage: true));
    }
  }
}

