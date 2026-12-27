import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/home_lab_request_entity.dart';
import '../../domain/repositories/home_lab_repository.dart';
import '../datasources/home_lab_remote_data_source.dart';

class HomeLabRepositoryImpl implements HomeLabRepository {
  final HomeLabRemoteDataSource remoteDataSource;

  HomeLabRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<HomeLabRequestEntity>>> getHomeLabRequests({
    String? mrn,
    String? phone,
    int? patientId,
  }) async {
    try {
      final result = await remoteDataSource.getHomeLabRequests(
        mrn: mrn,
        phone: phone,
        patientId: patientId,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, HomeLabRequestEntity>> bookHomeLab({
    required int patientId,
    required String testPanel,
    required String scheduledDate,
    required int fastingHours,
    required String instructions,
  }) async {
    try {
      final result = await remoteDataSource.bookHomeLab(
        patientId: patientId,
        testPanel: testPanel,
        scheduledDate: scheduledDate,
        fastingHours: fastingHours,
        instructions: instructions,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}

