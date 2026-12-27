import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/caregiver_request_entity.dart';
import '../../domain/repositories/caregivers_repository.dart';
import '../datasources/caregivers_remote_data_source.dart';

class CaregiversRepositoryImpl implements CaregiversRepository {
  final CaregiversRemoteDataSource remoteDataSource;

  CaregiversRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<CaregiverRequestEntity>>> getCaregiverRequests({
    String? mrn,
    String? phone,
    int? patientId,
  }) async {
    try {
      final result = await remoteDataSource.getCaregiverRequests(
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
  Future<Either<Failure, CaregiverRequestEntity>> bookCaregiver({
    required int patientId,
    required String serviceType,
    required String shiftType,
    required String startDate,
    required String endDate,
    required String genderPreference,
    required String requirements,
  }) async {
    try {
      final result = await remoteDataSource.bookCaregiver(
        patientId: patientId,
        serviceType: serviceType,
        shiftType: shiftType,
        startDate: startDate,
        endDate: endDate,
        genderPreference: genderPreference,
        requirements: requirements,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}

