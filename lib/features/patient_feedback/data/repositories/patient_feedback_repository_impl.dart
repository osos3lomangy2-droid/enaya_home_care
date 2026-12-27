import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/patient_feedback_entity.dart';
import '../../domain/repositories/patient_feedback_repository.dart';
import '../datasources/patient_feedback_remote_data_source.dart';

class PatientFeedbackRepositoryImpl implements PatientFeedbackRepository {
  final PatientFeedbackRemoteDataSource remoteDataSource;

  PatientFeedbackRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<PatientFeedbackEntity>>> getPendingFeedbacks({
    String? mrn,
    String? phone,
  }) async {
    try {
      final result = await remoteDataSource.getPendingFeedbacks(
        mrn: mrn,
        phone: phone,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> submitFeedback({
    required int patientId,
    required String feedbackTarget,
    required String targetName,
    required int rating,
    required int punctualityRating,
    required int clinicalCareRating,
    required int communicationRating,
    required String comments,
  }) async {
    try {
      final result = await remoteDataSource.submitFeedback(
        patientId: patientId,
        feedbackTarget: feedbackTarget,
        targetName: targetName,
        rating: rating,
        punctualityRating: punctualityRating,
        clinicalCareRating: clinicalCareRating,
        communicationRating: communicationRating,
        comments: comments,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}

