import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/medical_consent_entity.dart';
import '../../domain/repositories/medical_consents_repository.dart';
import '../datasources/medical_consents_remote_data_source.dart';

class MedicalConsentsRepositoryImpl implements MedicalConsentsRepository {
  final MedicalConsentsRemoteDataSource remoteDataSource;

  MedicalConsentsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<MedicalConsentEntity>>> getConsents({
    int? patientId,
    String? mrn,
  }) async {
    try {
      final result = await remoteDataSource.getConsents(
        patientId: patientId,
        mrn: mrn,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, MedicalConsentEntity>> signConsent({
    required int consentId,
    required String guardianName,
    required String guardianNationalId,
    required String guardianRelation,
  }) async {
    try {
      final result = await remoteDataSource.signConsent(
        consentId: consentId,
        guardianName: guardianName,
        guardianNationalId: guardianNationalId,
        guardianRelation: guardianRelation,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}

