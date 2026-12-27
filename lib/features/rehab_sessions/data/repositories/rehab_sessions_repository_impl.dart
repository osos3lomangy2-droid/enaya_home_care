import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/rehab_session_entity.dart';
import '../../domain/repositories/rehab_sessions_repository.dart';
import '../datasources/rehab_sessions_remote_data_source.dart';

class RehabSessionsRepositoryImpl implements RehabSessionsRepository {
  final RehabSessionsRemoteDataSource remoteDataSource;

  RehabSessionsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<RehabSessionEntity>>> getRehabSessions({
    int? patientId,
    String? mrn,
  }) async {
    try {
      final result = await remoteDataSource.getRehabSessions(
        patientId: patientId,
        mrn: mrn,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, RehabSessionEntity>> bookRehabSession({
    required String therapyType,
    required String sessionDate,
    required int durationMinutes,
    required String notes,
  }) async {
    try {
      final result = await remoteDataSource.bookRehabSession(
        therapyType: therapyType,
        sessionDate: sessionDate,
        durationMinutes: durationMinutes,
        notes: notes,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}

