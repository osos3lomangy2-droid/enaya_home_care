import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/health_passport_entity.dart';

abstract class HealthPassportRepository {
  Future<Either<Failure, HealthPassportEntity>> getHealthPassport({
    String? mrn,
    String? phone,
  });

  Future<Either<Failure, String>> downloadHealthPassportDocument({String? mrn});
}

