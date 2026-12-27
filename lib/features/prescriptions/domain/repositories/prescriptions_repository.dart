import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/prescription_entity.dart';

abstract class PrescriptionsRepository {
  Future<Either<Failure, List<PrescriptionEntity>>> getPrescriptions({
    int? patientId,
    String? phone,
    String? mrn,
  });

  Future<Either<Failure, Map<String, dynamic>>> requestRefill({
    required int prescriptionId,
    required int lineId,
    int currentRemaining = 1,
  });
}

