import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/visit_closure_entity.dart';
import '../../domain/repositories/visit_closure_repository.dart';
import '../datasources/visit_closure_remote_data_source.dart';

class VisitClosureRepositoryImpl implements VisitClosureRepository {
  final VisitClosureRemoteDataSource remoteDataSource;

  VisitClosureRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<VisitClosureEntity>>> getPendingClosures({
    String? mrn,
    String? phone,
  }) async {
    try {
      final result = await remoteDataSource.getPendingClosures(
        mrn: mrn,
        phone: phone,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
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
  }) async {
    try {
      final result = await remoteDataSource.closeAndSignVisit(
        visitId: visitId,
        signatureBase64: signatureBase64,
        signedByName: signedByName,
        satisfactionRating: satisfactionRating,
        patientFeedback: patientFeedback,
        consumablesUsed: consumablesUsed,
        sessionOutcome: sessionOutcome,
        outcomeReason: outcomeReason,
        paymentMethod: paymentMethod,
        posRrn: posRrn,
        clinicalNotes: clinicalNotes,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> scheduleNextSession({
    required int visitId,
    required String scheduledAt,
    String notes = '',
  }) async {
    try {
      final result = await remoteDataSource.scheduleNextSession(
        visitId: visitId,
        scheduledAt: scheduledAt,
        notes: notes,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}

