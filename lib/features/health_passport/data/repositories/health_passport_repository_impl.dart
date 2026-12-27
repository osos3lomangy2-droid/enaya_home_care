import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/health_passport_entity.dart';
import '../../domain/repositories/health_passport_repository.dart';
import '../datasources/health_passport_remote_data_source.dart';

class HealthPassportRepositoryImpl implements HealthPassportRepository {
  final HealthPassportRemoteDataSource remoteDataSource;

  HealthPassportRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, HealthPassportEntity>> getHealthPassport({
    String? mrn,
    String? phone,
  }) async {
    try {
      final result = await remoteDataSource.getHealthPassport(
        mrn: mrn,
        phone: phone,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> downloadHealthPassportDocument({
    String? mrn,
  }) async {
    try {
      final result =
          await remoteDataSource.downloadHealthPassportDocument(mrn: mrn);
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}

