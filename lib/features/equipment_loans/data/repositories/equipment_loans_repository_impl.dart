import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/equipment_loan_entity.dart';
import '../../domain/repositories/equipment_loans_repository.dart';
import '../datasources/equipment_loans_remote_data_source.dart';

class EquipmentLoansRepositoryImpl implements EquipmentLoansRepository {
  final EquipmentLoansRemoteDataSource remoteDataSource;

  EquipmentLoansRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<EquipmentLoanEntity>>> getActiveEquipmentLoans({
    String? mrn,
    String? phone,
    int? patientId,
  }) async {
    try {
      final result = await remoteDataSource.getActiveEquipmentLoans(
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
  Future<Either<Failure, Map<String, dynamic>>> requestMaintenance({
    required int equipmentId,
    required String notes,
  }) async {
    try {
      final result = await remoteDataSource.requestMaintenance(
        equipmentId: equipmentId,
        notes: notes,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}

