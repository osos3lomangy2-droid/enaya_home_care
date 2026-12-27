import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/clinical_alert_entity.dart';
import '../../domain/repositories/clinical_alerts_repository.dart';
import '../datasources/clinical_alerts_remote_data_source.dart';

class ClinicalAlertsRepositoryImpl implements ClinicalAlertsRepository {
  final ClinicalAlertsRemoteDataSource remoteDataSource;

  ClinicalAlertsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<ClinicalAlertEntity>>> getClinicalAlerts({
    String? mrn,
    String? phone,
    int? patientId,
  }) async {
    try {
      final result = await remoteDataSource.getClinicalAlerts(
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
  Future<Either<Failure, Map<String, dynamic>>> acknowledgeAlert({
    required int alertId,
    required String actionNotes,
  }) async {
    try {
      final result = await remoteDataSource.acknowledgeAlert(
        alertId: alertId,
        actionNotes: actionNotes,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}

