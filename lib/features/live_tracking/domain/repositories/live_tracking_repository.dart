import '../entities/ambulance_tracking_entity.dart';

abstract class LiveTrackingRepository {
  Future<AmbulanceTrackingEntity?> getActiveTracking({
    String? mrn,
    String? phone,
    int? patientId,
  });
}
