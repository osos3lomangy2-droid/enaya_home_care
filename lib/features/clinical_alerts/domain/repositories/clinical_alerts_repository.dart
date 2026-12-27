import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/clinical_alert_entity.dart';

abstract class ClinicalAlertsRepository {
  Future<Either<Failure, List<ClinicalAlertEntity>>> getClinicalAlerts({
    String? mrn,
    String? phone,
    int? patientId,
  });

  Future<Either<Failure, Map<String, dynamic>>> acknowledgeAlert({
    required int alertId,
    required String actionNotes,
  });
}

