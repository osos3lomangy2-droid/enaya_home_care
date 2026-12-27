import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/live_tracking_repository.dart';
import 'live_tracking_state.dart';

class LiveTrackingCubit extends Cubit<LiveTrackingState> {
  final LiveTrackingRepository repository;

  LiveTrackingCubit({required this.repository})
      : super(const LiveTrackingInitial());

  Future<void> loadActiveTracking({
    String? mrn,
    String? phone,
    int? patientId,
  }) async {
    emit(const LiveTrackingLoading());
    try {
      final tracking = await repository.getActiveTracking(
        mrn: mrn ?? 'MRN-2026-9021',
        phone: phone,
        patientId: patientId ?? 101,
      );
      emit(LiveTrackingLoaded(tracking: tracking));
    } catch (e) {
      emit(LiveTrackingError(message: e.toString()));
    }
  }
}
