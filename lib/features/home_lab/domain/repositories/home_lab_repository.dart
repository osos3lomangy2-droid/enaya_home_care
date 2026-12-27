import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/home_lab_request_entity.dart';

abstract class HomeLabRepository {
  Future<Either<Failure, List<HomeLabRequestEntity>>> getHomeLabRequests({
    String? mrn,
    String? phone,
    int? patientId,
  });

  Future<Either<Failure, HomeLabRequestEntity>> bookHomeLab({
    required int patientId,
    required String testPanel,
    required String scheduledDate,
    required int fastingHours,
    required String instructions,
  });
}

