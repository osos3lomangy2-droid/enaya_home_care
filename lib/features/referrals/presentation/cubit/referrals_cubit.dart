import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/referrals_repository.dart';
import 'referrals_state.dart';

class ReferralsCubit extends Cubit<ReferralsState> {
  final ReferralsRepository repository;

  ReferralsCubit({required this.repository}) : super(const ReferralsInitial());

  Future<void> loadProfile(int patientId) async {
    emit(const ReferralsLoading());
    final result = await repository.getPatientReferralProfile(patientId);
    result.fold(
      (failure) => emit(ReferralsError(failure.message)),
      (profile) => emit(ReferralsLoaded(profile: profile)),
    );
  }

  Future<void> applyCode({
    required String referralCode,
    required String phone,
    String patientName = '',
  }) async {
    final current = state;
    if (current is! ReferralsLoaded) return;
    final cleanCode = referralCode.trim();
    if (cleanCode.isEmpty) {
      emit(current.copyWith(actionError: 'يرجى إدخال كود الإحالة أولاً'));
      return;
    }
    emit(current.copyWith(isApplyingCode: true));
    final result = await repository.applyReferralCode(
      referralCode: cleanCode,
      phone: phone,
      patientName: patientName,
    );
    result.fold(
      (failure) => emit(
        current.copyWith(
          isApplyingCode: false,
          actionError: failure.message,
        ),
      ),
      (data) {
        final discount = (data['discount_amount'] as num?)?.toDouble() ?? 100.0;
        final msg = (data['message'] as String?) ??
            'تم تطبيق كود الإحالة بنجاح بخصم ${discount.toStringAsFixed(0)} ر.س';
        emit(
          current.copyWith(
            isApplyingCode: false,
            actionMessage: msg,
          ),
        );
      },
    );
  }
}
