import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/visit_closure_entity.dart';

abstract class VisitClosureRepository {
  Future<Either<Failure, List<VisitClosureEntity>>> getPendingClosures({
    String? mrn,
    String? phone,
  });

  Future<Either<Failure, Map<String, dynamic>>> closeAndSignVisit({
    required int visitId,
    required String signatureBase64,
    required String signedByName,
    required int satisfactionRating,
    required String patientFeedback,
    required String consumablesUsed,
    String sessionOutcome = 'completed_ok',
    String outcomeReason = '',
    String paymentMethod = 'cash',
    String posRrn = '',
    String clinicalNotes = '',
  });

  Future<Either<Failure, Map<String, dynamic>>> scheduleNextSession({
    required int visitId,
    required String scheduledAt,
    String notes = '',
  });
}

