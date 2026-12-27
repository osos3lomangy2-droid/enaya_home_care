import 'package:equatable/equatable.dart';
import '../../domain/entities/patient_ticket_entity.dart';

abstract class PatientTicketsState extends Equatable {
  const PatientTicketsState();

  @override
  List<Object?> get props => [];
}

class PatientTicketsInitial extends PatientTicketsState {
  const PatientTicketsInitial();
}

class PatientTicketsLoading extends PatientTicketsState {
  const PatientTicketsLoading();
}

class PatientTicketsLoaded extends PatientTicketsState {
  final List<PatientTicketEntity> tickets;

  const PatientTicketsLoaded({required this.tickets});

  @override
  List<Object?> get props => [tickets];
}

class PatientTicketCreatedSuccess extends PatientTicketsState {
  final PatientTicketEntity ticket;
  final List<PatientTicketEntity> tickets;

  const PatientTicketCreatedSuccess({
    required this.ticket,
    required this.tickets,
  });

  @override
  List<Object?> get props => [ticket, tickets];
}

class PatientTicketsError extends PatientTicketsState {
  final String message;

  const PatientTicketsError(this.message);

  @override
  List<Object?> get props => [message];
}

