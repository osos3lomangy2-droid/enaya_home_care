import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/referral_profile_entity.dart';
import '../../domain/repositories/referrals_repository.dart';
import '../datasources/referrals_remote_data_source.dart';

class ReferralsRepositoryImpl implements ReferralsRepository {
  final ReferralsRemoteDataSource remoteDataSource;

  ReferralsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, ReferralProfileEntity>> getPatientReferralProfile(
    int patientId,
  ) async {
    try {
      final profile =
          await remoteDataSource.getPatientReferralProfile(patientId);
      return Right(profile);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> applyReferralCode({
    required String referralCode,
    required String phone,
    String patientName = '',
  }) async {
    try {
      final result = await remoteDataSource.applyReferralCode(
        referralCode: referralCode,
        phone: phone,
        patientName: patientName,
      );
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
