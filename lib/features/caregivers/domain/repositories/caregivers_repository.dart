import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/caregiver_request_entity.dart';

abstract class CaregiversRepository {
  Future<Either<Failure, List<CaregiverRequestEntity>>> getCaregiverRequests({
    String? mrn,
    String? phone,
    int? patientId,
  });

  Future<Either<Failure, CaregiverRequestEntity>> bookCaregiver({
    required int patientId,
    required String serviceType,
    required String shiftType,
    required String startDate,
    required String endDate,
    required String genderPreference,
    required String requirements,
  });
}

