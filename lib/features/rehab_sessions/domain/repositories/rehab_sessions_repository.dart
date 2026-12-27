import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/rehab_session_entity.dart';

abstract class RehabSessionsRepository {
  Future<Either<Failure, List<RehabSessionEntity>>> getRehabSessions({
    int? patientId,
    String? mrn,
  });

  Future<Either<Failure, RehabSessionEntity>> bookRehabSession({
    required String therapyType,
    required String sessionDate,
    required int durationMinutes,
    required String notes,
  });
}

