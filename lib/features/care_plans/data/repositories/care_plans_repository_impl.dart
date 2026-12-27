import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/care_plan_entity.dart';
import '../../domain/repositories/care_plans_repository.dart';
import '../datasources/care_plans_remote_data_source.dart';

class CarePlansRepositoryImpl implements CarePlansRepository {
  final CarePlansRemoteDataSource remoteDataSource;

  CarePlansRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, CarePlanEntity?>> getActiveCarePlan({
    String? mrn,
    String? phone,
    int? patientId,
  }) async {
    try {
      final result = await remoteDataSource.getActiveCarePlan(
        mrn: mrn,
        phone: phone,
        patientId: patientId,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}

