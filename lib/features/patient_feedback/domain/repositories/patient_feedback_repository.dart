import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/patient_feedback_entity.dart';

abstract class PatientFeedbackRepository {
  Future<Either<Failure, List<PatientFeedbackEntity>>> getPendingFeedbacks({
    String? mrn,
    String? phone,
  });

  Future<Either<Failure, Map<String, dynamic>>> submitFeedback({
    required int patientId,
    required String feedbackTarget,
    required String targetName,
    required int rating,
    required int punctualityRating,
    required int clinicalCareRating,
    required int communicationRating,
    required String comments,
  });
}

