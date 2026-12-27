import '../../domain/entities/ambulance_tracking_entity.dart';

class AmbulanceTrackingModel extends AmbulanceTrackingEntity {
  const AmbulanceTrackingModel({
    required super.id,
    required super.name,
    required super.patientId,
    required super.patientName,
    required super.patientMrn,
    required super.serviceType,
    required super.serviceTypeName,
    required super.driverName,
    required super.driverPhone,
    required super.vehiclePlate,
    required super.currentLatitude,
    required super.currentLongitude,
    required super.destinationAddress,
    required super.estimatedArrivalMinutes,
    required super.state,
    required super.notes,
  });

  factory AmbulanceTrackingModel.fromJson(Map<String, dynamic> json) {
    return AmbulanceTrackingModel(
      id: json['id'] as int? ?? 101,
      name: json['name'] as String? ?? 'TRK/2026/00101',
      patientId: json['patient_id'] as int? ?? 101,
      patientName: json['patient_name'] as String? ?? '',
      patientMrn: json['patient_mrn'] as String? ?? '',
      serviceType: json['service_type'] as String? ?? 'home_visit',
      serviceTypeName: json['service_type_name'] as String? ?? 'زيارة رعاية منزلية',
      driverName: json['driver_name'] as String? ?? '',
      driverPhone: json['driver_phone'] as String? ?? '',
      vehiclePlate: json['vehicle_plate'] as String? ?? '',
      currentLatitude: (json['current_latitude'] as num?)?.toDouble() ?? 24.7136,
      currentLongitude: (json['current_longitude'] as num?)?.toDouble() ?? 46.6753,
      destinationAddress: json['destination_address'] as String? ?? '',
      estimatedArrivalMinutes: json['estimated_arrival_minutes'] as int? ?? 14,
      state: json['state'] as String? ?? 'en_route',
      notes: json['notes'] as String? ??
          'الفريق الطبي في الطريق لإجراء جلسة الرعاية الميدانية.',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'patient_id': patientId,
      'patient_name': patientName,
      'patient_mrn': patientMrn,
      'service_type': serviceType,
      'service_type_name': serviceTypeName,
      'driver_name': driverName,
      'driver_phone': driverPhone,
      'vehicle_plate': vehiclePlate,
      'current_latitude': currentLatitude,
      'current_longitude': currentLongitude,
      'destination_address': destinationAddress,
      'estimated_arrival_minutes': estimatedArrivalMinutes,
      'state': state,
      'notes': notes,
    };
  }
}
