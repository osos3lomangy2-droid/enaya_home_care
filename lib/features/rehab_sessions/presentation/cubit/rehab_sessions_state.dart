import 'package:equatable/equatable.dart';
import '../../domain/entities/rehab_session_entity.dart';

abstract class RehabSessionsState extends Equatable {
  const RehabSessionsState();

  @override
  List<Object?> get props => [];
}

class RehabSessionsInitial extends RehabSessionsState {
  const RehabSessionsInitial();
}

class RehabSessionsLoading extends RehabSessionsState {
  const RehabSessionsLoading();
}

class RehabSessionsLoaded extends RehabSessionsState {
  final List<RehabSessionEntity> sessions;

  const RehabSessionsLoaded({required this.sessions});

  @override
  List<Object?> get props => [sessions];
}

class RehabSessionBookedSuccess extends RehabSessionsState {
  final RehabSessionEntity bookedSession;
  final List<RehabSessionEntity> sessions;

  const RehabSessionBookedSuccess({
    required this.bookedSession,
    required this.sessions,
  });

  @override
  List<Object?> get props => [bookedSession, sessions];
}

class RehabSessionsError extends RehabSessionsState {
  final String message;

  const RehabSessionsError(this.message);

  @override
  List<Object?> get props => [message];
}

