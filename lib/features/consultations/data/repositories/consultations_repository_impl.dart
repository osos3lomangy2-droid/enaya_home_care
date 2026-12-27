import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/consultation_entity.dart';
import '../../domain/entities/consultation_message_entity.dart';
import '../../domain/repositories/consultations_repository.dart';
import '../datasources/consultations_remote_data_source.dart';

class ConsultationsRepositoryImpl implements ConsultationsRepository {
  final ConsultationsRemoteDataSource remoteDataSource;

  ConsultationsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<ConsultationEntity>>> getConsultations({
    int? patientId,
    String? phone,
    String? mrn,
  }) async {
    try {
      final list = await remoteDataSource.getConsultations(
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
  Future<Either<Failure, ConsultationMessageEntity>> sendMessage({
    required int consultationId,
    required String content,
    String senderType = 'patient',
    String senderName = 'عبدالرحمن الشهري',
  }) async {
    try {
      final msg = await remoteDataSource.sendMessage(
        consultationId: consultationId,
        content: content,
        senderType: senderType,
        senderName: senderName,
      );
      return Right(msg);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}

