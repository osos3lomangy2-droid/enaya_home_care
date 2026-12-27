import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/consultation_entity.dart';
import '../entities/consultation_message_entity.dart';

abstract class ConsultationsRepository {
  Future<Either<Failure, List<ConsultationEntity>>> getConsultations({
    int? patientId,
    String? phone,
    String? mrn,
  });

  Future<Either<Failure, ConsultationMessageEntity>> sendMessage({
    required int consultationId,
    required String content,
    String senderType = 'patient',
    String senderName = 'عبدالرحمن الشهري',
  });
}

