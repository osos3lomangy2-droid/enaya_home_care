import '../../domain/entities/ambulance_tracking_entity.dart';
import '../../domain/repositories/live_tracking_repository.dart';
import '../datasources/live_tracking_remote_data_source.dart';

class LiveTrackingRepositoryImpl implements LiveTrackingRepository {
  final LiveTrackingRemoteDataSource remoteDataSource;

  LiveTrackingRepositoryImpl({required this.remoteDataSource});

  @override
  Future<AmbulanceTrackingEntity?> getActiveTracking({
    String? mrn,
    String? phone,
    int? patientId,
  }) {
    return remoteDataSource.getActiveTracking(
      mrn: mrn,
      phone: phone,
      patientId: patientId,
    );
  }
}
