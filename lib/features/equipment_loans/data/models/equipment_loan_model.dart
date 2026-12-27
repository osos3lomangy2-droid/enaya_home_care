import '../../domain/entities/equipment_loan_entity.dart';

class EquipmentLoanModel extends EquipmentLoanEntity {
  const EquipmentLoanModel({
    required super.id,
    required super.name,
    required super.patientId,
    required super.patientName,
    required super.patientMrn,
    required super.equipmentName,
    required super.equipmentType,
    required super.equipmentTypeName,
    required super.serialNumber,
    required super.deliveryDate,
    required super.expectedReturnDate,
    required super.monthlyRentalPrice,
    required super.conditionOnDelivery,
    required super.operatingInstructions,
    required super.maintenanceStatus,
    required super.maintenanceStatusName,
    required super.state,
    required super.stateName,
    required super.notes,
  });

  factory EquipmentLoanModel.fromJson(Map<String, dynamic> json) {
    return EquipmentLoanModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] ?? '').toString(),
      patientId: (json['patient_id'] as num?)?.toInt() ?? 101,
      patientName: (json['patient_name'] ?? 'عبدالرحمن الشهري').toString(),
      patientMrn: (json['patient_mrn'] ?? 'MRN-2026-9021').toString(),
      equipmentName: (json['equipment_name'] ?? '').toString(),
      equipmentType: (json['equipment_type'] ?? 'oxygen').toString(),
      equipmentTypeName:
          (json['equipment_type_name'] ?? 'أجهزة طبية').toString(),
      serialNumber: (json['serial_number'] ?? '').toString(),
      deliveryDate: (json['delivery_date'] ?? '').toString(),
      expectedReturnDate: (json['expected_return_date'] ?? '').toString(),
      monthlyRentalPrice:
          (json['monthly_rental_price'] as num?)?.toDouble() ?? 0.0,
      conditionOnDelivery:
          (json['condition_on_delivery'] ?? 'excellent').toString(),
      operatingInstructions:
          (json['operating_instructions'] ?? '').toString(),
      maintenanceStatus:
          (json['maintenance_status'] ?? 'operational').toString(),
      maintenanceStatusName:
          (json['maintenance_status_name'] ?? 'يعمل بكفاءة عالية').toString(),
      state: (json['state'] ?? 'active').toString(),
      stateName: (json['state_name'] ?? 'الجهاز بحوزة المريض').toString(),
      notes: (json['notes'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'patient_id': patientId,
      'patient_name': patientName,
      'patient_mrn': patientMrn,
      'equipment_name': equipmentName,
      'equipment_type': equipmentType,
      'equipment_type_name': equipmentTypeName,
      'serial_number': serialNumber,
      'delivery_date': deliveryDate,
      'expected_return_date': expectedReturnDate,
      'monthly_rental_price': monthlyRentalPrice,
      'condition_on_delivery': conditionOnDelivery,
      'operating_instructions': operatingInstructions,
      'maintenance_status': maintenanceStatus,
      'maintenance_status_name': maintenanceStatusName,
      'state': state,
      'state_name': stateName,
      'notes': notes,
    };
  }
}

