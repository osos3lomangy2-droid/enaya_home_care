import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/rehab_session_entity.dart';
import '../../domain/repositories/rehab_sessions_repository.dart';
import 'rehab_sessions_state.dart';

class RehabSessionsCubit extends Cubit<RehabSessionsState> {
  final RehabSessionsRepository repository;

  RehabSessionsCubit({required this.repository})
      : super(const RehabSessionsInitial());

  List<RehabSessionEntity> _currentSessions() {
    final s = state;
    if (s is RehabSessionsLoaded) return s.sessions;
    if (s is RehabSessionBookedSuccess) return s.sessions;
    return const [];
  }

  Future<void> loadRehabSessions({int? patientId, String? mrn}) async {
    emit(const RehabSessionsLoading());
    final result = await repository.getRehabSessions(
      patientId: patientId,
      mrn: mrn,
    );
    result.fold(
      (failure) => emit(RehabSessionsError(failure.message)),
      (sessions) => emit(RehabSessionsLoaded(sessions: sessions)),
    );
  }

  Future<void> bookRehabSession({
    required String therapyType,
    required String sessionDate,
    required int durationMinutes,
    required String notes,
  }) async {
    final existing = _currentSessions();
    final result = await repository.bookRehabSession(
      therapyType: therapyType,
      sessionDate: sessionDate,
      durationMinutes: durationMinutes,
      notes: notes,
    );

    result.fold(
      (failure) => emit(RehabSessionsError(failure.message)),
      (booked) {
        final updated = [booked, ...existing];
        emit(RehabSessionBookedSuccess(
          bookedSession: booked,
          sessions: updated,
        ));
        emit(RehabSessionsLoaded(sessions: updated));
      },
    );
  }
}

