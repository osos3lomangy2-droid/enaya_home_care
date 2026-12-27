import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/patient_ticket_entity.dart';

abstract class PatientTicketsRepository {
  Future<Either<Failure, List<PatientTicketEntity>>> getTickets({
    int? patientId,
    String? mrn,
  });

  Future<Either<Failure, PatientTicketEntity>> createTicket({
    required int patientId,
    required String ticketCategory,
    required String priority,
    required String subject,
    required String description,
  });
}

