import 'package:equatable/equatable.dart';

class EquipmentLoanEntity extends Equatable {
  final int id;
  final String name;
  final int patientId;
  final String patientName;
  final String patientMrn;
  final String equipmentName;
  final String equipmentType;
  final String equipmentTypeName;
  final String serialNumber;
  final String deliveryDate;
  final String expectedReturnDate;
  final double monthlyRentalPrice;
  final String conditionOnDelivery;
  final String operatingInstructions;
  final String maintenanceStatus;
  final String maintenanceStatusName;
  final String state;
  final String stateName;
  final String notes;

  const EquipmentLoanEntity({
    required this.id,
    required this.name,
    required this.patientId,
    required this.patientName,
    required this.patientMrn,
    required this.equipmentName,
    required this.equipmentType,
    required this.equipmentTypeName,
    required this.serialNumber,
    required this.deliveryDate,
    required this.expectedReturnDate,
    required this.monthlyRentalPrice,
    required this.conditionOnDelivery,
    required this.operatingInstructions,
    required this.maintenanceStatus,
    required this.maintenanceStatusName,
    required this.state,
    required this.stateName,
    required this.notes,
  });

  EquipmentLoanEntity copyWith({
    String? maintenanceStatus,
    String? maintenanceStatusName,
  }) {
    return EquipmentLoanEntity(
      id: id,
      name: name,
      patientId: patientId,
      patientName: patientName,
      patientMrn: patientMrn,
      equipmentName: equipmentName,
      equipmentType: equipmentType,
      equipmentTypeName: equipmentTypeName,
      serialNumber: serialNumber,
      deliveryDate: deliveryDate,
      expectedReturnDate: expectedReturnDate,
      monthlyRentalPrice: monthlyRentalPrice,
      conditionOnDelivery: conditionOnDelivery,
      operatingInstructions: operatingInstructions,
      maintenanceStatus: maintenanceStatus ?? this.maintenanceStatus,
      maintenanceStatusName:
          maintenanceStatusName ?? this.maintenanceStatusName,
      state: state,
      stateName: stateName,
      notes: notes,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        patientId,
        patientName,
        patientMrn,
        equipmentName,
        equipmentType,
        equipmentTypeName,
        serialNumber,
        deliveryDate,
        expectedReturnDate,
        monthlyRentalPrice,
        conditionOnDelivery,
        operatingInstructions,
        maintenanceStatus,
        maintenanceStatusName,
        state,
        stateName,
        notes,
      ];
}

