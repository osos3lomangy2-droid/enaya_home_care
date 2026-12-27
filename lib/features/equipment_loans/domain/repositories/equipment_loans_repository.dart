import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/equipment_loan_entity.dart';

abstract class EquipmentLoansRepository {
  Future<Either<Failure, List<EquipmentLoanEntity>>> getActiveEquipmentLoans({
    String? mrn,
    String? phone,
    int? patientId,
  });

  Future<Either<Failure, Map<String, dynamic>>> requestMaintenance({
    required int equipmentId,
    required String notes,
  });
}

