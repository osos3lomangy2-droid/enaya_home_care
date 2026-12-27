import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/referral_profile_entity.dart';

abstract class ReferralsRepository {
  Future<Either<Failure, ReferralProfileEntity>> getPatientReferralProfile(
    int patientId,
  );

  Future<Either<Failure, Map<String, dynamic>>> applyReferralCode({
    required String referralCode,
    required String phone,
    String patientName = '',
  });
}
