import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/patient_ticket_entity.dart';
import '../../domain/repositories/patient_tickets_repository.dart';
import '../datasources/patient_tickets_remote_data_source.dart';

class PatientTicketsRepositoryImpl implements PatientTicketsRepository {
  final PatientTicketsRemoteDataSource remoteDataSource;

  PatientTicketsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<PatientTicketEntity>>> getTickets({
    int? patientId,
    String? mrn,
  }) async {
    try {
      final result = await remoteDataSource.getTickets(
        patientId: patientId,
        mrn: mrn,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, PatientTicketEntity>> createTicket({
    required int patientId,
    required String ticketCategory,
    required String priority,
    required String subject,
    required String description,
  }) async {
    try {
      final result = await remoteDataSource.createTicket(
        patientId: patientId,
        ticketCategory: ticketCategory,
        priority: priority,
        subject: subject,
        description: description,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}

