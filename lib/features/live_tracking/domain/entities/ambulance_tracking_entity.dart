import 'package:equatable/equatable.dart';

class AmbulanceTrackingEntity extends Equatable {
  final int id;
  final String name;
  final int patientId;
  final String patientName;
  final String patientMrn;
  final String serviceType;
  final String serviceTypeName;
  final String driverName;
  final String driverPhone;
  final String vehiclePlate;
  final double currentLatitude;
  final double currentLongitude;
  final String destinationAddress;
  final int estimatedArrivalMinutes;
  final String state;
  final String notes;

  const AmbulanceTrackingEntity({
    required this.id,
    required this.name,
    required this.patientId,
    required this.patientName,
    required this.patientMrn,
    required this.serviceType,
    required this.serviceTypeName,
    required this.driverName,
    required this.driverPhone,
    required this.vehiclePlate,
    required this.currentLatitude,
    required this.currentLongitude,
    required this.destinationAddress,
    required this.estimatedArrivalMinutes,
    required this.state,
    required this.notes,
  });

  String get stateDisplayName {
    switch (state) {
      case 'assigned':
        return 'تم تعيين المركبة';
      case 'en_route':
        return 'في الطريق إلى موقعك';
      case 'arrived':
        return 'وصلت المركبة للموقع';
      case 'in_transit':
        return 'جاري العودة للمقر';
      case 'completed':
        return 'تمت المهمة بنجاح';
      case 'cancelled':
        return 'تم إلغاء المهمة';
      default:
        return 'جاري المتابعة';
    }
  }

  int get progressStepIndex {
    switch (state) {
      case 'assigned':
        return 0;
      case 'en_route':
        return 1;
      case 'arrived':
        return 2;
      case 'in_transit':
      case 'completed':
        return 3;
      default:
        return 1;
    }
  }

  @override
  List<Object?> get props => [
        id,
        name,
        patientId,
        patientName,
        patientMrn,
        serviceType,
        serviceTypeName,
        driverName,
        driverPhone,
        vehiclePlate,
        currentLatitude,
        currentLongitude,
        destinationAddress,
        estimatedArrivalMinutes,
        state,
        notes,
      ];
}
