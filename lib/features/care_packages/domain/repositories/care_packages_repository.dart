import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/care_package_entity.dart';
import '../entities/patient_package_entity.dart';

abstract class CarePackagesRepository {
  Future<Either<Failure, ({List<PatientPackageEntity> patientPackages, List<CarePackageEntity> catalog})>>
      getCarePackages({
    int? patientId,
    String? phone,
    String? mrn,
  });

  Future<Either<Failure, Map<String, dynamic>>> bookSession({
    required int patientPackageId,
    required String sessionDate,
    required String notes,
    required int currentConsumed,
    required int totalSessions,
  });
}

