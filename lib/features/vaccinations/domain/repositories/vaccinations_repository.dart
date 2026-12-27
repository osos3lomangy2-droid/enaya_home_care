import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/vaccination_entity.dart';

abstract class VaccinationsRepository {
  Future<Either<Failure, List<VaccinationEntity>>> getVaccinations({
    int? patientId,
    String? phone,
    String? mrn,
  });

  Future<Either<Failure, Map<String, dynamic>>> scheduleVaccination({
    required int patientId,
    required String vaccineName,
    required String preferredDate,
    required String serviceLocation,
  });
}

