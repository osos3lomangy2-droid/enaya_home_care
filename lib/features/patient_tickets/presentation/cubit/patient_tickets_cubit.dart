import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/patient_ticket_entity.dart';
import '../../domain/repositories/patient_tickets_repository.dart';
import 'patient_tickets_state.dart';

class PatientTicketsCubit extends Cubit<PatientTicketsState> {
  final PatientTicketsRepository repository;

  PatientTicketsCubit({required this.repository})
      : super(const PatientTicketsInitial());

  List<PatientTicketEntity> _currentTickets() {
    final s = state;
    if (s is PatientTicketsLoaded) return s.tickets;
    if (s is PatientTicketCreatedSuccess) return s.tickets;
    return const [];
  }

  Future<void> loadTickets({int? patientId, String? mrn}) async {
    emit(const PatientTicketsLoading());
    final result = await repository.getTickets(
      patientId: patientId,
      mrn: mrn,
    );
    result.fold(
      (failure) => emit(PatientTicketsError(failure.message)),
      (tickets) => emit(PatientTicketsLoaded(tickets: tickets)),
    );
  }

  Future<void> createTicket({
    required int patientId,
    required String ticketCategory,
    required String priority,
    required String subject,
    required String description,
  }) async {
    final current = _currentTickets();
    final result = await repository.createTicket(
      patientId: patientId,
      ticketCategory: ticketCategory,
      priority: priority,
      subject: subject,
      description: description,
    );

    result.fold(
      (failure) => emit(PatientTicketsError(failure.message)),
      (ticket) {
        final updated = [ticket, ...current];
        emit(PatientTicketCreatedSuccess(
          ticket: ticket,
          tickets: updated,
        ));
        emit(PatientTicketsLoaded(tickets: updated));
      },
    );
  }
}

