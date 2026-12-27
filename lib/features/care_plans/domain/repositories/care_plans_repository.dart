import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/care_plan_entity.dart';

abstract class CarePlansRepository {
  Future<Either<Failure, CarePlanEntity?>> getActiveCarePlan({
    String? mrn,
    String? phone,
    int? patientId,
  });
}

