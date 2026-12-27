import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/prescription_entity.dart';
import '../../domain/repositories/prescriptions_repository.dart';
import '../datasources/prescriptions_remote_data_source.dart';

class PrescriptionsRepositoryImpl implements PrescriptionsRepository {
  final PrescriptionsRemoteDataSource remoteDataSource;

  PrescriptionsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<PrescriptionEntity>>> getPrescriptions({
    int? patientId,
    String? phone,
    String? mrn,
  }) async {
    try {
      final list = await remoteDataSource.getPrescriptions(
        patientId: patientId,
        phone: phone,
        mrn: mrn,
      );
      return Right(list);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> requestRefill({
    required int prescriptionId,
    required int lineId,
    int currentRemaining = 1,
  }) async {
    try {
      final res = await remoteDataSource.requestRefill(
        prescriptionId: prescriptionId,
        lineId: lineId,
        currentRemaining: currentRemaining,
      );
      return Right(res);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}

